// Velora Knip-style static dead-code, unused-file, unused-dependency & unused-asset checker.
// Run from project root:
//   dart run tool/knip_check.dart
//   dart run tool/knip_check.dart --strict   (exit 1 if any finding exists)

import 'dart:io';

void main(List<String> args) {
  final strict = args.contains('--strict');
  final root = Directory.current;

  final libDir = Directory('${root.path}${Platform.pathSeparator}lib');
  if (!libDir.existsSync()) {
    stderr.writeln('Error: jalankan script ini dari root folder proyek Flutter.');
    exit(2);
  }

  stdout.writeln('=== Velora Knip Check (Dead Code / Unused Files / Deps / Assets) ===\n');

  final libFiles = _collectDartFiles(libDir);
  final testDir = Directory('${root.path}${Platform.pathSeparator}test');
  final testFiles = testDir.existsSync() ? _collectDartFiles(testDir) : <File>[];

  final fileContents = <String, String>{};
  for (final f in [...libFiles, ...testFiles]) {
    fileContents[_normPath(root, f)] = f.readAsStringSync();
  }

  // 1. Reachable file graph from entrypoints (lib/main*.dart + test/**)
  final entrypoints = <String>{
    for (final f in libFiles)
      if (_isEntrypoint(_normPath(root, f))) _normPath(root, f),
    for (final f in testFiles) _normPath(root, f),
  };

  final reachable = _computeReachable(
    root: root,
    entrypoints: entrypoints,
    fileContents: fileContents,
  );

  final unusedFiles = <String>[
    for (final f in libFiles)
      if (!reachable.contains(_normPath(root, f))) _normPath(root, f),
  ]..sort();

  // 2. Unused dependencies in pubspec.yaml
  final unusedDeps = _findUnusedDependencies(root, fileContents);

  // 3. Unused assets in assets/
  final unusedAssets = _findUnusedAssets(root, fileContents);

  // 4. Unused top-level public classes/enums/mixins (referenced only in declaring file)
  final unusedSymbols = _findUnusedPublicSymbols(root, libFiles, fileContents);

  _printSection('1. Unused .dart files (unreachable from main*.dart / test/)', unusedFiles);
  _printSection('2. Unused pubspec.yaml dependencies', unusedDeps);
  _printSection('3. Unused assets/', unusedAssets);
  _printSection(
    '4. Potentially unused public types (referenced in 0 other files)',
    unusedSymbols,
    maxPrint: 30,
  );

  final criticalCount = unusedFiles.length + unusedDeps.length + unusedAssets.length;
  stdout.writeln(
    '\nSummary: ${unusedFiles.length} unused files, '
    '${unusedDeps.length} unused deps, '
    '${unusedAssets.length} unused assets, '
    '${unusedSymbols.length} potentially unused public types.',
  );

  if (strict && (criticalCount > 0 || unusedSymbols.isNotEmpty)) {
    exit(1);
  }
  if (criticalCount > 0) {
    exit(1);
  }
}

List<File> _collectDartFiles(Directory dir) {
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
}

String _normPath(Directory root, File file) {
  var rel = file.path.substring(root.path.length);
  if (rel.startsWith('/') || rel.startsWith('\\')) rel = rel.substring(1);
  return rel.replaceAll('\\', '/');
}

bool _isEntrypoint(String normPath) {
  final parts = normPath.split('/');
  return parts.length == 2 && parts[0] == 'lib' && parts[1].startsWith('main');
}

Set<String> _computeReachable({
  required Directory root,
  required Set<String> entrypoints,
  required Map<String, String> fileContents,
}) {
  final pkgName = _readPackageName(root);
  final directiveRegex = RegExp(
    r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );

  final visited = <String>{};
  final queue = <String>[...entrypoints];

  while (queue.isNotEmpty) {
    final current = queue.removeLast();
    if (!visited.add(current)) continue;
    final src = fileContents[current];
    if (src == null) continue;

    final currentDir = current.contains('/')
        ? current.substring(0, current.lastIndexOf('/'))
        : '';

    for (final m in directiveRegex.allMatches(src)) {
      final uri = m.group(1)!;
      if (uri.startsWith('dart:')) continue;

      String? target;
      if (uri.startsWith('package:')) {
        if (pkgName != null && uri.startsWith('package:$pkgName/')) {
          target = 'lib/${uri.substring('package:$pkgName/'.length)}';
        }
      } else {
        target = _resolveRelative(currentDir, uri);
      }

      if (target != null && fileContents.containsKey(target) && !visited.contains(target)) {
        queue.add(target);
      }
    }
  }

  return visited;
}

