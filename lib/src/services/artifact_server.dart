import 'dart:io';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:path/path.dart' as p;
import 'config_service.dart';

class ArtifactServer {
  final ConfigService config;
  HttpServer? _server;

  ArtifactServer(this.config);

  bool get isRunning => _server != null;

  Future<void> start({int? port}) async {
    final serverPort = port ?? config.serverPort;

    final handler = const shelf.Pipeline()
        .addMiddleware(shelf.logRequests())
        .addHandler(_handleRequest);

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, serverPort);
    stdout.writeln(
        'Artifact server running at http://${_server!.address.host}:${_server!.port}');
  }

  Future<shelf.Response> _handleRequest(shelf.Request request) async {
    final path = request.url.path;

    if (path.isEmpty || path == '/') {
      return _listProjects();
    }

    // Serve file if it exists under projects dir
    final filePath = p.join(config.projectsPath, path);
    final file = File(filePath);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      final contentType = _contentType(filePath);
      return shelf.Response.ok(bytes,
          headers: {'content-type': contentType});
    }

    // List directory if it exists
    final dir = Directory(filePath);
    if (await dir.exists()) {
      return _listDirectory(dir, path);
    }

    return shelf.Response.notFound('Not found');
  }

  Future<shelf.Response> _listProjects() async {
    final projectsDir = Directory(config.projectsPath);
    if (!await projectsDir.exists()) {
      return shelf.Response.ok(_htmlPage('No projects', '<p>No projects found.</p>'),
          headers: {'content-type': 'text/html'});
    }

    final entries = await projectsDir.list().toList();
    final links = <String>[];
    for (final entry in entries) {
      if (entry is Directory) {
        final name = p.basename(entry.path);
        // Look for build artifacts
        final artifactsDir = Directory(
            p.join(entry.path, 'build', 'app', 'outputs'));
        final hasArtifacts = await artifactsDir.exists();
        final badge = hasArtifacts ? ' ✓' : '';
        links.add('<li><a href="/$name/">$name$badge</a></li>');
      }
    }

    final body = links.isEmpty
        ? '<p>No projects found.</p>'
        : '<ul>${links.join('\n')}</ul>';

    return shelf.Response.ok(
      _htmlPage('Build Station — Projects', body),
      headers: {'content-type': 'text/html'},
    );
  }

  Future<shelf.Response> _listDirectory(Directory dir, String urlPath) async {
    final entries = await dir.list().toList();
    final links = <String>[];

    if (urlPath.isNotEmpty) {
      final parent = p.dirname(urlPath);
      links.add('<li><a href="/$parent">..</a></li>');
    }

    for (final entry in entries) {
      final name = p.basename(entry.path);
      final isDir = entry is Directory;
      final suffix = isDir ? '/' : '';
      final cleanPath = urlPath.endsWith('/') ? urlPath : '$urlPath/';
      final size = isDir ? '' : ' (${_fileSize(entry as File)})';
      links.add(
          '<li><a href="/$cleanPath$name$suffix">$name$suffix</a>$size</li>');
    }

    return shelf.Response.ok(
      _htmlPage('Index of /$urlPath', '<ul>${links.join('\n')}</ul>'),
      headers: {'content-type': 'text/html'},
    );
  }

  String _fileSize(File file) {
    try {
      final bytes = file.lengthSync();
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } catch (_) {
      return '';
    }
  }

  String _htmlPage(String title, String body) {
    return '''<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>$title</title>
  <style>
    body { font-family: monospace; max-width: 800px; margin: 40px auto; padding: 0 20px; }
    h1 { border-bottom: 1px solid #ccc; padding-bottom: 10px; }
    ul { list-style: none; padding: 0; }
    li { padding: 5px 0; }
    a { color: #0366d6; text-decoration: none; }
    a:hover { text-decoration: underline; }
  </style>
</head>
<body>
  <h1>$title</h1>
  $body
</body>
</html>''';
  }

  String _contentType(String path) {
    final ext = p.extension(path).toLowerCase();
    return switch (ext) {
      '.apk' => 'application/vnd.android.package-archive',
      '.aab' => 'application/octet-stream',
      '.json' => 'application/json',
      '.html' => 'text/html',
      '.txt' || '.log' => 'text/plain',
      _ => 'application/octet-stream',
    };
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    stdout.writeln('Artifact server stopped.');
  }
}
