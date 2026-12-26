import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../models/build_target.dart';
import 'android_device.dart';
import 'shell_path.dart';

/// A program or library that builds rely on.
class ToolInfo {
  const ToolInfo(this.name, this.version, {this.detail = '', this.needed = false});
  final String name;

  /// Null when it was not found.
  final String? version;

  /// Where it is, or what it is for.
  final String detail;

  /// The selected project cannot be built without it.
  final bool needed;

  bool get found => version != null;
}

class ToolReport {
  const ToolReport({required this.computer, required this.project, required this.packages});
  final List<ToolInfo> computer;
  final List<ToolInfo> project;

  /// Packages named in pubspec.yaml, with the versions in pubspec.lock.
  final List<ToolInfo> packages;

  int get missing => computer.where((t) => t.needed && !t.found).length;
}

String? _read(String path) {
  try {
    return File(path).readAsStringSync();
  } catch (_) {
    return null;
  }
}

String? _find(String? text, String pattern) =>
    text == null ? null : RegExp(pattern, multiLine: true).firstMatch(text)?.group(1);

/// Gradle, Android plugin and Kotlin versions of a project.
List<ToolInfo> projectTools(String dir) {
  final android = p.join(dir, 'android');
  if (!Directory(android).existsSync()) return const [];
  final settings = [
    for (final f in ['settings.gradle.kts', 'settings.gradle', 'build.gradle.kts', 'build.gradle'])
      _read(p.join(android, f)) ?? '',
  ].join('\n');
  String? plugin(String id) =>
      _find(settings, '''id\\s*\\(?\\s*["']$id["']\\s*\\)?\\s*version\\s*\\(?\\s*["']([^"']+)''');
  return [
    ToolInfo(
      'Gradle',
      _find(
        _read(p.join(android, 'gradle', 'wrapper', 'gradle-wrapper.properties')),
        r'distributionUrl=.*gradle-([\d.]+(?:-[\w-]+?)?)-(?:bin|all)\.zip',
      ),
      detail: 'gradle-wrapper.properties',
    ),
    ToolInfo(
      'Android Gradle Plugin',
      plugin(r'com\.android\.application') ?? _find(settings, r'com\.android\.tools\.build:gradle:([\w.-]+)'),
      detail: 'settings.gradle',
    ),
    ToolInfo(
      'Kotlin',
      plugin(r'org\.jetbrains\.kotlin\.android') ?? _find(settings, r'''kotlin_version\s*=\s*["']([^"']+)'''),
      detail: 'settings.gradle',
    ),
  ];
}

List<ToolInfo> lockedPackages(String? lock) {
  if (lock == null) return const [];
  try {
    final packages = (loadYaml(lock) as YamlMap)['packages'] as YamlMap;
    return [
      for (final e in packages.entries)
        if ('${e.value['dependency']}'.startsWith('direct') && e.value['source'] != 'sdk')
          ToolInfo('${e.key}', '${e.value['version']}', detail: '${e.value['dependency']}'.split(' ').last),
    ];
  } catch (_) {
    return const [];
  }
}

Future<String?> _output(String exe, List<String> args) async {
  try {
    final r = await Process.run(
      ShellPath.find(exe),
      args,
      environment: ShellPath.environment,
      stdoutEncoding: const Utf8Codec(allowMalformed: true),
    );
    return r.exitCode == 0 ? (r.stdout as String).trim() : null;
  } catch (_) {
    return null;
  }
}