String _resolveRelative(String baseDir, String relative) {
  final segments = baseDir.isEmpty ? <String>[] : baseDir.split('/');
  for (final part in relative.split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else {
      segments.add(part);
    }
  }
  return segments.join('/');
}

String? _readPackageName(Directory root) {
  final pubspec = File('${root.path}${Platform.pathSeparator}pubspec.yaml');
  if (!pubspec.existsSync()) return null;
  final m = RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(pubspec.readAsStringSync());
  return m?.group(1);
}

List<String> _findUnusedDependencies(Directory root, Map<String, String> fileContents) {
  final pubspec = File('${root.path}${Platform.pathSeparator}pubspec.yaml');
  if (!pubspec.existsSync()) return const [];

  final lines = pubspec.readAsLinesSync();
  final deps = <String>[];
  var inDeps = false;

  for (final line in lines) {
    if (RegExp(r'^dependencies:\s*$').hasMatch(line)) {
      inDeps = true;
      continue;
    }
    if (inDeps && RegExp(r'^[a-zA-Z0-9_]+:').hasMatch(line)) {
      break;
    }
    if (!inDeps) continue;
    final m = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
    if (m != null) {
      final name = m.group(1)!;
      if (name != 'flutter' && name != 'flutter_localizations') {
        deps.add(name);
      }
    }
  }

  final allCode = fileContents.values.join('\n');
  final unused = <String>[];
  for (final dep in deps) {
    if (!allCode.contains('package:$dep/')) {
      unused.add(dep);
    }
  }
  unused.sort();
  return unused;
}

List<String> _findUnusedAssets(Directory root, Map<String, String> fileContents) {
  final assetsDir = Directory('${root.path}${Platform.pathSeparator}assets');
  if (!assetsDir.existsSync()) return const [];

  final allCode = fileContents.values.join('\n');
  final unused = <String>[];

  for (final entity in assetsDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = _normPath(root, entity);
    final baseName = rel.split('/').last;
    if (baseName.startsWith('.')) continue;
    if (!allCode.contains(rel) && !allCode.contains(baseName)) {
      unused.add(rel);
    }
  }
  unused.sort();
  return unused;
}

List<String> _findUnusedPublicSymbols(
  Directory root,
  List<File> libFiles,
  Map<String, String> fileContents,
) {
  final declRegex = RegExp(
    r'^(?:abstract\s+|base\s+|final\s+|sealed\s+|interface\s+)?(?:class|enum|mixin|typedef)\s+([A-Z][A-Za-z0-9_]*)',
    multiLine: true,
  );

  final allFiles = fileContents.keys.toList();
  final unused = <String>[];

  for (final f in libFiles) {
    final path = _normPath(root, f);
    if (_isEntrypoint(path)) continue;
    final src = fileContents[path] ?? '';

    for (final m in declRegex.allMatches(src)) {
      final symbol = m.group(1)!;
      final wordRegex = RegExp('\\b$symbol\\b');
      var usedElsewhere = false;
      for (final other in allFiles) {
        if (other == path) continue;
        if (wordRegex.hasMatch(fileContents[other]!)) {
          usedElsewhere = true;
          break;
        }
      }
      if (!usedElsewhere) {
        unused.add('$symbol ($path)');
      }
    }
  }
  unused.sort();
  return unused;
}

void _printSection(String title, List<String> items, {int maxPrint = 50}) {
  stdout.writeln('$title: ${items.length}');
  if (items.isEmpty) {
    stdout.writeln('  ✓ Clean');
    return;
  }
  for (final item in items.take(maxPrint)) {
    stdout.writeln('  - $item');
  }
  if (items.length > maxPrint) {
    stdout.writeln('  ... and ${items.length - maxPrint} more');
  }
}
