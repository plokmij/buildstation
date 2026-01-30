import 'dart:io';
import '../models/device.dart';

class AdbService {
  /// List connected ADB devices.
  Future<List<Device>> listDevices() async {
    final result = await Process.run('adb', ['devices', '-l']);
    if (result.exitCode != 0) {
      stderr.writeln('adb devices failed: ${result.stderr}');
      return [];
    }

    final lines = result.stdout.toString().trim().split('\n');
    final devices = <Device>[];

    // Skip the "List of devices attached" header
    for (var i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final parts = line.split(RegExp(r'\s+'));
      if (parts.length < 2) continue;

      final id = parts[0];
      final status = parts[1];
      final model = _extractField(line, 'model:') ?? id;

      devices.add(Device(id: id, model: model, status: status));
    }

    return devices;
  }

  String? _extractField(String line, String field) {
    final idx = line.indexOf(field);
    if (idx == -1) return null;
    final start = idx + field.length;
    final end = line.indexOf(' ', start);
    return end == -1 ? line.substring(start) : line.substring(start, end);
  }

  /// Install an APK on a device.
  Future<bool> installApk(String apkPath, {String? deviceId}) async {
    final args = <String>[];
    if (deviceId != null) {
      args.addAll(['-s', deviceId]);
    }
    args.addAll(['install', '-r', apkPath]);

    stdout.writeln('Installing $apkPath...');
    final result = await Process.run('adb', args);
    stdout.write(result.stdout);
    if (result.exitCode != 0) {
      stderr.write(result.stderr);
      return false;
    }
    return true;
  }

  /// Launch an app on device by package name.
  Future<bool> launchApp(String packageName, {String? deviceId}) async {
    final args = <String>[];
    if (deviceId != null) {
      args.addAll(['-s', deviceId]);
    }
    args.addAll([
      'shell',
      'monkey',
      '-p',
      packageName,
      '-c',
      'android.intent.category.LAUNCHER',
      '1',
    ]);

    final result = await Process.run('adb', args);
    return result.exitCode == 0;
  }

  /// Setup wireless ADB.
  Future<bool> setupWirelessAdb(String deviceId, String ipAddress,
      {int port = 5555}) async {
    // Enable tcpip mode
    var result = await Process.run('adb', ['-s', deviceId, 'tcpip', '$port']);
    if (result.exitCode != 0) {
      stderr.writeln('Failed to enable tcpip: ${result.stderr}');
      return false;
    }

    // Wait a moment for the device to switch modes
    await Future.delayed(const Duration(seconds: 2));

    // Connect wirelessly
    result = await Process.run('adb', ['connect', '$ipAddress:$port']);
    stdout.write(result.stdout);
    return result.exitCode == 0;
  }
}
