import 'dart:io';
import 'package:path/path.dart' as p;
import '../../services/config_service.dart';
import '../../services/adb_service.dart';
import '../../models/project.dart';

class RunCommand {
  final ConfigService config;
  final AdbService adbService;

  RunCommand(this.config, this.adbService);

  Future<int> run(String projectName, {String? deviceId}) async {
    final projectMap = config.projects
        .where((p) => p['name'] == projectName)
        .firstOrNull;

    if (projectMap == null) {
      stderr.writeln('Project "$projectName" not found.');
      return 1;
    }

    final project = Project.fromMap(projectMap);

    // Find the APK
    final apkPath = p.join(
      project.localPath,
      'build',
      'app',
      'outputs',
      'flutter-apk',
      'app-debug.apk',
    );

    if (!File(apkPath).existsSync()) {
      stderr.writeln('No APK found. Run "buildstation build $projectName" first.');
      return 1;
    }

    // Check for devices
    final devices = await adbService.listDevices();
    if (devices.isEmpty) {
      stderr.writeln('No devices connected. Check "adb devices".');
      return 1;
    }

    final targetDevice = deviceId ?? devices.first.id;
    stdout.writeln('Installing on device: $targetDevice');

    final installed = await adbService.installApk(apkPath, deviceId: targetDevice);
    if (!installed) {
      stderr.writeln('Installation failed.');
      return 1;
    }

    stdout.writeln('✓ Installed successfully.');
    return 0;
  }
}
