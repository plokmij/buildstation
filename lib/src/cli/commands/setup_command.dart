import 'dart:io';
import '../../services/config_service.dart';

class SetupCommand {
  final ConfigService config;

  SetupCommand(this.config);

  Future<int> run() async {
    stdout.writeln('=== Build Station Setup ===\n');

    await config.ensureDirectories();

    // GitHub token
    stdout.write('GitHub Personal Access Token (enter to skip): ');
    final token = stdin.readLineSync()?.trim();
    if (token != null && token.isNotEmpty) {
      config.githubToken = token;
    }

    // Server port
    stdout.write('Artifact server port [${config.serverPort}]: ');
    final portStr = stdin.readLineSync()?.trim();
    if (portStr != null && portStr.isNotEmpty) {
      final port = int.tryParse(portStr);
      if (port != null) config.serverPort = port;
    }

    await config.save();

    stdout.writeln('\nSetup complete!');
    stdout.writeln('Config saved to: ${ConfigService.configFile}');
    stdout.writeln('Projects dir: ${config.projectsPath}');
    return 0;
  }
}
