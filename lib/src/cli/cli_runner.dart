import 'dart:io';
import 'package:args/args.dart';
import '../services/config_service.dart';
import '../services/github_service.dart';
import '../services/build_service.dart';
import '../services/adb_service.dart';
import '../services/environment_service.dart';
import '../tui/tui_app.dart';
import 'commands/setup_command.dart';
import 'commands/add_command.dart';
import 'commands/list_command.dart';
import 'commands/build_command.dart';
import 'commands/run_command.dart';
import 'commands/actions_command.dart';
import 'commands/serve_command.dart';
import 'commands/env_command.dart';
import 'commands/cache_command.dart';

class CliRunner {
  final config = ConfigService();

  Future<int> run(List<String> arguments) async {
    await config.load();

    if (arguments.isEmpty) {
      return _runTui();
    }

    final command = arguments.first;
    final rest = arguments.sublist(1);

    switch (command) {
      case 'tui':
        return _runTui();
      case 'setup':
        return SetupCommand(config).run();
      case 'add':
        return _add(rest);
      case 'list':
        return ListCommand(config).run();
      case 'build':
        return _build(rest);
      case 'run':
        return _runOnDevice(rest);
      case 'actions':
        return _actions(rest);
      case 'serve':
        return _serve(rest);
      case 'env':
        return EnvCommand(EnvironmentService()).run();
      case 'cache':
        return _cache(rest);
      case 'help' || '--help' || '-h':
        _printUsage();
        return 0;
      case 'version' || '--version':
        stdout.writeln('buildstation 0.1.0');
        return 0;
      default:
        stderr.writeln('Unknown command: $command');
        _printUsage();
        return 1;
    }
  }

  Future<int> _runTui() async {
    final app = TuiApp(config);
    return app.run();
  }

  Future<int> _add(List<String> args) {
    if (args.isEmpty) {
      stderr.writeln('Usage: buildstation add <github-url>');
      return Future.value(1);
    }
    final github = GitHubService(config);
    return AddCommand(config, github).run(args.first);
  }

  Future<int> _build(List<String> args) {
    final parser = ArgParser()
      ..addFlag('apk', help: 'Build APK')
      ..addFlag('aab', help: 'Build AAB')
      ..addFlag('all', help: 'Build both APK and AAB')
      ..addFlag('release', help: 'Build in release mode');

    final results = parser.parse(args);
    final rest = results.rest;

    if (rest.isEmpty) {
      stderr.writeln('Usage: buildstation build <project> [--apk] [--aab] [--all] [--release]');
      return Future.value(1);
    }

    final buildService = BuildService();
    return BuildCommand(config, buildService).run(
      rest.first,
      apk: results['apk'] as bool,
      aab: results['aab'] as bool,
      all: results['all'] as bool,
      release: results['release'] as bool,
    );
  }

  Future<int> _runOnDevice(List<String> args) {
    final parser = ArgParser()
      ..addOption('device', abbr: 'd', help: 'Device ID');

    final results = parser.parse(args);
    final rest = results.rest;

    if (rest.isEmpty) {
      stderr.writeln('Usage: buildstation run <project> [-d <device-id>]');
      return Future.value(1);
    }

    return RunCommand(config, AdbService()).run(
      rest.first,
      deviceId: results['device'] as String?,
    );
  }

  Future<int> _actions(List<String> args) {
    if (args.length < 2) {
      stderr.writeln('Usage: buildstation actions <project> <trigger|status>');
      return Future.value(1);
    }

    final github = GitHubService(config);
    return ActionsCommand(config, github).run(args[0], args[1]);
  }

  Future<int> _serve(List<String> args) {
    final parser = ArgParser()
      ..addOption('port', abbr: 'p', help: 'Port number');

    final results = parser.parse(args);
    final port = results['port'] != null
        ? int.tryParse(results['port'] as String)
        : null;

    return ServeCommand(config).run(port: port);
  }

  Future<int> _cache(List<String> args) {
    if (args.isEmpty) {
      stderr.writeln('Usage: buildstation cache <clear>');
      return Future.value(1);
    }
    return CacheCommand(EnvironmentService()).run(args.first);
  }

  void _printUsage() {
    stdout.writeln('''
Build Station — Android Build CLI + TUI

Usage: buildstation <command> [options]

Commands:
  (none), tui                   Launch interactive TUI
  setup                         First-time setup wizard
  add <github-url>              Add a project from GitHub
  list                          List registered projects
  build <project> [options]     Build APK/AAB
    --apk                       Build APK
    --aab                       Build AAB
    --all                       Build both
    --release                   Release mode
  run <project> [-d device]     Install & launch on device
  actions <project> <action>    GitHub Actions (trigger, status)
  serve [-p port]               Start artifact HTTP server
  env                           Show environment info
  cache clear                   Clear Gradle cache
  help                          Show this help
  version                       Show version
''');
  }
}
