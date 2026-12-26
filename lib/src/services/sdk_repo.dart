import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'shell_path.dart';

enum FileChange { modified, added, deleted, renamed, conflict, untracked }

class ChangedFile {
  const ChangedFile(this.path, this.change);
  final String path;
  final FileChange change;

  /// `git reset --hard` leaves files alone that git does not know.
  bool get lostByForce => change != FileChange.untracked;

  /// Flutter itself rewrites this one at the end of an upgrade.
  bool get isGenerated => path == 'pubspec.lock' || path.endsWith('/pubspec.lock');
}

/// What `git status` says about the Flutter SDK.
class RepoState {
  const RepoState({this.files = const [], this.commits = const [], this.error});
  final List<ChangedFile> files;

  /// Commits that exist only on this computer.
  final List<String> commits;
  final String? error;

  List<ChangedFile> get lost => [
    for (final f in files)
      if (f.lostByForce) f,
  ];
  bool get losesNothing => error == null && lost.isEmpty && commits.isEmpty;
  bool get onlyGenerated => lost.isNotEmpty && commits.isEmpty && lost.every((f) => f.isGenerated);
}

/// Reads `git status --porcelain -z`.
List<ChangedFile> parseStatus(String out) {
  final parts = out.split('\x00');
  final files = <ChangedFile>[];
  for (var i = 0; i < parts.length; i++) {
    final entry = parts[i];
    if (entry.length < 4) continue;
    final code = entry.substring(0, 2);
    final change = switch (code) {
      '??' => FileChange.untracked,
      'AA' || 'DD' => FileChange.conflict,
      _ when code.contains('U') => FileChange.conflict,
      _ when code.contains('R') || code.contains('C') => FileChange.renamed,
      _ when code.contains('D') => FileChange.deleted,
      _ when code.contains('A') => FileChange.added,
      _ => FileChange.modified,
    };
    files.add(ChangedFile(entry.substring(3), change));
    if (change == FileChange.renamed) i++; // the old name follows
  }
  return files;
}

/// The git checkout that a Flutter SDK is.
class SdkRepo {
  SdkRepo(this.root);
  final String root;

  Future<ProcessResult> _git(List<String> args, {bool bytes = false}) => Process.run(
    ShellPath.find('git'),
    ['-c', 'core.quotepath=false', ...args],
    workingDirectory: root,
    environment: {
      ...ShellPath.environment,
      'LC_ALL': 'C',
      'GIT_OPTIONAL_LOCKS': '0',
      'GIT_TERMINAL_PROMPT': '0',
    },
    stdoutEncoding: bytes ? null : const Utf8Codec(allowMalformed: true),
    stderrEncoding: const Utf8Codec(allowMalformed: true),
  ).timeout(const Duration(minutes: 3));

  Future<void> _must(List<String> args) async {
    final r = await _git(args);
    if (r.exitCode != 0) throw ProcessException('git', args, '${r.stderr}'.trim(), r.exitCode);
  }

  Future<RepoState> state() async {
    try {
      final r = await _git(['status', '--porcelain', '-z']);
      if (r.exitCode != 0) return RepoState(error: '${r.stderr}'.trim());
      // Fails without an upstream: then there is nothing to compare with.
      final log = await _git(['log', '--oneline', '-n', '50', '@{upstream}..HEAD']);
      return RepoState(
        files: parseStatus(r.stdout as String),
        commits: log.exitCode == 0
            ? const LineSplitter().convert(log.stdout as String).where((l) => l.isNotEmpty).toList()
            : const [],
      );
    } catch (e) {
      return RepoState(error: '$e');
    }
  }

  /// What changed inside a file, as `git diff` shows it.
  Future<String> diff(ChangedFile file) async {
    try {
      final r = await _git(['diff', 'HEAD', '--no-color', '--', file.path]);
      final text = '${r.exitCode == 0 ? r.stdout : r.stderr}'.trim();
      return text.length > 20000 ? '${text.substring(0, 20000)}\n…' : text;
    } catch (e) {
      return '$e';
    }
  }

  /// Keeps what `--force` throws away: the changes as a patch in [folder],
  /// the commits as a branch. Returns the patch, or null when no file has
  /// changes. Throws when something could not be kept.
  Future<String?> backup(String folder, RepoState state, DateTime now) async {
    final stamp = now.toIso8601String().substring(0, 19).replaceAll(':', '-');
    if (state.commits.isNotEmpty) await _must(['branch', 'build-studio-backup-$stamp']);
    if (state.lost.isEmpty) return null;
    final r = await _git(['diff', 'HEAD', '--binary', '--no-color'], bytes: true);
    if (r.exitCode != 0) throw ProcessException('git', const ['diff'], '${r.stderr}'.trim(), r.exitCode);
    final patch = r.stdout as List<int>;
    if (patch.isEmpty) return null; // only line endings differ
    final file = File(p.join(folder, 'flutter-changes-$stamp.patch'));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(patch, flush: true);
    return file.path;
  }

  Future<void> allowLongPaths() => _must(['config', 'core.longpaths', 'true']);

  Future<void> trustFolder() =>
      _must(['config', '--global', '--add', 'safe.directory', root.replaceAll(r'\', '/')]);

  /// Removes a lock left behind by a git that crashed. False while a git
  /// is running: then the lock is real.
  Future<bool> removeLock() async {
    final running = Platform.isWindows
        ? await Process.run('tasklist', ['/FI', 'IMAGENAME eq git.exe', '/NH'])
        : await Process.run('pgrep', ['-x', 'git']);
    final busy = Platform.isWindows
        ? '${running.stdout}'.toLowerCase().contains('git.exe')
        : '${running.stdout}'.trim().isNotEmpty;
    if (busy) return false;
    for (final name in ['index.lock', 'HEAD.lock', 'config.lock', 'shallow.lock', 'packed-refs.lock']) {
      final lock = File(p.join(root, '.git', name));
      if (await lock.exists()) await lock.delete();
    }
    return true;
  }
}
