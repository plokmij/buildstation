import 'dart:io';
import '../../services/config_service.dart';
import '../../services/github_service.dart';
import '../../models/project.dart';

class AddCommand {
  final ConfigService config;
  final GitHubService github;

  AddCommand(this.config, this.github);

  Future<int> run(String githubUrl) async {
    try {
      final localPath = await github.cloneRepo(githubUrl);
      final name = localPath.split('/').last;

      // Check if already in config
      final existing = config.projects.where(
          (p) => p['name'] == name);
      if (existing.isNotEmpty) {
        stdout.writeln('Project "$name" already registered.');
        return 0;
      }

      final project = Project(
        name: name,
        githubUrl: githubUrl,
        localPath: localPath,
      );

      config.addProject(project.toMap());
      await config.save();

      stdout.writeln('Added project: $name');
      return 0;
    } catch (e) {
      stderr.writeln('Failed to add project: $e');
      return 1;
    }
  }
}
