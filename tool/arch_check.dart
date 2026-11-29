// Velora Architecture & Structure Checker (Layer boundaries, vertical isolation,
// circular imports, file naming conventions, and modularity file-size budget).
//
// Run from project root:
//   dart run tool/arch_check.dart
//   dart run tool/arch_check.dart --strict   (also fail on oversized files > 700 lines)

import 'dart:io';

const int _maxRecommendedLines = 700;

/// Isolated business verticals that should not directly depend on each other.
const Set<String> _isolatedVerticals = {
  'fnb',
  'fnb_customer',
  'pharmacy',
  'sales',
  'marketplace',
};

/// Intentional companion vertical dependencies allowed by architecture.
const Set<String> _allowedVerticalPairs = {
  'fnb_customer->fnb',
};

void main(List<String> args) {
  final strict = args.contains('--strict');
  final root = Directory.current;
  final libDir = Directory('${root.path}${Platform.pathSeparator}lib');

  if (!libDir.existsSync()) {
    stderr.writeln('Error: jalankan script ini dari root folder proyek Flutter.');
    exit(2);
  }

  stdout.writeln('=== Velora Architecture & Structure Check ===\n');

  final pkgName = _readPackageName(root);
  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final graph = <String, List<String>>{};
  final coreViolations = <String>[];
  final crossVerticalViolations = <String>[];
  final namingViolations = <String>[];
  final oversizedFiles = <String>[];

  final importRegex = RegExp(
    r'''^\s*import\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  final snakeCaseRegex = RegExp(r'^[a-z0-9_]+\.dart$');

  for (final f in dartFiles) {
    final rel = _normPath(root, f);
    final fileName = rel.split('/').last;
    final src = f.readAsStringSync();
    final lineCount = '\n'.allMatches(src).length + 1;

    if (!snakeCaseRegex.hasMatch(fileName)) {
      namingViolations.add(rel);
    }

    if (lineCount > _maxRecommendedLines) {
      oversizedFiles.add('$rel ($lineCount lines)');
    }

    final baseDir = rel.contains('/') ? rel.substring(0, rel.lastIndexOf('/')) : '';
    final targets = <String>[];

    for (final m in importRegex.allMatches(src)) {
      final uri = m.group(1)!;
      if (uri.startsWith('dart:')) continue;

      String? target;
      if (uri.startsWith('package:')) {
        if (pkgName != null && uri.startsWith('package:$pkgName/')) {
          target = 'lib/${uri.substring('package:$pkgName/'.length)}';
        }
      } else {
        target = _resolveRelative(baseDir, uri);
      }

      if (target == null) continue;
      targets.add(target);

      // 1. Core must not import features
      if (rel.startsWith('lib/core/') && target.startsWith('lib/features/')) {
        coreViolations.add('$rel  -->  $target');
      }

      // 2. Isolated verticals must not import each other (except allowed companion pairs)
      final srcFeature = _featureName(rel);
      final dstFeature = _featureName(target);
      if (srcFeature != null &&
          dstFeature != null &&
          srcFeature != dstFeature &&
          _isolatedVerticals.contains(srcFeature) &&
          _isolatedVerticals.contains(dstFeature) &&
          !_allowedVerticalPairs.contains('$srcFeature->$dstFeature')) {
        crossVerticalViolations.add('$rel ($srcFeature)  -->  $target ($dstFeature)');
      }
    }

    graph[rel] = targets;
  }

  // 3. Detect circular imports via DFS
  final cycles = _findCycles(graph);

  _printSection('1. Core -> Features boundary violations', coreViolations);
  _printSection('2. Cross-vertical isolation violations', crossVerticalViolations);
  _printSection('3. Circular imports', cycles);
  _printSection('4. Non-snake_case file names', namingViolations);
  _printSection(
    '5. Oversized files (> $_maxRecommendedLines lines, advisory)',
    oversizedFiles,
    maxPrint: 20,
  );

  final errorCount = coreViolations.length +
      crossVerticalViolations.length +
      cycles.length +
      namingViolations.length;

  stdout.writeln(
    '\nSummary: $errorCount structural errors, ${oversizedFiles.length} oversized files.',
  );

  if (errorCount > 0 || (strict && oversizedFiles.isNotEmpty)) {
    exit(1);
  }
}

String _normPath(Directory root, File file) {
  var rel = file.path.substring(root.path.length);
  if (rel.startsWith('/') || rel.startsWith('\\')) rel = rel.substring(1);
  return rel.replaceAll('\\', '/');
}

String? _featureName(String normPath) {
  final parts = normPath.split('/');
  if (parts.length >= 3 && parts[0] == 'lib' && parts[1] == 'features') {
    return parts[2];
  }
  return null;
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

List<String> _findCycles(Map<String, List<String>> graph) {
  const unvisited = 0;
  const visiting = 1;
  const done = 2;

  final state = <String, int>{};
  final stack = <String>[];
  final seenCycles = <String>{};
  final results = <String>[];

  void dfs(String node) {
    state[node] = visiting;
    stack.add(node);

    for (final next in graph[node] ?? const <String>[]) {
      if (!graph.containsKey(next)) continue;
      final s = state[next] ?? unvisited;
      if (s == visiting) {
        final idx = stack.indexOf(next);
        if (idx != -1) {
          final cycleNodes = [...stack.sublist(idx), next];
          final canonical = ([...stack.sublist(idx)]..sort()).join('|');
          if (seenCycles.add(canonical)) {
            results.add(cycleNodes.join(' -> '));
          }
        }
      } else if (s == unvisited) {
        dfs(next);
      }
    }

    stack.removeLast();
    state[node] = done;
  }

  for (final node in graph.keys) {
    if ((state[node] ?? unvisited) == unvisited) {
      dfs(node);
    }
  }

  return results;
}

void _printSection(String title, List<String> items, {int maxPrint = 40}) {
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
