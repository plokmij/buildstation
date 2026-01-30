import '../../services/config_service.dart';
import '../../services/artifact_server.dart';

class ServeCommand {
  final ConfigService config;

  ServeCommand(this.config);

  Future<int> run({int? port}) async {
    final server = ArtifactServer(config);
    await server.start(port: port);

    // Keep running until Ctrl+C
    await Future.delayed(const Duration(days: 365));
    return 0;
  }
}
