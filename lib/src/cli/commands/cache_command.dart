import 'dart:io';
import '../../services/environment_service.dart';

class CacheCommand {
  final EnvironmentService envService;

  CacheCommand(this.envService);

  Future<int> run(String action) async {
    switch (action) {
      case 'clear':
        final size = await envService.gradleCacheSize();
        stdout.writeln('Current Gradle cache size: $size');
        stdout.write('Clear cache? [y/N]: ');
        final answer = stdin.readLineSync()?.trim().toLowerCase();
        if (answer == 'y' || answer == 'yes') {
          final ok = await envService.clearGradleCache();
          if (ok) {
            stdout.writeln('✓ Cache cleared.');
          } else {
            stderr.writeln('✗ Failed to clear cache.');
            return 1;
          }
        }
        return 0;
      default:
        stderr.writeln('Unknown cache action: $action. Use "clear".');
        return 1;
    }
  }
}
