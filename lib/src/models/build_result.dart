enum BuildType { apk, aab }

enum BuildStatus { pending, building, success, failed }

class BuildResult {
  final String projectName;
  final BuildType type;
  final BuildStatus status;
  final String? artifactPath;
  final Duration? duration;
  final DateTime startedAt;
  final String? error;

  BuildResult({
    required this.projectName,
    required this.type,
    required this.status,
    this.artifactPath,
    this.duration,
    required this.startedAt,
    this.error,
  });

  factory BuildResult.fromMap(Map<String, dynamic> map) {
    return BuildResult(
      projectName: map['project_name'] as String,
      type: BuildType.values.byName(map['type'] as String),
      status: BuildStatus.values.byName(map['status'] as String),
      artifactPath: map['artifact_path'] as String?,
      duration: map['duration_ms'] != null
          ? Duration(milliseconds: map['duration_ms'] as int)
          : null,
      startedAt: DateTime.parse(map['started_at'] as String),
      error: map['error'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'project_name': projectName,
        'type': type.name,
        'status': status.name,
        'artifact_path': artifactPath,
        'duration_ms': duration?.inMilliseconds,
        'started_at': startedAt.toIso8601String(),
        'error': error,
      };
}
