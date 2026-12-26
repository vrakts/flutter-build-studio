import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/build_target.dart';

HostOs get currentHost {
  if (Platform.isWindows) return HostOs.windows;
  if (Platform.isMacOS) return HostOs.macos;
  return HostOs.linux;
}

enum SdkError { notFound, missingFile, badResponse, failed }

class SdkInfo {
  const SdkInfo({
    required this.executable,
    this.version = '',
    this.channel = '',
    this.dartVersion = '',
    this.revision = '',
    this.root = '',
    this.error,
    this.detail = '',
  });

  final String executable;
  final String version;
  final String channel;
  final String dartVersion;
  final String revision;
  final String root;
  final SdkError? error;

  /// Extra text for [error] (a path, an exit code and stderr, an exception).
  final String detail;

  bool get ok => error == null;
}

String get _exeName => Platform.isWindows ? 'flutter.bat' : 'flutter';

/// Candidate flutter executables, most likely first.
Future<List<String>> _candidates() async {
  final out = <String>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) out.add(p.join(root, 'bin', _exeName));
  try {
    final r = await Process.run(Platform.isWindows ? 'where' : 'which', [
      Platform.isWindows ? 'flutter.bat' : 'flutter',
    ], runInShell: Platform.isWindows);
    if (r.exitCode == 0) {
      out.addAll(LineSplitter.split(r.stdout as String).map((l) => l.trim()).where((l) => l.isNotEmpty));
    }
  } catch (_) {}
  final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';
  final local = Platform.environment['LOCALAPPDATA'] ?? '';
  for (final base in [
    if (Platform.isWindows) ...[
      r'C:\src\flutter',
      r'C:\flutter',
      r'C:\tools\flutter',
      p.join(home, 'flutter'),
      p.join(home, 'dev', 'flutter'),
      p.join(home, 'development', 'flutter'),
      p.join(home, 'Documents', 'flutter'),
      if (local.isNotEmpty) p.join(local, 'flutter'),
    ] else ...[
      p.join(home, 'flutter'),
      p.join(home, 'development', 'flutter'),
      p.join(home, 'dev', 'flutter'),
      p.join(home, 'fvm', 'default'),
      '/opt/flutter',
      '/usr/local/flutter',
      '/opt/homebrew/share/flutter',
      '/snap/flutter/current',
    ],
  ]) {
    out.add(p.join(base, 'bin', _exeName));
  }
  if (!Platform.isWindows) out.add('/snap/bin/flutter');
  return out;
}

/// The first flutter executable that exists, or null.
Future<String?> detectFlutter() async {
  for (final c in await _candidates()) {
    if (await File(c).exists()) return c;
  }
  return null;
}

/// Starts a flutter command. On Windows `flutter.bat` needs a shell.
Future<Process> startFlutter(String exe, List<String> args, {String? cwd}) => Process.start(
  exe,
  args,
  workingDirectory: cwd,
  runInShell: Platform.isWindows,
  environment: const {'NO_COLOR': '1'},
);

/// Runs `flutter --version --machine` and reads the result.
Future<SdkInfo> probeSdk(String exe) async {
  if (exe.isEmpty) {
    return const SdkInfo(executable: '', error: SdkError.notFound);
  }
  if (!await File(exe).exists()) {
    return SdkInfo(executable: exe, error: SdkError.missingFile, detail: exe);
  }
  try {
    final proc = await startFlutter(exe, ['--no-version-check', '--version', '--machine']);
    final out = proc.stdout.transform(utf8.decoder).join();
    final err = proc.stderr.transform(utf8.decoder).join();
    final code = await proc.exitCode.timeout(const Duration(minutes: 3));
    final text = await out;
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (code != 0 || start < 0 || end < start) {
      return SdkInfo(
        executable: exe,
        error: SdkError.badResponse,
        detail: 'exit code $code\n${await err}'.trim(),
      );
    }
    final j = jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    return SdkInfo(
      executable: exe,
      version: j['frameworkVersion']?.toString() ?? '',
      channel: j['channel']?.toString() ?? '',
      dartVersion: j['dartSdkVersion']?.toString() ?? '',
      revision: j['frameworkRevisionShort']?.toString() ?? j['frameworkRevision']?.toString() ?? '',
      root: j['flutterRoot']?.toString() ?? '',
    );
  } catch (e) {
    return SdkInfo(executable: exe, error: SdkError.failed, detail: '$e');
  }
}
