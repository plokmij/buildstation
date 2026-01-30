import 'dart:async';
import 'dart:io';
import 'package:dart_console/dart_console.dart';
import '../services/config_service.dart';
import '../services/github_service.dart';
import '../services/build_service.dart';
import '../services/adb_service.dart';
import '../services/artifact_server.dart';
import '../services/environment_service.dart';
import '../models/project.dart';
import '../models/build_result.dart';
import 'views/project_list_view.dart';
import 'views/build_view.dart';
import 'views/log_view.dart';
import 'views/actions_view.dart';

class TuiApp {
  final ConfigService config;
  late final GitHubService github;
  late final BuildService buildService;
  late final AdbService adbService;
  late final ArtifactServer artifactServer;
  late final EnvironmentService envService;

  late final Console console;
  late ProjectListView projectListView;
  late BuildView buildView;
  late LogView logView;
  late ActionsView actionsView;

  bool _running = true;
  bool _building = false;
  StreamSubscription<String>? _logSub;

  TuiApp(this.config) {
    github = GitHubService(config);
    buildService = BuildService();
    adbService = AdbService();
    artifactServer = ArtifactServer(config);
    envService = EnvironmentService();
  }

  Future<int> run() async {
    console = Console();
    console.hideCursor();
    console.clearScreen();

    projectListView = ProjectListView(console, config.projects);
    buildView = BuildView(console);
    logView = LogView(console);
    actionsView = ActionsView(console);

    _logSub = buildService.logStream.listen((line) {
      logView.addLine(line);
    });

    _updateSelectedProject();
    _render();

    // Main input loop
    while (_running) {
      final key = console.readKey();

      if (key.controlChar == ControlCharacter.arrowUp) {
        projectListView.moveUp();
        _updateSelectedProject();
      } else if (key.controlChar == ControlCharacter.arrowDown) {
        projectListView.moveDown();
        _updateSelectedProject();
      } else {
        switch (key.char.toLowerCase()) {
          case 'q':
            _running = false;
            continue;
          case 'b':
            await _triggerBuild();
          case 'd':
            await _deploy();
          case 'a':
            await _showActions();
          case 's':
            await _toggleServer();
          case 'r':
            await _refreshProject();
        }
      }

      _render();
    }

    _cleanup();
    return 0;
  }

  void _updateSelectedProject() {
    final selected = projectListView.selectedProject;
    if (selected != null) {
      buildView.projectName = selected['name'] as String? ?? '';
    }
  }

  void _render() {
    final width = console.windowWidth;
    final height = console.windowHeight;
    final leftWidth = (width * 0.3).floor().clamp(15, 30);
    final rightWidth = width - leftWidth - 3; // 3 for border
    final topHeight = 10;
    final logHeight = height - topHeight - 4; // 4 for status bar + borders

    // Border
    _drawBox(0, 0, width, height - 1);

    // Title
    console.cursorPosition = Coordinate(0, 2);
    console.setForegroundColor(ConsoleColor.brightWhite);
    console.write(' Build Station ');
    console.resetColorAttributes();

    // Left panel: project list
    projectListView.render(1, 1, leftWidth, height - 3);

    // Vertical divider
    for (var r = 1; r < height - 2; r++) {
      console.cursorPosition = Coordinate(r, leftWidth + 1);
      console.write('│');
    }

    // Right top: build status
    buildView.render(1, leftWidth + 2, rightWidth);

    // Horizontal divider
    console.cursorPosition = Coordinate(topHeight, leftWidth + 2);
    console.write('─' * rightWidth);

    // Right bottom: log view
    logView.render(topHeight + 1, leftWidth + 2, rightWidth, logHeight);

    // Status bar
    console.cursorPosition = Coordinate(height - 2, 1);
    console.setBackgroundColor(ConsoleColor.blue);
    console.setForegroundColor(ConsoleColor.white);
    final serverStatus = artifactServer.isRunning ? ' [Server ON]' : '';
    console.write(
        ' [B]uild [D]eploy [A]ctions [S]erve [R]efresh [Q]uit$serverStatus'
            .padRight(width - 2));
    console.resetColorAttributes();
  }

  void _drawBox(int row, int col, int width, int height) {
    console.cursorPosition = Coordinate(row, col);
    console.write('┌${'─' * (width - 2)}┐');

    for (var r = row + 1; r < row + height - 1; r++) {
      console.cursorPosition = Coordinate(r, col);
      console.write('│');
      console.cursorPosition = Coordinate(r, col + width - 1);
      console.write('│');
    }

    console.cursorPosition = Coordinate(row + height - 1, col);
    console.write('└${'─' * (width - 2)}┘');
  }

  Future<void> _triggerBuild() async {
    final selected = projectListView.selectedProject;
    if (selected == null) return;
    if (_building) {
      logView.addLine('A build is already in progress.');
      return;
    }

    final project = Project.fromMap(selected);
    _building = true;
    buildView.status = 'Building...';
    logView.clear();
    _render();

    final stopwatch = Stopwatch()..start();

    // Update elapsed time periodically
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      buildView.elapsedSeconds = stopwatch.elapsed.inSeconds;
      _render();
    });

    final result = await buildService.build(project, BuildType.apk);
    timer.cancel();
    stopwatch.stop();

    _building = false;
    buildView.lastResult = result;
    buildView.elapsedSeconds = 0;
    buildView.status =
        result.status == BuildStatus.success ? '✓ Success' : '✗ Failed';
  }

  Future<void> _deploy() async {
    final selected = projectListView.selectedProject;
    if (selected == null) return;

    logView.addLine('Detecting devices...');
    _render();

    final devices = await adbService.listDevices();
    if (devices.isEmpty) {
      logView.addLine('No devices found.');
      return;
    }

    logView.addLine('Found: ${devices.first}');
    final project = Project.fromMap(selected);
    final apkPath =
        '${project.localPath}/build/app/outputs/flutter-apk/app-debug.apk';

    if (!File(apkPath).existsSync()) {
      logView.addLine('No APK found. Build first.');
      return;
    }

    logView.addLine('Installing...');
    _render();

    final ok = await adbService.installApk(apkPath, deviceId: devices.first.id);
    logView.addLine(ok ? '✓ Installed.' : '✗ Install failed.');
  }

  Future<void> _showActions() async {
    final selected = projectListView.selectedProject;
    if (selected == null) return;

    logView.addLine('Fetching workflow runs...');
    _render();

    final project = Project.fromMap(selected);
    final runs = await github.listWorkflowRuns(project);
    actionsView.workflows = runs;

    for (final run in runs) {
      logView.addLine('${run.status.name}: ${run.name} (${run.branch})');
    }
  }

  Future<void> _toggleServer() async {
    if (artifactServer.isRunning) {
      await artifactServer.stop();
      logView.addLine('Server stopped.');
    } else {
      await artifactServer.start();
      logView.addLine('Server started on port ${config.serverPort}.');
    }
  }

  Future<void> _refreshProject() async {
    final selected = projectListView.selectedProject;
    if (selected == null) return;

    logView.addLine('Pulling latest...');
    _render();

    final project = Project.fromMap(selected);
    await github.pullProject(project);
    final branch = await github.currentBranch(project);
    buildView.branch = branch;
    logView.addLine('On branch: $branch');
  }

  void _cleanup() {
    _logSub?.cancel();
    buildService.dispose();
    console.showCursor();
    console.clearScreen();
    console.resetColorAttributes();
  }
}
