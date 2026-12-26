import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class AndroidDevice {
  const AndroidDevice(this.serial, this.state, this.model);
  final String serial;

  /// `device` when usable; `unauthorized` until the phone's owner accepts.
  final String state;
  final String model;

  bool get ready => state == 'device';
  bool get isEmulator => serial.startsWith('emulator-');
}

List<AndroidDevice> parseDevices(String output) => [
  for (final line in LineSplitter.split(output))
    if (RegExp(
          r'^(\S+)\s+(device|unauthorized|offline|no permissions|recovery|sideload)\b(.*)$',
        ).firstMatch(line)
        case final m?)
      AndroidDevice(
        m.group(1)!,
        m.group(2)!,
        RegExp(r'model:(\S+)').firstMatch(m.group(3)!)?.group(1)?.replaceAll('_', ' ') ?? m.group(1)!,
      ),
];

enum InstallError { otherKey, downgrade, wrongAbi, storage, refused, unsigned, other }

class InstallResult {
  const InstallResult(this.output, [this.error]);
  final String output;
  final InstallError? error;
  bool get ok => error == null;

  /// Only removing the installed app helps.
  bool get needsUninstall => error == InstallError.otherKey || error == InstallError.downgrade;
}

InstallResult parseInstall(int exitCode, String output) {
  final text = output.trim();
  if (exitCode == 0 && !text.contains('Failure [')) return InstallResult(text);
  return InstallResult(text, switch (text) {
    _ when text.contains('UPDATE_INCOMPATIBLE') || text.contains('signatures do not match') =>
      InstallError.otherKey,
    _ when text.contains('VERSION_DOWNGRADE') => InstallError.downgrade,
    _ when text.contains('NO_MATCHING_ABIS') => InstallError.wrongAbi,
    _ when text.contains('INSUFFICIENT_STORAGE') => InstallError.storage,
    _ when text.contains('USER_RESTRICTED') || text.contains('ABORTED') => InstallError.refused,
    _ when text.contains('NO_CERTIFICATES') => InstallError.unsigned,
    _ => InstallError.other,
  });
}

/// The APK that fits a phone: one for its architecture, or the common one.
String? pickApk(List<String> paths, List<String> abis) {
  for (final abi in abis) {
    for (final path in paths) {
      if (p.basename(path).contains('-$abi-')) return path;
    }
  }
  final split = RegExp(r'-(armeabi-v7a|arm64-v8a|x86_64|x86)-');
  return paths.where((x) => !split.hasMatch(p.basename(x))).firstOrNull;
}

/// The Android SDK folder: the project's own choice, the environment, or
/// where Android Studio puts it.
String? findAndroidSdk([String? projectPath]) {
  final env = Platform.environment;
  String? fromProject;
  if (projectPath != null) {
    try {
      fromProject = RegExp(r'^sdk\.dir=(.+)$', multiLine: true)
          .firstMatch(File(p.join(projectPath, 'android', 'local.properties')).readAsStringSync())
          ?.group(1)
          ?.trim()
          .replaceAllMapped(RegExp(r'\\(.)'), (m) => m.group(1)!);
    } catch (_) {}
  }
  final home = env['HOME'] ?? '';
  for (final dir in [
    fromProject,
    env['ANDROID_HOME'],
    env['ANDROID_SDK_ROOT'],
    if (env['LOCALAPPDATA'] != null) p.join(env['LOCALAPPDATA']!, 'Android', 'Sdk'),
    if (home.isNotEmpty) ...[p.join(home, 'Library', 'Android', 'sdk'), p.join(home, 'Android', 'Sdk')],
  ]) {
    if (dir != null && dir.isNotEmpty && Directory(p.join(dir, 'platform-tools')).existsSync()) return dir;
  }
  return null;
}

