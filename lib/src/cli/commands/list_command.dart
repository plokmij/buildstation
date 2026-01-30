import 'dart:io';
import '../../services/config_service.dart';

class ListCommand {
  final ConfigService config;

  ListCommand(this.config);

  Future<int> run() async {
    final projects = config.projects;
    if (projects.isEmpty) {
      stdout.writeln('No projects registered. Use "buildstation add <url>" to add one.');
      return 0;
    }

    stdout.writeln('Projects:\n');
    for (final p in projects) {
      stdout.writeln('  ${p['name']}');
      stdout.writeln('    URL:  ${p['github_url']}');
      stdout.writeln('    Path: ${p['local_path']}');
      stdout.writeln('');
    }
    return 0;
  }
}
