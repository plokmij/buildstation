import 'package:test/test.dart';
import 'package:buildstation/src/models/project.dart';

void main() {
  group('Project', () {
    test('constructor defaults defaultBranch to main', () {
      final p = Project(
        name: 'app',
        githubUrl: 'https://github.com/org/app',
        localPath: '/tmp/app',
      );
      expect(p.defaultBranch, 'main');
    });

    test('toMap/fromMap round-trip preserves all fields', () {
      final original = Project(
        name: 'app',
        githubUrl: 'https://github.com/org/app',
        localPath: '/home/user/app',
        defaultBranch: 'develop',
      );
      final restored = Project.fromMap(original.toMap());
      expect(restored.name, original.name);
      expect(restored.githubUrl, original.githubUrl);
      expect(restored.localPath, original.localPath);
      expect(restored.defaultBranch, original.defaultBranch);
    });

    test('fromMap defaults defaultBranch when missing', () {
      final p = Project.fromMap({
        'name': 'x',
        'github_url': 'https://github.com/o/x',
        'local_path': '/tmp/x',
      });
      expect(p.defaultBranch, 'main');
    });

    test('toString format', () {
      final p = Project(
        name: 'myapp',
        githubUrl: 'https://github.com/org/myapp',
        localPath: '/tmp/myapp',
      );
      expect(p.toString(), 'myapp (https://github.com/org/myapp)');
    });
  });
}
