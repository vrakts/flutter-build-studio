import 'dart:io';

import 'package:path/path.dart' as p;

import '../../l10n/app_localizations.dart';
import '../models/build_target.dart';

/// Something a build produced: a file (apk, aab, ipa) or a folder (exe bundle,
/// web site, .app).
class Artifact {
  Artifact({
    required this.targetId,
    required this.path,
    required this.isDirectory,
    required this.sizeBytes,
    required this.modified,
    this.symbols = false,
  });

  final String targetId;
  final String path;
  final bool isDirectory;
  final int sizeBytes;
  final DateTime modified;

  /// Debug symbols of an obfuscated build, not something to install.
  final bool symbols;

  String get name => p.basename(path);
}

/// Where to look for a target's output. Each rule is a folder relative to
/// the project plus a test on the entries inside it. Pure, for testing.
class ArtifactRule {
  const ArtifactRule(this.dir, this.match, {this.self = false, this.recursive = false});

  /// Folder relative to the project root.
  final String dir;

  /// Tests an entry name inside [dir] (unused when [self] is set).
  final bool Function(String name, bool isDir) match;

  /// The folder itself is the artifact.
  final bool self;
  final bool recursive;
}

String _cap(String s) => s[0].toUpperCase() + s.substring(1);

List<ArtifactRule> artifactRules(BuildTarget t, BuildMode m) {
  final mode = m.name;
  final modeCap = _cap(mode);
  switch (t.id) {
    case 'windows':
      return [
        for (final arch in ['x64', 'arm64'])
          ArtifactRule('build/windows/$arch/runner/$modeCap', (_, _) => true, self: true),
      ];
    case 'linux':
      return [
        for (final arch in ['x64', 'arm64'])
          ArtifactRule('build/linux/$arch/$mode/bundle', (_, _) => true, self: true),
      ];
    case 'macos':
      return [ArtifactRule('build/macos/Build/Products/$modeCap', (n, d) => d && n.endsWith('.app'))];
    case 'apk':
      return [ArtifactRule('build/app/outputs/flutter-apk', (n, d) => !d && n.endsWith('-$mode.apk'))];
    case 'appbundle':
      return [ArtifactRule('build/app/outputs/bundle', (n, d) => !d && n.endsWith('.aab'), recursive: true)];
    case 'ios':
      return [
        ArtifactRule('build/ios/iphoneos', (n, d) => d && n.endsWith('.app')),
        ArtifactRule('build/ios/$modeCap-iphoneos', (n, d) => d && n.endsWith('.app')),
      ];
    case 'ipa':
      return [ArtifactRule('build/ios/ipa', (n, d) => !d && n.endsWith('.ipa'))];
    case 'web':
      return [ArtifactRule('build/web', (_, _) => true, self: true)];
  }
  return const [];
}

/// The folder the user is most likely to want opened for a target.
String outputFolder(BuildTarget t, BuildMode m) {
  final rules = artifactRules(t, m);
  return rules.isEmpty ? 'build' : rules.first.dir;
}

Future<({int size, DateTime newest})> _measure(FileSystemEntity e) async {
  if (e is File) {
    final s = await e.stat();
    return (size: s.size, newest: s.modified);
  }
  var size = 0;
  var newest = DateTime(1970);
  await for (final f in (e as Directory).list(recursive: true, followLinks: false)) {
    if (f is File) {
      final s = await f.stat();
      size += s.size;
      if (s.modified.isAfter(newest)) newest = s.modified;
    }
  }
  return (size: size, newest: newest);
}

final _abi = RegExp(r'^app-(armeabi-v7a|arm64-v8a|x86_64|x86)-');

/// Whether an .apk/.aab file name belongs to a build with these options.
bool matchesOptions(String name, BuildMode m, {String flavor = '', bool splitPerAbi = false}) {
  final base = p.basenameWithoutExtension(name).toLowerCase();
  if (p.extension(name) == '.apk' && _abi.hasMatch(base) != splitPerAbi) return false;
  final rest = base.replaceFirst(_abi, 'app-');
  return rest == (flavor.isEmpty ? 'app-${m.name}' : 'app-${flavor.toLowerCase()}-${m.name}');
}

/// Finds what a successful build of [t] left behind. Outputs newer than
/// [since] win. When nothing changed since the last build, flutter leaves
/// the files as they are: then the newest existing ones are the result.
Future<List<Artifact>> findArtifacts(
  String projectDir,
  BuildTarget t,
  BuildMode m, {
  DateTime? since,
  String flavor = '',
  bool splitPerAbi = false,
}) async {
  final found = <Artifact>[];
  for (final rule in artifactRules(t, m)) {
    final dir = Directory(p.normalize(p.join(projectDir, rule.dir)));
    if (!await dir.exists()) continue;
    final entries = <FileSystemEntity>[];
    if (rule.self) {
      entries.add(dir);
    } else {
      await for (final e in dir.list(recursive: rule.recursive, followLinks: false)) {
        final isDir = e is Directory;
        if (!rule.match(p.basename(e.path), isDir)) continue;
        // Bundles: only the mode-specific folder (e.g. .../release/app.aab).
        if (t.id == 'appbundle' && !p.basename(p.dirname(e.path)).toLowerCase().endsWith(m.name)) {
          continue;
        }
        entries.add(e);
      }
    }
    for (final e in entries) {
      final info = await _measure(e);
      found.add(
        Artifact(
          targetId: t.id,
          path: e.path,
          isDirectory: e is Directory,
          sizeBytes: info.size,
          modified: info.newest,
        ),
      );
    }
  }
  if (found.isEmpty) return found;
  // Leftovers of other flavors or ABI choices sit in the same folder.
  if (t.platformDir == 'android') {
    final exact = [
      for (final a in found)
        if (matchesOptions(a.name, m, flavor: flavor, splitPerAbi: splitPerAbi)) a,
    ];
    if (exact.isNotEmpty) return exact;
  }
  if (since == null) return found;
  final fresh = found.where((a) => !a.modified.isBefore(since)).toList();
  if (fresh.isNotEmpty) return fresh;
  final newest = found.map((a) => a.modified).reduce((a, b) => a.isAfter(b) ? a : b);
  final batch = newest.subtract(const Duration(minutes: 1));
  return found.where((a) => !a.modified.isBefore(batch)).toList();
}

/// The debug symbols that an obfuscated build of [t] wrote, if any.
Future<Artifact?> findSymbols(String projectDir, BuildTarget t, String symbolsDir) async {
  final dir = Directory(p.normalize(p.join(projectDir, symbolsDir, t.id)));
  if (!await dir.exists()) return null;
  final info = await _measure(dir);
  if (info.size == 0) return null;
  return Artifact(
    targetId: t.id,
    path: dir.path,
    isDirectory: true,
    sizeBytes: info.size,
    modified: info.newest,
    symbols: true,
  );
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var v = bytes / 1024;
  var i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(v >= 100 ? 0 : 1)} ${units[i]}';
}

String formatDuration(Duration d, AppLocalizations l) {
  final s = d.inSeconds;
  if (s < 60) return l.durSeconds(s);
  final m = d.inMinutes;
  if (m < 60) return l.durMinutes(m, (s % 60).toString().padLeft(2, '0'));
  return l.durHours(d.inHours, m % 60);
}