/// Folder names like `36.0.0`, newest first.
List<String> versionFolders(String dir) {
  try {
    final names = [
      for (final d in Directory(dir).listSync())
        if (d is Directory && RegExp(r'\d').hasMatch(p.basename(d.path))) p.basename(d.path),
    ];
    return names..sort((a, b) => compareVersions(b, a));
  } catch (_) {
    return const [];
  }
}

/// Compares the numbers in two versions; a pre-release is older.
int compareVersions(String a, String b) {
  List<int> nums(String s) => [for (final m in RegExp(r'\d+').allMatches(s)) int.parse(m.group(0)!)];
  final coreA = nums(a.split('-').firstWhere((x) => x.contains(RegExp(r'\d')), orElse: () => a));
  final coreB = nums(b.split('-').firstWhere((x) => x.contains(RegExp(r'\d')), orElse: () => b));
  int cmp(List<int> x, List<int> y) {
    for (var i = 0; i < x.length || i < y.length; i++) {
      final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }

  final core = cmp(coreA, coreB);
  if (core != 0) return core;
  final preA = RegExp(r'\d-\w').hasMatch(a), preB = RegExp(r'\d-\w').hasMatch(b);
  if (preA != preB) return preA ? -1 : 1;
  return cmp(nums(a), nums(b));
}

typedef Run = Future<ProcessResult> Function(String exe, List<String> args);

Future<ProcessResult> _run(String exe, List<String> args) => Process.run(
  exe,
  args,
  stdoutEncoding: const Utf8Codec(allowMalformed: true),
  stderrEncoding: const Utf8Codec(allowMalformed: true),
);

/// Installs and starts apps on phones and emulators through adb.
class AndroidInstaller {
  AndroidInstaller(this.sdk, {Run? run}) : _exec = run ?? _run;
  final String sdk;
  final Run _exec;

  static String _exe(String name) => Platform.isWindows ? '$name.exe' : name;
  String get adb => p.join(sdk, 'platform-tools', _exe('adb'));

  Future<List<AndroidDevice>> devices() async {
    final r = await _exec(adb, ['devices', '-l']);
    return parseDevices('${r.stdout}');
  }

  Future<List<String>> abis(String serial) async {
    final r = await _exec(adb, ['-s', serial, 'shell', 'getprop', 'ro.product.cpu.abilist']);
    return [
      for (final a in '${r.stdout}'.trim().split(','))
        if (a.isNotEmpty) a,
    ];
  }

  /// The application id inside an APK, or null if it cannot be read.
  Future<String?> packageOf(String apk) async {
    for (final v in versionFolders(p.join(sdk, 'build-tools'))) {
      final aapt = p.join(sdk, 'build-tools', v, _exe('aapt2'));
      if (!File(aapt).existsSync()) continue;
      final r = await _exec(aapt, ['dump', 'packagename', apk]);
      final name = '${r.stdout}'.trim();
      if (r.exitCode == 0 && RegExp(r'^[\w.]+$').hasMatch(name)) return name;
    }
    return null;
  }

  Future<bool> isInstalled(String serial, String package) async {
    final r = await _exec(adb, ['-s', serial, 'shell', 'pm', 'path', package]);
    return '${r.stdout}'.contains('package:');
  }

  Future<InstallResult> install(String serial, String apk) async {
    final r = await _exec(adb, ['-s', serial, 'install', '-r', apk]);
    return parseInstall(r.exitCode, '${r.stdout}\n${r.stderr}');
  }

  /// Removes the app and its data.
  Future<bool> uninstall(String serial, String package) async {
    final r = await _exec(adb, ['-s', serial, 'uninstall', package]);
    return '${r.stdout}'.contains('Success');
  }

  Future<bool> launch(String serial, String package) async {
    final r = await _exec(adb, [
      ...['-s', serial, 'shell', 'monkey', '-p', package],
      ...['-c', 'android.intent.category.LAUNCHER', '1'],
    ]);
    return '${r.stdout}'.contains('Events injected: 1');
  }
}
