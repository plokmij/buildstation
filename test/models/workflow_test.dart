import 'package:test/test.dart';
import 'package:buildstation/src/models/workflow.dart';

void main() {
  group('Workflow', () {
    Map<String, dynamic> makeJson({
      String status = 'completed',
      String? conclusion,
    }) =>
        {
          'id': 42,
          'name': 'Build APK',
          'status': status,
          'conclusion': conclusion,
          'head_branch': 'main',
          'created_at': '2025-06-15T10:00:00Z',
          'html_url': 'https://github.com/org/repo/actions/runs/42',
        };

    test('fromGitHubJson parses all fields', () {
      final w = Workflow.fromGitHubJson(makeJson());
      expect(w.id, 42);
      expect(w.name, 'Build APK');
      expect(w.status, WorkflowStatus.completed);
      expect(w.branch, 'main');
      expect(w.htmlUrl, contains('actions/runs/42'));
    });

    test('status mapping for known statuses', () {
      expect(
        Workflow.fromGitHubJson(makeJson(status: 'queued')).status,
        WorkflowStatus.queued,
      );
      expect(
        Workflow.fromGitHubJson(makeJson(status: 'in_progress')).status,
        WorkflowStatus.inProgress,
      );
      expect(
        Workflow.fromGitHubJson(makeJson(status: 'completed')).status,
        WorkflowStatus.completed,
      );
    });

    test('unknown status maps to failed', () {
      expect(
        Workflow.fromGitHubJson(makeJson(status: 'cancelled')).status,
        WorkflowStatus.failed,
      );
      expect(
        Workflow.fromGitHubJson(makeJson(status: 'anything')).status,
        WorkflowStatus.failed,
      );
    });

    test('missing head_branch defaults to unknown', () {
      final json = makeJson();
      json.remove('head_branch');
      expect(Workflow.fromGitHubJson(json).branch, 'unknown');
    });

    test('toString format', () {
      final w = Workflow.fromGitHubJson(makeJson());
      expect(w.toString(), '#42 Build APK (main) [completed]');
    });
  });
}
