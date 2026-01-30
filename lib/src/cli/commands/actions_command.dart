import 'dart:io';
import '../../services/config_service.dart';
import '../../services/github_service.dart';
import '../../models/project.dart';

class ActionsCommand {
  final ConfigService config;
  final GitHubService github;

  ActionsCommand(this.config, this.github);

  Future<int> run(String projectName, String action, {String? workflow}) async {
    final projectMap = config.projects
        .where((p) => p['name'] == projectName)
        .firstOrNull;

    if (projectMap == null) {
      stderr.writeln('Project "$projectName" not found.');
      return 1;
    }

    final project = Project.fromMap(projectMap);

    switch (action) {
      case 'trigger':
        return await _trigger(project, workflow);
      case 'status':
        return await _status(project);
      default:
        stderr.writeln('Unknown action: $action. Use "trigger" or "status".');
        return 1;
    }
  }

  Future<int> _trigger(Project project, String? workflow) async {
    stdout.writeln('Triggering workflow for ${project.name}...');
    final ok = await github.triggerWorkflow(project, workflowFile: workflow);
    if (ok) {
      stdout.writeln('✓ Workflow triggered.');
      return 0;
    }
    stderr.writeln('✗ Failed to trigger workflow.');
    return 1;
  }

  Future<int> _status(Project project) async {
    final runs = await github.listWorkflowRuns(project);
    if (runs.isEmpty) {
      stdout.writeln('No workflow runs found.');
      return 0;
    }

    stdout.writeln('Recent workflow runs for ${project.name}:\n');
    for (final run in runs) {
      final icon = switch (run.status.name) {
        'completed' => run.conclusion == 'success' ? '✓' : '✗',
        'inProgress' => '⟳',
        _ => '○',
      };
      stdout.writeln('  $icon #${run.id} ${run.name} (${run.branch})');
      if (run.htmlUrl != null) {
        stdout.writeln('    ${run.htmlUrl}');
      }
    }
    return 0;
  }
}
