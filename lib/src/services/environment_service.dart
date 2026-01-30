import 'dart:io';
import 'package:path/path.dart' as p;

class EnvironmentService {
  Future<Map<String, String>> getVersions() async {
    final versions = <String, String>{};

    versions['flutter'] = await _runVersion('flutter', ['--version']);
    versions['dart'] = await _runVersion('dart', ['--version']);
    versions['java'] = await _runVersion('java', ['-version']);
    versions['adb'] = await _runVersion('adb', ['--version']);
    versions['git'] = await _runVersion('git', ['--version']);
    versions['gh'] = await _runVersion('gh', ['--version']);

    return versions;
  }

  Future<String> _runVersion(String cmd, List<String> args) async {
    try {
      final result = await Process.run(cmd, args);
      final output = '${result.stdout}${result.stderr}'.trim();
      // Take just the first line
      return output.split('\n').first.trim();
    } catch (e) {
      return 'not found';
    }
  }

  Future<String> gradleCacheSize() async {
    final gradleDir = Directory(
      p.join(Platform.environment['HOME'] ?? '/root', '.gradle', 'caches'),
    );

    if (!await gradleDir.exists()) return '0 B';

    final result = await Process.run('du', ['-sh', gradleDir.path]);
    if (result.exitCode != 0) return 'unknown';
    return result.stdout.toString().split('\t').first.trim();
  }

  Future<String> diskUsage() async {
    final result = await Process.run('df', ['-h', '.']);
    if (result.exitCode != 0) return 'unknown';
    return result.stdout.toString().trim();
  }

  Future<bool> clearGradleCache() async {
    final gradleDir = Directory(
      p.join(Platform.environment['HOME'] ?? '/root', '.gradle', 'caches'),
    );

    if (!await gradleDir.exists()) {
      stdout.writeln('No Gradle cache found.');
      return true;
    }

    stdout.writeln('Clearing Gradle cache...');
    final result = await Process.run('rm', ['-rf', gradleDir.path]);
    return result.exitCode == 0;
  }

  Future<void> flutterUpgrade() async {
    stdout.writeln('Upgrading Flutter...');
    final process = await Process.start('flutter', ['upgrade']);
    process.stdout.pipe(stdout);
    process.stderr.pipe(stderr);
    await process.exitCode;
  }
}
