class Project {
  final String name;
  final String githubUrl;
  final String localPath;
  final String defaultBranch;

  Project({
    required this.name,
    required this.githubUrl,
    required this.localPath,
    this.defaultBranch = 'main',
  });

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      name: map['name'] as String,
      githubUrl: map['github_url'] as String,
      localPath: map['local_path'] as String,
      defaultBranch: (map['default_branch'] as String?) ?? 'main',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'github_url': githubUrl,
        'local_path': localPath,
        'default_branch': defaultBranch,
      };

  @override
  String toString() => '$name ($githubUrl)';
}
