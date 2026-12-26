import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'json_read.dart';
import 'project_profile.dart';

/// One finished run, kept for the history page.
class HistoryEntry {
  HistoryEntry({
    required this.time,
    required this.projectPath,
    required this.projectName,
    required this.version,
    required this.mode,
    required this.targets,
    required this.prep,
    required this.success,
    required this.cancelled,
    required this.duration,
    required this.failedSteps,
    required this.artifacts,
    this.exported = const [],
    this.options,
  });

  final DateTime time;
  final String projectPath;
  final String projectName;
  final String version;
  final String mode;
  final List<String> targets;
  final List<String> prep;
  final bool success;
  final bool cancelled;
  final Duration duration;
  final List<String> failedSteps;
  final List<String> artifacts;

  /// Copies made in the output folder.
  final List<String> exported;

  /// Every build option of the run; null in entries older than 2.2.
  final BuildOptions? options;

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    time: DateTime.tryParse(read(j, 'time', '')) ?? DateTime(2000),
    projectPath: read(j, 'projectPath', ''),
    projectName: read(j, 'projectName', ''),
    version: read(j, 'version', ''),
    mode: read(j, 'mode', 'release'),
    targets: readStrings(j['targets']),
    prep: readStrings(j['prep']),
    success: read(j, 'success', false),
    cancelled: read(j, 'cancelled', false),
    duration: Duration(milliseconds: read(j, 'durationMs', 0)),
    failedSteps: readStrings(j['failedSteps']),
    artifacts: readStrings(j['artifacts']),
    exported: readStrings(j['exported']),
    options: j['options'] is Map ? BuildOptions.fromJson(readMap(j['options'])) : null,
  );

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'projectPath': projectPath,
    'projectName': projectName,
    'version': version,
    'mode': mode,
    'targets': targets,
    'prep': prep,
    'success': success,
    'cancelled': cancelled,
    'durationMs': duration.inMilliseconds,
    'failedSteps': failedSteps,
    'artifacts': artifacts,
    'exported': exported,
    if (options != null) 'options': options!.toJson(),
  };
}

/// Accent colours offered in the settings page.
const accentColors = <int>[
  0xFF0B74DE, // Flutter blue
  0xFF00897B,
  0xFF6750A4,
  0xFFE65100,
  0xFFC2185B,
  0xFF2E7D32,
];

class AppSettings {
  AppSettings({
    this.flutterPath = '',
    this.language = 'system',
    this.themeMode = ThemeMode.system,
    this.accent = 0xFF0B74DE,
    this.stopOnError = true,
    this.soundOnFinish = true,
    this.compactConsole = false,
    this.simpleView = true,
    this.notifyOnFinish = false,
    this.checkUpdates = true,
    this.cpuLimit = 100,
    List<ProjectProfile>? projects,
    this.selectedPath,
    List<HistoryEntry>? history,
  }) : projects = projects ?? [],
       history = history ?? [];

  static const maxHistory = 200;

  /// Below this a build hardly moves.
  static const minCpuLimit = 10;

  String flutterPath;

  /// 'system', 'el' or 'en'.
  String language;
  ThemeMode themeMode;
  int accent;
  bool stopOnError;
  bool soundOnFinish;
  bool compactConsole;

  /// Show only the profiles, the version and the Build button.
  bool simpleView;

  /// Desktop notification when a run ends.
  bool notifyOnFinish;

  /// Look for a newer Flutter when the app starts.
  bool checkUpdates;

  /// Most CPU the build processes may use, as a percentage of the computer.
  int cpuLimit;
  List<ProjectProfile> projects;
  String? selectedPath;
  List<HistoryEntry> history;

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    flutterPath: read(j, 'flutterPath', ''),
    language: read(j, 'language', 'system'),
    themeMode: ThemeMode.values.firstWhere((m) => m.name == j['themeMode'], orElse: () => ThemeMode.system),
    accent: read(j, 'accent', 0xFF0B74DE),
    stopOnError: read(j, 'stopOnError', true),
    soundOnFinish: read(j, 'soundOnFinish', true),
    compactConsole: read(j, 'compactConsole', false),
    simpleView: read(j, 'simpleView', true),
    notifyOnFinish: read(j, 'notifyOnFinish', false),
    checkUpdates: read(j, 'checkUpdates', true),
    cpuLimit: read(j, 'cpuLimit', 100).clamp(minCpuLimit, 100),
    projects: readObjects(j['projects'], ProjectProfile.fromJson).where((p) => p.path.isNotEmpty).toList(),
    selectedPath: read<String?>(j, 'selectedPath', null),
    history: readObjects(j['history'], HistoryEntry.fromJson),
  );

  Map<String, dynamic> toJson() => {
    'version': 1,
    'flutterPath': flutterPath,
    'language': language,
    'themeMode': themeMode.name,
    'accent': accent,
    'stopOnError': stopOnError,
    'soundOnFinish': soundOnFinish,
    'compactConsole': compactConsole,
    'simpleView': simpleView,
    'notifyOnFinish': notifyOnFinish,
    'checkUpdates': checkUpdates,
    'cpuLimit': cpuLimit,
    'projects': [for (final p in projects) p.toJson()],
    'selectedPath': selectedPath,
    'history': [for (final h in history) h.toJson()],
  };

  ProjectProfile? get selected {
    for (final p in projects) {
      if (p.path == selectedPath) return p;
    }
    return projects.isEmpty ? null : projects.first;
  }

  void addHistory(HistoryEntry e) {
    history.insert(0, e);
    if (history.length > maxHistory) history.removeRange(maxHistory, history.length);
  }
}
