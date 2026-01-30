import 'dart:io';
import 'package:yaml/yaml.dart';
import 'package:path/path.dart' as p;

class ConfigService {
  static final String configDir = p.join(
    Platform.environment['HOME'] ?? '/root',
    '.buildstation',
  );
  static final String configFile = p.join(configDir, 'config.yaml');
  static final String projectsDir = p.join(configDir, 'projects');
  static final String historyFile = p.join(configDir, 'history.json');

  Map<String, dynamic> _config = {};

  Future<void> load() async {
    final file = File(configFile);
    if (await file.exists()) {
      final content = await file.readAsString();
      final yaml = loadYaml(content);
      if (yaml is YamlMap) {
        _config = _yamlToMap(yaml);
      }
    }
  }

  Map<String, dynamic> _yamlToMap(YamlMap yaml) {
    final map = <String, dynamic>{};
    for (final entry in yaml.entries) {
      final key = entry.key.toString();
      if (entry.value is YamlMap) {
        map[key] = _yamlToMap(entry.value as YamlMap);
      } else if (entry.value is YamlList) {
        map[key] = (entry.value as YamlList).toList();
      } else {
        map[key] = entry.value;
      }
    }
    return map;
  }

  Future<void> save() async {
    await Directory(configDir).create(recursive: true);
    final buffer = StringBuffer();
    _writeYaml(buffer, _config, 0);
    await File(configFile).writeAsString(buffer.toString());
  }

  void _writeYaml(StringBuffer buf, Map<String, dynamic> map, int indent) {
    final prefix = '  ' * indent;
    for (final entry in map.entries) {
      if (entry.value is Map<String, dynamic>) {
        buf.writeln('$prefix${entry.key}:');
        _writeYaml(buf, entry.value as Map<String, dynamic>, indent + 1);
      } else if (entry.value is List) {
        buf.writeln('$prefix${entry.key}:');
        for (final item in entry.value as List) {
          if (item is Map<String, dynamic>) {
            buf.writeln('$prefix  -');
            _writeYaml(buf, item, indent + 2);
          } else {
            buf.writeln('$prefix  - $item');
          }
        }
      } else {
        buf.writeln('$prefix${entry.key}: ${entry.value}');
      }
    }
  }

  String? get githubToken => _config['github_token'] as String?;
  set githubToken(String? value) => _config['github_token'] = value;

  int get serverPort => (_config['server_port'] as int?) ?? 8080;
  set serverPort(int value) => _config['server_port'] = value;

  String get projectsPath =>
      (_config['projects_path'] as String?) ?? projectsDir;

  List<Map<String, dynamic>> get projects {
    final list = _config['projects'];
    if (list is List) {
      return list.cast<Map<String, dynamic>>();
    }
    return [];
  }

  void addProject(Map<String, dynamic> project) {
    final list = _config['projects'] as List? ?? [];
    list.add(project);
    _config['projects'] = list;
  }

  void removeProject(String name) {
    final list = _config['projects'] as List? ?? [];
    list.removeWhere(
        (p) => (p as Map<String, dynamic>)['name'] == name);
    _config['projects'] = list;
  }

  Future<void> ensureDirectories() async {
    await Directory(configDir).create(recursive: true);
    await Directory(projectsPath).create(recursive: true);
  }
}
