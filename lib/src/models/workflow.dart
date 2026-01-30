enum WorkflowStatus { queued, inProgress, completed, failed, cancelled }

class Workflow {
  final int id;
  final String name;
  final WorkflowStatus status;
  final String? conclusion;
  final String branch;
  final DateTime createdAt;
  final String? htmlUrl;

  Workflow({
    required this.id,
    required this.name,
    required this.status,
    this.conclusion,
    required this.branch,
    required this.createdAt,
    this.htmlUrl,
  });

  factory Workflow.fromGitHubJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String;
    final status = switch (statusStr) {
      'queued' => WorkflowStatus.queued,
      'in_progress' => WorkflowStatus.inProgress,
      'completed' => WorkflowStatus.completed,
      _ => WorkflowStatus.failed,
    };

    return Workflow(
      id: json['id'] as int,
      name: json['name'] as String,
      status: status,
      conclusion: json['conclusion'] as String?,
      branch: json['head_branch'] as String? ?? 'unknown',
      createdAt: DateTime.parse(json['created_at'] as String),
      htmlUrl: json['html_url'] as String?,
    );
  }

  @override
  String toString() => '#$id $name ($branch) [${status.name}]';
}
