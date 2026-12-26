import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/build_target.dart';
import 'shell_path.dart';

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
    if (Platform.isWindows) {
      final r = await Process.run('where', ['flutter.bat'], runInShell: true);
      if (r.exitCode == 0) {
        out.addAll(LineSplitter.split(r.stdout as String).map((l) => l.trim()).where((l) => l.isNotEmpty));
      }
    } else if (ShellPath.find('flutter') case final found when found != 'flutter') {
      out.add(found);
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
      '/usr/local/share/flutter',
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

/// Characters that cmd.exe would interpret instead of passing on.
final _cmdSpecial = RegExp(r'[\s&|<>^%!"()]');

bool needsDirectLaunch(List<String> args) => args.any(_cmdSpecial.hasMatch);

/// Starts a flutter command. On Windows `flutter.bat` runs through cmd.exe,
/// which breaks arguments with special characters (`&`, `%`, spaces...).
/// Those go straight to the program that flutter.bat itself starts:
/// `dart flutter_tools.snapshot`. [root] is the SDK folder, for when [exe]
/// is only a shortcut to it.
Future<Process> startFlutter(
  String exe,
  List<String> args, {
  String? cwd,
  String root = '',
  Map<String, String> environment = const {},
}) async {
  final env = {'NO_COLOR': '1', ...ShellPath.environment, ...environment};
  if (Platform.isWindows && needsDirectLaunch(args)) {
    for (final sdk in [p.dirname(p.dirname(exe)), if (root.isNotEmpty) p.normalize(root)]) {
      final dart = p.join(sdk, 'bin', 'cache', 'dart-sdk', 'bin', 'dart.exe');
      final tool = p.join(sdk, 'bin', 'cache', 'flutter_tools.snapshot');
      final packages = p.join(sdk, 'packages', 'flutter_tools', '.dart_tool', 'package_config.json');
      if (!File(dart).existsSync() || !File(tool).existsSync()) continue;
      return Process.start(
        dart,
        [if (File(packages).existsSync()) '--packages=$packages', tool, ...args],
        workingDirectory: cwd,
        environment: {...env, 'FLUTTER_ROOT': sdk},
      );
    }
    throw ProcessException(exe, args, 'flutter_tools.snapshot not found; run "flutter --version" once');
  }
  return Process.start(exe, args, workingDirectory: cwd, runInShell: Platform.isWindows, environment: env);
}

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
    // cmd.exe messages come in the system's code page, not UTF-8.
    const decoder = Utf8Decoder(allowMalformed: true);
    final out = proc.stdout.transform(decoder).join();
    final err = proc.stderr.transform(decoder).join();
    final code = await proc.exitCode.timeout(
      const Duration(minutes: 3),
      onTimeout: () {
        proc.kill();
        throw TimeoutException('flutter --version');
      },
    );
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
