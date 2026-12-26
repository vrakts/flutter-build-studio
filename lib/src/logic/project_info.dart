import 'package:yaml/yaml.dart';

/// What we know about a project folder, read from disk.
class ProjectInfo {
  const ProjectInfo({
    required this.path,
    required this.hasPubspec,
    this.name = '',
    this.version = '',
    this.description = '',
    this.isFlutter = false,
    this.platformDirs = const {},
    this.pubspecError,
    this.releaseDebugKey = false,
  });

  final String path;
  final bool hasPubspec;
  final String name;

  /// Full version from pubspec, e.g. `1.2.3+4`.
  final String version;
  final String description;
  final bool isFlutter;

  /// Platform folders present (`android`, `ios`, `web`, `windows`, ...).
  final Set<String> platformDirs;

  /// Technical detail when pubspec.yaml cannot be read.
  final String? pubspecError;

  /// Android release builds are set to be signed with the debug key.
  final bool releaseDebugKey;

  bool get isValid => hasPubspec && pubspecError == null && isFlutter;

  /// `1.2.3` part of the version.
  String get buildName => version.split('+').first;

  /// `4` part of the version, or empty.
  String get buildNumber => version.contains('+') ? version.split('+').last : '';

  String get displayName => name.isNotEmpty ? name : path;
}

/// Parses pubspec.yaml text. Pure, so it can be unit-tested.
ProjectInfo parsePubspec(
  String path,
  String yamlText,
  Set<String> platformDirs, {
  bool releaseDebugKey = false,
}) {
  try {
    final doc = loadYaml(yamlText);
    if (doc is! YamlMap) {
      return ProjectInfo(
        path: path,
        hasPubspec: true,
        platformDirs: platformDirs,
        pubspecError: 'not a YAML map',
      );
    }
    final deps = doc['dependencies'];
    final isFlutter =
        deps is YamlMap && deps['flutter'] is YamlMap && (deps['flutter'] as YamlMap)['sdk'] == 'flutter';
    return ProjectInfo(
      path: path,
      hasPubspec: true,
      name: doc['name']?.toString() ?? '',
      version: doc['version']?.toString() ?? '',
      description: doc['description']?.toString() ?? '',
      isFlutter: isFlutter,
      releaseDebugKey: releaseDebugKey,
      platformDirs: platformDirs,
    );
  } on YamlException catch (e) {
    return ProjectInfo(path: path, hasPubspec: true, platformDirs: platformDirs, pubspecError: e.message);
  }
}
