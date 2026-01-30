import 'dart:io';
import '../../services/environment_service.dart';

class EnvCommand {
  final EnvironmentService envService;

  EnvCommand(this.envService);

  Future<int> run() async {
    stdout.writeln('=== Build Station Environment ===\n');

    final versions = await envService.getVersions();
    for (final entry in versions.entries) {
      stdout.writeln('  ${entry.key.padRight(10)} ${entry.value}');
    }

    stdout.writeln('');

    final cacheSize = await envService.gradleCacheSize();
    stdout.writeln('  Gradle cache: $cacheSize');

    stdout.writeln('');
    stdout.writeln('Disk usage:');
    final disk = await envService.diskUsage();
    stdout.writeln(disk);

    return 0;
  }
}