/// Looks for the tools directly (folders, version files): `flutter doctor`
/// would take many seconds for the same.
Future<ToolReport> detectTools(HostOs host, String? projectPath, Set<String> dirs) async {
  final env = Platform.environment;
  final android = dirs.contains('android');
  final tools = <ToolInfo>[];

  final git = await _output('git', ['--version']);
  tools.add(ToolInfo('Git', git == null ? null : _find(git, r'(\d+\.\d+[\w.]*)') ?? git, needed: true));

  if (host == HostOs.windows) {
    final windows = dirs.contains('windows');
    final vswhere = p.join(
      env['ProgramFiles(x86)'] ?? r'C:\Program Files (x86)',
      'Microsoft Visual Studio',
      'Installer',
      'vswhere.exe',
    );
    Future<Map<String, dynamic>?> vs(List<String> more) async {
      final out = await _output(vswhere, [
        ...['-latest', '-prerelease', '-products', '*', '-format', 'json', '-utf8'],
        ...more,
      ]);
      try {
        return (jsonDecode(out!) as List).first as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }

    // Prefer an installation that has the C++ tools.
    final cpp = await vs(['-requires', 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64']);
    final any = cpp ?? await vs([]);
    tools
      ..add(
        ToolInfo(
          any == null ? 'Visual Studio' : '${any['displayName']}',
          any == null
              ? null
              : '${(any['catalog'] as Map?)?['productDisplayVersion'] ?? any['installationVersion']}',
          detail: '${any?['installationPath'] ?? ''}',
          needed: windows,
        ),
      )
      ..add(
        ToolInfo(
          'C++ (MSVC)',
          cpp == null
              ? null
              : versionFolders(p.join('${cpp['installationPath']}', 'VC', 'Tools', 'MSVC')).firstOrNull,
          detail: 'Desktop development with C++',
          needed: windows,
        ),
      )
      ..add(
        ToolInfo(
          'Windows SDK',
          versionFolders(
            p.join(env['ProgramFiles(x86)'] ?? r'C:\Program Files (x86)', 'Windows Kits', '10', 'Lib'),
          ).firstOrNull,
          needed: windows,
        ),
      );
  }
  if (host == HostOs.macos) {
    final apple = dirs.contains('ios') || dirs.contains('macos');
    tools
      ..add(
        ToolInfo('Xcode', _find(await _output('xcodebuild', ['-version']), r'Xcode ([\d.]+)'), needed: apple),
      )
      ..add(ToolInfo('CocoaPods', await _output('pod', ['--version']), needed: apple));
  }
  if (host == HostOs.linux) {
    final linux = dirs.contains('linux');
    for (final t in ['clang++', 'cmake', 'ninja']) {
      tools.add(ToolInfo(t, _find(await _output(t, ['--version']), r'(\d+\.\d+[\w.]*)'), needed: linux));
    }
  }

  // Android Studio and the Java it brings, which flutter prefers.
  String? studio;
  for (final dir in [
    p.join(env['ProgramFiles'] ?? r'C:\Program Files', 'Android', 'Android Studio'),
    '/Applications/Android Studio.app/Contents',
    '/opt/android-studio',
    p.join(env['HOME'] ?? '', 'android-studio'),
  ]) {
    if (Directory(dir).existsSync()) {
      studio = dir;
      break;
    }
  }
  String? studioVersion;
  if (studio != null) {
    final info =
        _read(p.join(studio, 'product-info.json')) ?? _read(p.join(studio, 'Resources', 'product-info.json'));
    studioVersion =
        _find(info, r'"dataDirectoryName"\s*:\s*"AndroidStudio([\d.]+)"') ??
        _find(info, r'"version"\s*:\s*"([^"]+)"') ??
        '?';
  }
  tools.add(ToolInfo('Android Studio', studioVersion, detail: studio ?? ''));

  String? java, javaHome;
  for (final dir in [
    if (studio != null) ...[p.join(studio, 'jbr'), p.join(studio, 'jbr', 'Contents', 'Home')],
    env['JAVA_HOME'] ?? '',
  ]) {
    if (dir.isEmpty) continue;
    java = _find(_read(p.join(dir, 'release')), r'JAVA_VERSION="([^"]+)"');
    javaHome = dir;
    if (java != null) break;
  }
  tools.add(ToolInfo('Java (JDK)', java, detail: java == null ? '' : javaHome!, needed: android));

  final sdk = findAndroidSdk(projectPath);
  String? newest(String folder) => sdk == null ? null : versionFolders(p.join(sdk, folder)).firstOrNull;
  tools
    ..add(
      ToolInfo(
        'Android SDK',
        newest('platforms')?.replaceFirst('android-', 'API '),
        detail: sdk ?? '',
        needed: android,
      ),
    )
    ..add(ToolInfo('Android build-tools', newest('build-tools'), needed: android))
    ..add(ToolInfo('Android NDK', newest('ndk')))
    ..add(
      ToolInfo(
        'adb (platform-tools)',
        sdk == null
            ? null
            : _find(
                _read(p.join(sdk, 'platform-tools', 'source.properties')),
                r'Pkg\.Revision\s*=\s*([\w.]+)',
              ),
      ),
    );

  if (dirs.contains('web')) {
    String? chrome;
    if (host == HostOs.windows) {
      for (final base in [env['ProgramFiles'], env['ProgramFiles(x86)'], env['LOCALAPPDATA']]) {
        if (base == null) continue;
        chrome ??= versionFolders(p.join(base, 'Google', 'Chrome', 'Application')).firstOrNull;
      }
    } else {
      chrome = _find(
        await _output(
          host == HostOs.macos
              ? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
              : 'google-chrome',
          ['--version'],
        ),
        r'([\d.]+)',
      );
    }
    tools.add(ToolInfo('Chrome', chrome));
  }

  return ToolReport(
    computer: tools,
    project: projectPath == null ? const [] : projectTools(projectPath),
    packages: projectPath == null ? const [] : lockedPackages(_read(p.join(projectPath, 'pubspec.lock'))),
  );
}
