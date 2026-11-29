// Velora Design System & Security Regression Guard.
// Ensures cleaned-up anti-patterns and security weaknesses never creep back in.
//
// Run from project root:
//   dart run tool/guard_check.dart

import 'dart:io';

void main() {
  final root = Directory.current;
  final libDir = Directory('${root.path}${Platform.pathSeparator}lib');
  if (!libDir.existsSync()) {
    stderr.writeln('Error: jalankan script ini dari root folder proyek Flutter.');
    exit(2);
  }

  stdout.writeln('=== Velora Design & Security Regression Guard ===\n');

  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final findings = <String, List<String>>{
    'Raw CircularProgressIndicator (use VeloraOrbitLoader)': [],
    'Deprecated .withOpacity() (use .withValues(alpha: ...))': [],
    'Material Colors.*.shade* (use context.palette)': [],
    'Raw print() calls (use debugPrint)': [],
    'Raw Image.network() outside OfflineCachedImage': [],
    'Hardcoded Pharmacy light/muted hexes (0xFFFAF8FF / 0xFF6D7A72 / 0xFF404943)': [],
    'Mobile platform security config regressions': [],
  };

  final shadeRegex = RegExp(r'Colors\.\w+\.shade\d+');
  final rawPrintRegex = RegExp(r'(?<!debug)\bprint\s*\(');

  for (final f in dartFiles) {
    final rel = _normPath(root, f);
    final lines = f.readAsLinesSync();

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.startsWith('//')) continue;
      final loc = '$rel:${i + 1}';

      if (line.contains('CircularProgressIndicator')) {
        findings['Raw CircularProgressIndicator (use VeloraOrbitLoader)']!.add(loc);
      }
      if (line.contains('.withOpacity(')) {
        findings['Deprecated .withOpacity() (use .withValues(alpha: ...))']!.add(loc);
      }
      if (shadeRegex.hasMatch(line)) {
        findings['Material Colors.*.shade* (use context.palette)']!.add(loc);
      }
      if (rawPrintRegex.hasMatch(line)) {
        findings['Raw print() calls (use debugPrint)']!.add(loc);
      }
      if (line.contains('Image.network(') && !rel.endsWith('offline_cached_image.dart')) {
        findings['Raw Image.network() outside OfflineCachedImage']!.add(loc);
      }
      if (rel.startsWith('lib/features/pharmacy/') &&
          !rel.endsWith('pharmacy_colors.dart') &&
          !rel.endsWith('pharmacy_checkout_receipt_audit.dart')) {
        if (line.contains('0xFFFAF8FF') ||
            line.contains('0xFF6D7A72') ||
            line.contains('0xFF404943')) {
          findings['Hardcoded Pharmacy light/muted hexes (0xFFFAF8FF / 0xFF6D7A72 / 0xFF404943)']!
              .add(loc);
        }
      }
    }
  }

  // Platform security checks (AndroidManifest + iOS Info.plist)
  final manifest = File('${root.path}/android/app/src/main/AndroidManifest.xml');
  if (manifest.existsSync()) {
    final txt = manifest.readAsStringSync();
    if (txt.contains('tools:ignore="all"')) {
      findings['Mobile platform security config regressions']!
          .add('android/app/src/main/AndroidManifest.xml contains tools:ignore="all"');
    }
    if (txt.contains('android:allowBackup="true"')) {
      findings['Mobile platform security config regressions']!
          .add('android/app/src/main/AndroidManifest.xml has allowBackup="true"');
    }
    if (txt.contains('android:usesCleartextTraffic="true"')) {
      findings['Mobile platform security config regressions']!
          .add('android/app/src/main/AndroidManifest.xml enables cleartext traffic');
    }
  }

  final plist = File('${root.path}/ios/Runner/Info.plist');
  if (plist.existsSync()) {
    final txt = plist.readAsStringSync();
    if (txt.contains('NSAllowsArbitraryLoads')) {
      findings['Mobile platform security config regressions']!
          .add('ios/Runner/Info.plist contains NSAllowsArbitraryLoads (use NSAllowsLocalNetworking)');
    }
  }

  var totalErrors = 0;
  for (final entry in findings.entries) {
    final list = entry.value;
    totalErrors += list.length;
    stdout.writeln('${entry.key}: ${list.length}');
    if (list.isEmpty) {
      stdout.writeln('  ✓ Clean');
    } else {
      for (final item in list.take(20)) {
        stdout.writeln('  - $item');
      }
      if (list.length > 20) {
        stdout.writeln('  ... and ${list.length - 20} more');
      }
    }
  }

  stdout.writeln('\nSummary: $totalErrors regression findings.');
  if (totalErrors > 0) {
    exit(1);
  }
}

String _normPath(Directory root, File file) {
  var rel = file.path.substring(root.path.length);
  if (rel.startsWith('/') || rel.startsWith('\\')) rel = rel.substring(1);
  return rel.replaceAll('\\', '/');
}
