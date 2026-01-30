import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../models/project.dart';
import '../models/build_result.dart';

class BuildService {
  final List<BuildResult> _history = [];
  List<BuildResult> get history => List.unmodifiable(_history);

  /// Stream controller for build log output lines.
  final _logController = StreamController<String>.broadcast();
  Stream<String> get logStream => _logController.stream;

  /// Build an APK or AAB for a project.
  Future<BuildResult> build(
    Project project,
    BuildType type, {
    bool release = false,
  }) async {
    final startedAt = DateTime.now();
    final buildMode = release ? 'release' : 'debug';
    final target = type == BuildType.apk ? 'apk' : 'appbundle';

    _logController.add('Building $target ($buildMode) for ${project.name}...');

    final process = await Process.start(
      'flutter',
      ['build', target, '--$buildMode'],
      workingDirectory: project.localPath,
    );

    process.stdout.transform(const SystemEncoding().decoder).listen((line) {
      _logController.add(line);
      stdout.write(line);
    });
    process.stderr.transform(const SystemEncoding().decoder).listen((line) {
      _logController.add(line);
      stderr.write(line);
    });

    final exitCode = await process.exitCode;
    final duration = DateTime.now().difference(startedAt);

    String? artifactPath;
    if (exitCode == 0) {
      artifactPath = _findArtifact(project.localPath, type, release);
    }

    final result = BuildResult(
      projectName: project.name,
      type: type,
      status: exitCode == 0 ? BuildStatus.success : BuildStatus.failed,
      artifactPath: artifactPath,
      duration: duration,
      startedAt: startedAt,
      error: exitCode != 0 ? 'Build exited with code $exitCode' : null,
    );

    _history.add(result);
    return result;
  }

  String? _findArtifact(String projectPath, BuildType type, bool release) {
    final buildMode = release ? 'release' : 'debug';
    if (type == BuildType.apk) {
      final path = p.join(
        projectPath,
        'build',
        'app',
        'outputs',
        'flutter-apk',
        'app-$buildMode.apk',
      );
      if (File(path).existsSync()) return path;
    } else {
      final path = p.join(
        projectPath,
        'build',
        'app',
        'outputs',
        'bundle',
        buildMode,
        'app-$buildMode.aab',
      );
      if (File(path).existsSync()) return path;
    }
    return null;
  }

  void dispose() {
    _logController.close();
  }
}
