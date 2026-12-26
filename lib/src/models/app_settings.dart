import 'package:material_ui/material_ui.dart' show ThemeMode;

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

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime(2000),
    projectPath: j['projectPath'] as String? ?? '',
    projectName: j['projectName'] as String? ?? '',
    version: j['version'] as String? ?? '',
    mode: j['mode'] as String? ?? 'release',
    targets: _strings(j['targets']),
    prep: _strings(j['prep']),
    success: j['success'] as bool? ?? false,
    cancelled: j['cancelled'] as bool? ?? false,
    duration: Duration(milliseconds: j['durationMs'] as int? ?? 0),
    failedSteps: _strings(j['failedSteps']),
    artifacts: _strings(j['artifacts']),
    exported: _strings(j['exported']),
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
  };
}

List<String> _strings(Object? v) => [for (final x in (v as List? ?? const [])) x.toString()];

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
    List<ProjectProfile>? projects,
    this.selectedPath,
    List<HistoryEntry>? history,
  }) : projects = projects ?? [],
       history = history ?? [];

  static const maxHistory = 200;

  String flutterPath;

  /// 'system', 'el' or 'en'.
  String language;
  ThemeMode themeMode;
  int accent;
  bool stopOnError;
  bool soundOnFinish;
  bool compactConsole;
  List<ProjectProfile> projects;
  String? selectedPath;
  List<HistoryEntry> history;

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    flutterPath: j['flutterPath'] as String? ?? '',
    language: j['language'] as String? ?? 'system',
    themeMode: ThemeMode.values.firstWhere((m) => m.name == j['themeMode'], orElse: () => ThemeMode.system),
    accent: j['accent'] as int? ?? 0xFF0B74DE,
    stopOnError: j['stopOnError'] as bool? ?? true,
    soundOnFinish: j['soundOnFinish'] as bool? ?? true,
    compactConsole: j['compactConsole'] as bool? ?? false,
    projects: [
      for (final p in (j['projects'] as List? ?? const []))
        ProjectProfile.fromJson((p as Map).cast<String, dynamic>()),
    ],
    selectedPath: j['selectedPath'] as String?,
    history: [
      for (final h in (j['history'] as List? ?? const []))
        HistoryEntry.fromJson((h as Map).cast<String, dynamic>()),
    ],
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
