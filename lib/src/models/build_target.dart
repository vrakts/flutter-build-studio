/// Build targets, build modes and host operating systems.
library;

enum HostOs {
  windows('Windows'),
  linux('Linux'),
  macos('macOS');

  const HostOs(this.label);
  final String label;
}

enum BuildMode {
  release('Release'),
  profile('Profile'),
  debug('Debug');

  const BuildMode(this.label);
  final String label;

  String get flag => '--$name';

  static BuildMode parse(Object? value) =>
      BuildMode.values.firstWhere((m) => m.name == value, orElse: () => BuildMode.release);
}

/// One `flutter build <x>` target.
class BuildTarget {
  const BuildTarget({
    required this.id,
    required this.label,
    required this.command,
    required this.hosts,
    required this.platformDir,
    this.supportsFlavor = false,
    this.supportsObfuscate = true,
    this.modes = const {BuildMode.release, BuildMode.profile, BuildMode.debug},
  });

  final String id;
  final String label;

  /// Arguments after `flutter`, e.g. `['build', 'apk']`.
  final List<String> command;

  /// Host OSes that can produce this target.
  final Set<HostOs> hosts;

  /// Platform folder the project must contain; also the name used by
  /// `flutter create --platforms=<platformDir> .`.
  final String platformDir;

  final bool supportsFlavor;
  final bool supportsObfuscate;
  final Set<BuildMode> modes;

  bool canBuildOn(HostOs host) => hosts.contains(host);

  static const _anyHost = {HostOs.windows, HostOs.linux, HostOs.macos};

  static const all = <BuildTarget>[
    BuildTarget(
      id: 'windows',
      label: 'Windows',
      command: ['build', 'windows'],
      hosts: {HostOs.windows},
      platformDir: 'windows',
    ),
    BuildTarget(
      id: 'linux',
      label: 'Linux',
      command: ['build', 'linux'],
      hosts: {HostOs.linux},
      platformDir: 'linux',
    ),
    BuildTarget(
      id: 'macos',
      label: 'macOS',
      command: ['build', 'macos'],
      hosts: {HostOs.macos},
      platformDir: 'macos',
      supportsFlavor: true,
    ),
    BuildTarget(
      id: 'apk',
      label: 'Android APK',
      command: ['build', 'apk'],
      hosts: _anyHost,
      platformDir: 'android',
      supportsFlavor: true,
    ),
    BuildTarget(
      id: 'appbundle',
      label: 'Android AAB',
      command: ['build', 'appbundle'],
      hosts: _anyHost,
      platformDir: 'android',
      supportsFlavor: true,
    ),
    BuildTarget(
      id: 'ios',
      label: 'iOS',
      command: ['build', 'ios', '--no-codesign'],
      hosts: {HostOs.macos},
      platformDir: 'ios',
      supportsFlavor: true,
    ),
    BuildTarget(
      id: 'ipa',
      label: 'iOS IPA',
      command: ['build', 'ipa'],
      hosts: {HostOs.macos},
      platformDir: 'ios',
      supportsFlavor: true,
      modes: {BuildMode.release},
    ),
    BuildTarget(
      id: 'web',
      label: 'Web',
      command: ['build', 'web'],
      hosts: _anyHost,
      platformDir: 'web',
      supportsObfuscate: false,
    ),
  ];

  static BuildTarget? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }
}
