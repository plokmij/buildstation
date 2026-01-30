import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'config_service.dart';
import '../models/project.dart';
import '../models/workflow.dart';

class GitHubService {
  final ConfigService config;

  GitHubService(this.config);

  /// Clone a GitHub repo into the projects directory.
  Future<String> cloneRepo(String githubUrl) async {
    final name = _repoNameFromUrl(githubUrl);
    final targetDir = p.join(config.projectsPath, name);

    if (await Directory(targetDir).exists()) {
      stdout.writeln('Project already exists locally. Pulling latest...');
      final result = await Process.run('git', ['pull'], workingDirectory: targetDir);
      stdout.write(result.stdout);
      if (result.exitCode != 0) {
        stderr.write(result.stderr);
      }
      return targetDir;
    }

    stdout.writeln('Cloning $githubUrl...');
    final result = await Process.run(
      'git',
      ['clone', githubUrl, targetDir],
    );
    stdout.write(result.stdout);
    if (result.exitCode != 0) {
      stderr.write(result.stderr);
      throw Exception('Failed to clone repository');
    }
    return targetDir;
  }

  /// Pull latest changes for a project.
  Future<void> pullProject(Project project) async {
    final result = await Process.run(
      'git',
      ['pull'],
      workingDirectory: project.localPath,
    );
    stdout.write(result.stdout);
    if (result.exitCode != 0) {
      stderr.write(result.stderr);
    }
  }

  /// Get the current branch of a project.
  Future<String> currentBranch(Project project) async {
    final result = await Process.run(
      'git',
      ['branch', '--show-current'],
      workingDirectory: project.localPath,
    );
    return result.stdout.toString().trim();
  }

  /// Trigger a GitHub Actions workflow using the gh CLI.
  Future<bool> triggerWorkflow(Project project, {String? workflowFile}) async {
    final owner = _ownerRepoFromUrl(project.githubUrl);
    if (owner == null) {
      stderr.writeln('Cannot parse owner/repo from ${project.githubUrl}');
      return false;
    }

    final args = [
      'workflow',
      'run',
      workflowFile ?? 'build.yml',
      '--repo',
      owner,
      '--ref',
      project.defaultBranch,
    ];

    final result = await Process.run('gh', args);
    stdout.write(result.stdout);
    if (result.exitCode != 0) {
      stderr.write(result.stderr);
      return false;
    }
    return true;
  }

  /// List recent workflow runs for a project using gh CLI.
  Future<List<Workflow>> listWorkflowRuns(Project project,
      {int limit = 5}) async {
    final owner = _ownerRepoFromUrl(project.githubUrl);
    if (owner == null) return [];

    final result = await Process.run('gh', [
      'run',
      'list',
      '--repo',
      owner,
      '--limit',
      '$limit',
      '--json',
      'databaseId,name,status,conclusion,headBranch,createdAt,url',
    ]);

    if (result.exitCode != 0) {
      stderr.write(result.stderr);
      return [];
    }

    final List<dynamic> runs = jsonDecode(result.stdout.toString());
    return runs.map((r) {
      final map = r as Map<String, dynamic>;
      return Workflow(
        id: map['databaseId'] as int,
        name: map['name'] as String? ?? '',
        status: _parseStatus(map['status'] as String? ?? ''),
        conclusion: map['conclusion'] as String?,
        branch: map['headBranch'] as String? ?? 'unknown',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
        htmlUrl: map['url'] as String?,
      );
    }).toList();
  }

  WorkflowStatus _parseStatus(String status) {
    return switch (status) {
      'queued' => WorkflowStatus.queued,
      'in_progress' => WorkflowStatus.inProgress,
      'completed' => WorkflowStatus.completed,
      _ => WorkflowStatus.failed,
    };
  }

  String _repoNameFromUrl(String url) {
    // Handle both https and git@ URLs
    final uri = url.replaceAll(RegExp(r'\.git$'), '');
    return uri.split('/').last;
  }

  String? _ownerRepoFromUrl(String url) {
    final cleaned = url.replaceAll(RegExp(r'\.git$'), '');
    final match = RegExp(r'github\.com[/:](.+/.+)$').firstMatch(cleaned);
    return match?.group(1);
  }
}
