import 'build_target.dart';
import 'json_read.dart';

/// Preparation steps that run before the builds, in this order.
enum PrepStep {
  doctor('flutter doctor', ['doctor', '-v']),
  clean('flutter clean', ['clean']),
  pubGet('flutter pub get', ['pub', 'get']),
  pubUpgrade('flutter pub upgrade', ['pub', 'upgrade']),
  analyze('flutter analyze', ['analyze']),
  test('flutter test', ['test']);

  const PrepStep(this.label, this.args);
  final String label;
  final List<String> args;
}

/// Options that shape each `flutter build` command.
class BuildOptions {
  BuildOptions({
    this.mode = BuildMode.release,
    this.buildName = '',
    this.buildNumber = '',
    this.obfuscate = false,
    this.splitDebugInfoDir = 'build/debug-info',
    this.dartDefines = '',
    this.dartDefineFile = '',
    this.flavor = '',
    this.targetFile = '',
    this.splitPerAbi = false,
    this.wasm = false,
    this.baseHref = '',
    this.extraArgs = '',
    this.verbose = false,
  });

  BuildMode mode;
  String buildName;
  String buildNumber;
  bool obfuscate;
  String splitDebugInfoDir;

  /// One `KEY=VALUE` per line.
  String dartDefines;
  String dartDefineFile;
  String flavor;
  String targetFile;
  bool splitPerAbi;
  bool wasm;
  String baseHref;
  String extraArgs;
  bool verbose;

  factory BuildOptions.fromJson(Map<String, dynamic> j) => BuildOptions(
    mode: BuildMode.parse(j['mode']),
    buildName: read(j, 'buildName', ''),
    buildNumber: read(j, 'buildNumber', ''),
    obfuscate: read(j, 'obfuscate', false),
    splitDebugInfoDir: read(j, 'splitDebugInfoDir', 'build/debug-info'),
    dartDefines: read(j, 'dartDefines', ''),
    dartDefineFile: read(j, 'dartDefineFile', ''),
    flavor: read(j, 'flavor', ''),
    targetFile: read(j, 'targetFile', ''),
    splitPerAbi: read(j, 'splitPerAbi', false),
    wasm: read(j, 'wasm', false),
    baseHref: read(j, 'baseHref', ''),
    extraArgs: read(j, 'extraArgs', ''),
    verbose: read(j, 'verbose', false),
  );

  Map<String, dynamic> toJson() => {
    'mode': mode.name,
    'buildName': buildName,
    'buildNumber': buildNumber,
    'obfuscate': obfuscate,
    'splitDebugInfoDir': splitDebugInfoDir,
    'dartDefines': dartDefines,
    'dartDefineFile': dartDefineFile,
    'flavor': flavor,
    'targetFile': targetFile,
    'splitPerAbi': splitPerAbi,
    'wasm': wasm,
    'baseHref': baseHref,
    'extraArgs': extraArgs,
    'verbose': verbose,
  };

  BuildOptions copy() => BuildOptions.fromJson(toJson());

  /// Number of advanced options that differ from the defaults.
  int get advancedCount => [
    obfuscate,
    dartDefines.trim().isNotEmpty,
    dartDefineFile.trim().isNotEmpty,
    flavor.trim().isNotEmpty,
    targetFile.trim().isNotEmpty,
    splitPerAbi,
    wasm,
    baseHref.trim().isNotEmpty,
    extraArgs.trim().isNotEmpty,
    verbose,
  ].where((v) => v).length;
}

/// Everything remembered about one project.
class ProjectProfile {
  ProjectProfile({
    required this.path,
    Set<PrepStep>? prep,
    Set<String>? targets,
    BuildOptions? options,
    this.autoExport = true,
    this.zipExport = true,
    this.versionFolder = true,
    this.exportDir = '',
    this.lastUsed,
  }) : prep = prep ?? {PrepStep.pubGet},
       targets = targets ?? <String>{},
       options = options ?? BuildOptions();

  String path;
  Set<PrepStep> prep;
  Set<String> targets;
  BuildOptions options;
  bool autoExport;
  bool zipExport;

  /// Put each version in its own sub-folder (`dist/my_app-1.2.0/`).
  bool versionFolder;

  /// Empty means `<project>/dist`.
  String exportDir;
  DateTime? lastUsed;

  factory ProjectProfile.fromJson(Map<String, dynamic> j) => ProjectProfile(
    path: read(j, 'path', ''),
    prep: {for (final p in readStrings(j['prep'])) ...PrepStep.values.where((s) => s.name == p)},
    targets: {
      for (final t in readStrings(j['targets']))
        if (BuildTarget.byId(t) != null) t,
    },
    options: BuildOptions.fromJson(readMap(j['options'])),
    autoExport: read(j, 'autoExport', true),
    zipExport: read(j, 'zipExport', true),
    versionFolder: read(j, 'versionFolder', true),
    exportDir: read(j, 'exportDir', ''),
    lastUsed: DateTime.tryParse(read(j, 'lastUsed', '')),
  );

  Map<String, dynamic> toJson() => {
    'path': path,
    'prep': [
      for (final p in PrepStep.values)
        if (prep.contains(p)) p.name,
    ],
    'targets': [
      for (final t in BuildTarget.all)
        if (targets.contains(t.id)) t.id,
    ],
    'options': options.toJson(),
    'autoExport': autoExport,
    'zipExport': zipExport,
    'versionFolder': versionFolder,
    'exportDir': exportDir,
    'lastUsed': lastUsed?.toIso8601String(),
  };
}
