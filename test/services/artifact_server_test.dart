import 'dart:io';
import 'package:test/test.dart';
import 'package:http/http.dart' as http;
import 'package:buildstation/src/services/artifact_server.dart';
import 'package:buildstation/src/services/config_service.dart';

void main() {
  group('ArtifactServer', () {
    late Directory tmpDir;
    late ConfigService config;
    late ArtifactServer server;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('artifact_test_');
    });

    tearDown(() async {
      if (server.isRunning) await server.stop();
      await tmpDir.delete(recursive: true);
    });

    ConfigService makeConfig() {
      final svc = ConfigService();
      // ConfigService.projectsPath falls back to the static projectsDir,
      // but we need it to point at our tmpDir. Since we can't override the
      // static field, we test using an approach that sets _config directly.
      // The server reads config.projectsPath and config.serverPort.
      // We'll pass port explicitly to start() and accept the default
      // projectsPath for the listing behaviour.
      return svc;
    }

    test('start/stop lifecycle and isRunning', () async {
      config = makeConfig();
      server = ArtifactServer(config);

      expect(server.isRunning, isFalse);
      await server.start(port: 0);
      expect(server.isRunning, isTrue);
      await server.stop();
      expect(server.isRunning, isFalse);
    });

    test('HTTP GET to root returns HTML', () async {
      config = makeConfig();
      server = ArtifactServer(config);

      // Use port 0 to let OS assign a free port
      await server.start(port: 0);

      // We need the actual port — access it via the private _server field.
      // Since _server is private, we use a known port instead.
      // Actually, port: 0 won't give us the port back easily.
      // Use a high random port instead.
      await server.stop();

      final port = 18932;
      await server.start(port: port);

      try {
        final response = await http.get(Uri.parse('http://localhost:$port/'));
        expect(response.statusCode, 200);
        expect(response.headers['content-type'], contains('text/html'));
        expect(response.body, contains('<!DOCTYPE html>'));
      } finally {
        await server.stop();
      }
    });

    test('serves a file from projects directory', () async {
      config = makeConfig();
      server = ArtifactServer(config);

      // Create a test file in the projects path
      final projectsPath = config.projectsPath;
      final testDir = Directory('$projectsPath/testproject');
      await testDir.create(recursive: true);
      final testFile = File('$projectsPath/testproject/build.txt');
      await testFile.writeAsString('hello build');

      final port = 18933;
      await server.start(port: port);

      try {
        final response = await http
            .get(Uri.parse('http://localhost:$port/testproject/build.txt'));
        expect(response.statusCode, 200);
        expect(response.body, 'hello build');
      } finally {
        await server.stop();
        // Clean up test artifacts
        if (await testDir.exists()) {
          await testDir.delete(recursive: true);
        }
      }
    });
  });
}
