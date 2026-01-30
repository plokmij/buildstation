import 'package:dart_console/dart_console.dart';

class LogView {
  final Console console;
  final List<String> _lines = [];
  int maxLines;

  LogView(this.console, {this.maxLines = 100});

  void addLine(String line) {
    _lines.add(line);
    if (_lines.length > maxLines) {
      _lines.removeAt(0);
    }
  }

  void clear() => _lines.clear();

  void render(int startRow, int startCol, int width, int height) {
    console.cursorPosition = Coordinate(startRow, startCol);
    console.setForegroundColor(ConsoleColor.cyan);
    console.write('Build Log'.padRight(width));
    console.resetColorAttributes();

    console.cursorPosition = Coordinate(startRow + 1, startCol);
    console.write('─' * width);

    // Show the last N lines that fit
    final visibleLines = height - 2;
    final startIdx = _lines.length > visibleLines
        ? _lines.length - visibleLines
        : 0;

    for (var i = 0; i < visibleLines; i++) {
      console.cursorPosition = Coordinate(startRow + 2 + i, startCol);
      final lineIdx = startIdx + i;
      if (lineIdx < _lines.length) {
        var line = _lines[lineIdx].replaceAll('\n', '').replaceAll('\r', '');
        if (line.length > width) line = line.substring(0, width);
        console.write(line.padRight(width));
      } else {
        console.write(' ' * width);
      }
    }
  }
}
