import 'package:dart_console/dart_console.dart';
import '../../models/build_result.dart';

class BuildView {
  final Console console;
  String projectName;
  String buildType;
  String branch;
  String status;
  int elapsedSeconds;
  BuildResult? lastResult;

  BuildView(this.console, {
    this.projectName = '',
    this.buildType = 'APK (debug)',
    this.branch = 'main',
    this.status = 'Idle',
    this.elapsedSeconds = 0,
    this.lastResult,
  });

  void render(int startRow, int startCol, int width) {
    console.cursorPosition = Coordinate(startRow, startCol);
    console.setForegroundColor(ConsoleColor.cyan);
    console.write('Build'.padRight(width));
    console.resetColorAttributes();

    console.cursorPosition = Coordinate(startRow + 1, startCol);
    console.write('─' * width);

    final lines = [
      'Project: $projectName',
      'Type:    $buildType',
      'Branch:  $branch',
      'Status:  $status${elapsedSeconds > 0 ? ' ${elapsedSeconds}s' : ''}',
    ];

    if (lastResult != null) {
      final r = lastResult!;
      final icon = r.status == BuildStatus.success ? '✓' : '✗';
      lines.add('');
      lines.add('Last: $icon ${r.duration?.inSeconds ?? 0}s');
      if (r.artifactPath != null) {
        lines.add('  ${r.artifactPath}');
      }
    }

    for (var i = 0; i < lines.length; i++) {
      console.cursorPosition = Coordinate(startRow + 2 + i, startCol);
      final line = lines[i].length > width
          ? lines[i].substring(0, width)
          : lines[i].padRight(width);
      console.write(line);
    }
  }
}
