import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../logic/artifacts.dart';

/// A copy of an artifact in the output folder.
class ExportedItem {
  const ExportedItem({
    required this.source,
    required this.path,
    required this.isDirectory,
    required this.sizeBytes,
  });

  /// The artifact it was made from (in the project's build folder).
  final Artifact source;
  final String path;
  final bool isDirectory;
  final int sizeBytes;

  String get targetId => source.targetId;
  String get name => p.basename(path);
}

/// Whether a target produces a single file (apk, aab, ipa) rather than a
/// folder (exe bundle, web site, .app).
bool producesFile(String targetId) => const {'apk', 'appbundle', 'ipa'}.contains(targetId);

/// Name of an exported artifact: `<app>-<version>-<target>-<mode><ext>`.
String exportName({
  required String app,
  required String version,
  required String targetId,
  required String mode,
  required Artifact artifact,
  required bool zip,
}) {
  final v = version.isEmpty ? '' : '-$version';
  if (artifact.symbols) return '$app$v-$targetId-$mode-symbols.zip';
  if (!artifact.isDirectory) {
    final ext = p.extension(artifact.path);
    final base = p.basenameWithoutExtension(artifact.path);
    // app-arm64-v8a-release.apk -> keep the ABI part.
    final abi = RegExp(r'^app-(.+)-' + mode + r'$').firstMatch(base)?.group(1);
    final extra = abi == null ? '' : '-$abi';
    return '$app$v-$targetId$extra-$mode$ext';
  }
  final suffix = artifact.name.endsWith('.app') ? '.app' : '';
  return '$app$v-$targetId-$mode${zip ? '.zip' : suffix}';
}

/// The folder a run's copies go to: the base folder, or a per-version
/// sub-folder of it (`dist/my_app-1.2.0`).
String exportFolder({
  required String base,
  required String app,
  required String version,
  required bool versionFolder,
}) {
  if (!versionFolder) return base;
  return p.join(base, version.isEmpty ? app : '$app-$version');
}

/// Copies or zips artifacts into [destDir]. Existing copies with the same
/// name are replaced.
Future<List<ExportedItem>> exportArtifacts({
  required List<Artifact> artifacts,
  required String destDir,
  required String app,
  required String version,
  required String mode,
  required bool zip,
  void Function(String name)? onProgress,
}) async {
  await Directory(destDir).create(recursive: true);
  final created = <ExportedItem>[];
  for (final a in artifacts) {
    final name = exportName(
      app: app,
      version: version,
      targetId: a.targetId,
      mode: mode,
      artifact: a,
      zip: zip,
    );
    final dest = p.join(destDir, name);
    onProgress?.call(name);
    var isDir = false;
    if (!a.isDirectory) {
      await File(a.path).copy(dest);
    } else if (Platform.isMacOS && a.name.endsWith('.app') && zip) {
      // ditto keeps the links and signature inside the bundle.
      final f = File(dest);
      if (await f.exists()) await f.delete();
      final r = await Process.run('ditto', ['-c', '-k', '--keepParent', a.path, dest]);
      if (r.exitCode != 0) throw FileSystemException('ditto: ${r.stderr}', dest);
    } else if (zip || a.symbols) {
      final src = a.path;
      // A .app is itself a folder: without it the zip has only its insides.
      final keepName = a.name.endsWith('.app');
      // Zipping a big bundle takes a while: keep the UI responsive.
      await Isolate.run(() async {
        final f = File(dest);
        if (f.existsSync()) f.deleteSync();
        final encoder = ZipFileEncoder();
        encoder.create(dest);
        await encoder.addDirectory(Directory(src), includeDirName: keepName);
        await encoder.close();
      });
    } else {
      await _copyDir(Directory(a.path), Directory(dest));
      isDir = true;
    }
    final size = isDir ? a.sizeBytes : await File(dest).length();
    created.add(ExportedItem(source: a, path: dest, isDirectory: isDir, sizeBytes: size));
  }
  return created;
}

Future<void> _copyDir(Directory src, Directory dest) async {
  if (await dest.exists()) await dest.delete(recursive: true);
  await dest.create(recursive: true);
  await for (final e in src.list(recursive: true, followLinks: false)) {
    final rel = p.relative(e.path, from: src.path);
    final target = p.join(dest.path, rel);
    if (e is Directory) {
      await Directory(target).create(recursive: true);
    } else if (e is File) {
      await Directory(p.dirname(target)).create(recursive: true);
      await e.copy(target);
    } else if (e is Link) {
      await Link(target).create(await e.target());
    }
  }
}
