import 'dart:io';
import 'package:buildstation/src/cli/cli_runner.dart';

Future<void> main(List<String> arguments) async {
  final runner = CliRunner();
  final exitCode = await runner.run(arguments);
  exit(exitCode);
}
