import 'package:test/test.dart';
import 'package:buildstation/src/models/build_result.dart';

void main() {
  group('BuildResult', () {
    test('toMap/fromMap round-trip preserves all fields', () {
      final now = DateTime.utc(2025, 6, 15, 10, 30);
      final original = BuildResult(
        projectName: 'app',
        type: BuildType.apk,
        status: BuildStatus.success,
        artifactPath: '/out/app.apk',
        duration: const Duration(minutes: 3, seconds: 42),
        startedAt: now,
        error: null,
      );
      final map = original.toMap();
      final restored = BuildResult.fromMap(map);

      expect(restored.projectName, original.projectName);
      expect(restored.type, original.type);
      expect(restored.status, original.status);
      expect(restored.artifactPath, original.artifactPath);
      expect(restored.duration, original.duration);
      expect(restored.startedAt, original.startedAt);
      expect(restored.error, isNull);
    });

    test('round-trip with nullable fields set to null', () {
      final now = DateTime.utc(2025, 1, 1);
      final original = BuildResult(
        projectName: 'lib',
        type: BuildType.aab,
        status: BuildStatus.failed,
        startedAt: now,
        error: 'compile error',
      );
      final restored = BuildResult.fromMap(original.toMap());
      expect(restored.artifactPath, isNull);
      expect(restored.duration, isNull);
      expect(restored.error, 'compile error');
    });

    test('enum string conversions via toMap', () {
      final b = BuildResult(
        projectName: 'x',
        type: BuildType.aab,
        status: BuildStatus.building,
        startedAt: DateTime.utc(2025),
      );
      final map = b.toMap();
      expect(map['type'], 'aab');
      expect(map['status'], 'building');
    });
  });
}
