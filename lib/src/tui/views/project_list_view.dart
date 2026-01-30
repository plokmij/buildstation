import 'package:dart_console/dart_console.dart';

class ProjectListView {
  final Console console;
  final List<Map<String, dynamic>> projects;
  int selectedIndex;

  ProjectListView(this.console, this.projects, {this.selectedIndex = 0});

  void render(int startRow, int startCol, int width, int height) {
    console.cursorPosition = Coordinate(startRow, startCol);
    console.setForegroundColor(ConsoleColor.cyan);
    console.write('Projects'.padRight(width));
    console.resetColorAttributes();

    console.cursorPosition = Coordinate(startRow + 1, startCol);
    console.write('─' * width);

    for (var i = 0; i < height - 2 && i < projects.length; i++) {
      console.cursorPosition = Coordinate(startRow + 2 + i, startCol);
      final name = projects[i]['name'] as String? ?? '';

      if (i == selectedIndex) {
        console.setBackgroundColor(ConsoleColor.blue);
        console.setForegroundColor(ConsoleColor.white);
        console.write('> ${name.padRight(width - 2)}');
        console.resetColorAttributes();
      } else {
        console.write('  ${name.padRight(width - 2)}');
      }
    }

    // Clear remaining lines
    for (var i = projects.length; i < height - 2; i++) {
      console.cursorPosition = Coordinate(startRow + 2 + i, startCol);
      console.write(' ' * width);
    }
  }

  void moveUp() {
    if (selectedIndex > 0) selectedIndex--;
  }

  void moveDown() {
    if (selectedIndex < projects.length - 1) selectedIndex++;
  }

  Map<String, dynamic>? get selectedProject {
    if (projects.isEmpty) return null;
    return projects[selectedIndex];
  }
}
