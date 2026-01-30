import 'dart:io';
import '../../services/config_service.dart';
import '../../services/build_service.dart';
import '../../models/project.dart';
import '../../models/build_result.dart';

class BuildCommand {
  final ConfigService config;
  final BuildService buildService;

  BuildCommand(this.config, this.buildService);

  Future<int> run(String projectName,
      {bool apk = false, bool aab = false, bool all = false, bool release = false}) async {
    final projectMap = config.projects
        .where((p) => p['name'] == projectName)
        .firstOrNull;

    if (projectMap == null) {
      stderr.writeln('Project "$projectName" not found. Run "buildstation list".');
      return 1;
    }

    final project = Project.fromMap(projectMap);

    if (all || (!apk && !aab)) {
      // Default to APK if nothing specified
      if (all) {
        await _buildType(project, BuildType.apk, release);
        await _buildType(project, BuildType.aab, release);
      } else {
        await _buildType(project, BuildType.apk, release);
      }
    } else {
      if (apk) await _buildType(project, BuildType.apk, release);
      if (aab) await _buildType(project, BuildType.aab, release);
    }

    return 0;
  }

  Future<void> _buildType(Project project, BuildType type, bool release) async {
    final result = await buildService.build(project, type, release: release);

    stdout.writeln('');
    if (result.status == BuildStatus.success) {
      stdout.writeln('✓ Build succeeded (${result.duration?.inSeconds}s)');
      if (result.artifactPath != null) {
        stdout.writeln('  Artifact: ${result.artifactPath}');
      }
    } else {
      stderr.writeln('✗ Build failed: ${result.error}');
    }
  }
}
