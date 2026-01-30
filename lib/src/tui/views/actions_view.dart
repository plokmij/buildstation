import 'package:dart_console/dart_console.dart';
import '../../models/workflow.dart';

class ActionsView {
  final Console console;
  List<Workflow> workflows;

  ActionsView(this.console, {this.workflows = const []});

  void render(int startRow, int startCol, int width, int height) {
    console.cursorPosition = Coordinate(startRow, startCol);
    console.setForegroundColor(ConsoleColor.cyan);
    console.write('GitHub Actions'.padRight(width));
    console.resetColorAttributes();

    console.cursorPosition = Coordinate(startRow + 1, startCol);
    console.write('─' * width);

    if (workflows.isEmpty) {
      console.cursorPosition = Coordinate(startRow + 2, startCol);
      console.write('No workflow runs.'.padRight(width));
      return;
    }

    for (var i = 0; i < height - 2 && i < workflows.length; i++) {
      console.cursorPosition = Coordinate(startRow + 2 + i, startCol);
      final w = workflows[i];
      final icon = switch (w.status) {
        WorkflowStatus.completed =>
            w.conclusion == 'success' ? '✓' : '✗',
        WorkflowStatus.inProgress => '⟳',
        WorkflowStatus.queued => '○',
        _ => '?',
      };

      var line = '$icon ${w.name} (${w.branch})';
      if (line.length > width) line = line.substring(0, width);
      console.write(line.padRight(width));
    }
  }
}
