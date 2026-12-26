import 'dart:async';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show SystemSound, SystemSoundType;
import 'package:path/path.dart' as p;

import '../../l10n/app_localizations.dart';
import '../logic/artifacts.dart';
import '../logic/command_builder.dart';
import '../logic/doctor_parser.dart';
import '../logic/log_classifier.dart';
import '../logic/project_info.dart';
import '../logic/validator.dart';
import '../models/app_settings.dart';
import '../models/build_target.dart';
import '../models/project_profile.dart';
import '../services/exporter.dart';
import '../services/flutter_sdk.dart';
import '../services/process_runner.dart';
import '../services/settings_store.dart';
import 'log_store.dart';

enum StepKind { prep, build, tool }

enum StepStatus { pending, running, success, failed, skipped, cancelled }

class PipelineStep {
  PipelineStep(this.title, this.args, this.kind, {this.targetId});
  final String title;
  final List<String> args;
  final StepKind kind;
  final String? targetId;
  StepStatus status = StepStatus.pending;
  DateTime? started;
  Duration? duration;
  int? exitCode;
}

enum RunState { idle, running, succeeded, failed, cancelled }

const _platformFolders = ['android', 'ios', 'web', 'windows', 'linux', 'macos'];

class AppController extends ChangeNotifier {
  AppController({SettingsStore? store}) : store = store ?? SettingsStore();

  final SettingsStore store;
  final ProcessRunner _runner = ProcessRunner();
  final LogStore log = LogStore();
  final HostOs host = currentHost;

  AppSettings settings = AppSettings();
  DateTime? lastSaved;
  Timer? _saveTimer;

  // SDK
  SdkInfo? sdk;
  bool sdkProbing = false;

  // Project
  ProjectInfo? project;
  List<Issue> issues = const [];

  // Run
  final List<PipelineStep> steps = [];
  RunState runState = RunState.idle;
  String runTitle = '';
  DateTime? runStarted;
  Duration? runDuration;
  BuildMode runMode = BuildMode.release;
  List<Artifact> artifacts = [];
  List<ExportedItem> exported = [];

  /// Folder the last export went to.
  String? exportDest;
  String? exportMessage;
  bool exporting = false;
  bool _cancelRequested = false;

  // Doctor
  DoctorReport? doctor;
  String doctorRaw = '';
  bool doctorRunning = false;
  DateTime? doctorTime;

  /// Navigation index of the shell; the controller can switch pages.
  final ValueNotifier<int> page = ValueNotifier(0);

  bool get isRunning => runState == RunState.running;
  bool get isBusy => isRunning || doctorRunning || sdkProbing;
  ProjectProfile? get profile => settings.selected;

  /// The UI language: the saved choice, or the system's (Greek if the
  /// system is Greek, English otherwise).
  Locale get locale {
    final code = settings.language == 'system'
        ? PlatformDispatcher.instance.locale.languageCode
        : settings.language;
    return Locale(code == 'el' ? 'el' : 'en');
  }

  AppLocalizations get l => lookupAppLocalizations(locale);

  int get currentStep => steps.indexWhere((s) => s.status == StepStatus.running);
  double get progress {
    if (steps.isEmpty) return 0;
    final done = steps.where((s) => s.status != StepStatus.pending && s.status != StepStatus.running).length;
    return done / steps.length;
  }

  // ---------------------------------------------------------------- setup

  /// False until the settings have been loaded.
  bool ready = false;

  Future<void> init() async {
    settings = await store.load();
    ready = true;
    notifyListeners();
    await refreshProject();
    await refreshSdk(detect: settings.flutterPath.isEmpty);
  }

  void _changed({bool save = true}) {
    _revalidate();
    notifyListeners();
    if (!save) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), saveNow);
  }

  Future<void> saveNow() async {
    _saveTimer?.cancel();
    try {
      await store.save(settings);
      lastSaved = DateTime.now();
      notifyListeners();
    } catch (e) {
      log.add(l.logSaveFailed('$e'), level: LogLevel.error);
    }
  }

  void updateSettings(void Function(AppSettings s) fn) {
    fn(settings);
    _changed();
  }

  void updateProfile(void Function(ProjectProfile p) fn) {
    final p = profile;
    if (p == null) return;
    fn(p);
    _changed();
  }

  // ------------------------------------------------------------------ SDK

  Future<void> refreshSdk({bool detect = false}) async {
    sdkProbing = true;
    notifyListeners();
    var exe = settings.flutterPath;
    if (detect || exe.isEmpty) {
      exe = await detectFlutter() ?? exe;
    }
    sdk = await probeSdk(exe);
    if (sdk!.ok && settings.flutterPath != exe) settings.flutterPath = exe;
    sdkProbing = false;
    _changed();
  }

  Future<void> setFlutterPath(String path) async {
    settings.flutterPath = path;
    await refreshSdk();
  }

  String get flutterExe => sdk?.executable ?? settings.flutterPath;

  // -------------------------------------------------------------- Projects

  Future<String?> addProject(String path) async {
    final normalized = p.normalize(path);
    if (!await File(p.join(normalized, 'pubspec.yaml')).exists()) {
      return l.errAddProject(normalized);
    }
    final existing = settings.projects.where((x) => x.path == normalized);
    if (existing.isEmpty) {
      final profile = ProjectProfile(path: normalized);
      // Sensible default: the targets this computer can build and the
      // project has folders for.
      final info = await _readProject(normalized);
      profile.targets = {
        for (final t in BuildTarget.all)
          if (t.canBuildOn(host) &&
              info.platformDirs.contains(t.platformDir) &&
              t.id != 'appbundle' &&
              t.id != 'ipa')
            t.id,
      };
      settings.projects.add(profile);
    }
    await selectProject(normalized);
    return null;
  }

  Future<void> selectProject(String path) async {
    settings.selectedPath = path;
    profile?.lastUsed = DateTime.now();
    await refreshProject();
  }

  Future<void> removeProject(String path) async {
    settings.projects.removeWhere((x) => x.path == path);
    if (settings.selectedPath == path) {
      settings.selectedPath = settings.projects.isEmpty ? null : settings.projects.first.path;
    }
    await refreshProject();
  }

  Future<ProjectInfo> _readProject(String path) async {
    final dirs = <String>{
      for (final d in _platformFolders)
        if (await Directory(p.join(path, d)).exists()) d,
    };
    final pubspec = File(p.join(path, 'pubspec.yaml'));
    if (!await pubspec.exists()) {
      return ProjectInfo(path: path, hasPubspec: false, platformDirs: dirs);
    }
    return parsePubspec(path, await pubspec.readAsString(), dirs);
  }

  Future<void> refreshProject() async {
    final prof = profile;
    project = prof == null ? null : await _readProject(prof.path);
    _changed();
  }

  void _revalidate() {
    final prof = profile;
    if (prof == null) {
      issues = validate(
        l: l,
        project: null,
        profile: ProjectProfile(path: ''),
        host: host,
        sdkFound: sdk?.ok ?? false,
        fileExists: (_) => false,
      );
      return;
    }
    issues = validate(
      l: l,
      project: project,
      profile: prof,
      host: host,
      sdkFound: sdk?.ok ?? false,
      fileExists: (rel) => File(p.join(prof.path, rel)).existsSync(),
    );
  }

  /// Duration of the last successful run with the same targets, if any.
  Duration? get estimate {
    final prof = profile;
    if (prof == null) return null;
    final key = (prof.targets.toList()..sort()).join(',');
    for (final h in settings.history) {
      if (h.projectPath == prof.path && h.success && (List.of(h.targets)..sort()).join(',') == key) {
        return h.duration;
      }
    }
    return null;
  }

  // ------------------------------------------------------------------ Run

  /// Builds the step list. [skipTargets] are left out (e.g. unsupported).
  List<PipelineStep> planSteps(ProjectProfile prof, {Set<String> skipTargets = const {}}) => [
    for (final s in PrepStep.values)
      if (prof.prep.contains(s)) PipelineStep(s.label, prepArgs(s), StepKind.prep),
    for (final t in BuildTarget.all)
      if (prof.targets.contains(t.id) && !skipTargets.contains(t.id))
        PipelineStep('Build ${t.label}', buildArgs(t, prof.options), StepKind.build, targetId: t.id),
  ];

  Future<void> startBuild({Set<String> skipTargets = const {}}) async {
    final prof = profile;
    if (prof == null || isBusy) return;
    await _runPipeline(
      planSteps(prof, skipTargets: skipTargets),
      title: project?.displayName ?? p.basename(prof.path),
      recordHistory: true,
    );
  }

  /// Runs a single helper command (e.g. `flutter create --platforms`).
  Future<void> runTool(String title, List<String> args) async {
    if (profile == null || isBusy) return;
    await _runPipeline([PipelineStep(title, args, StepKind.tool)], title: title, recordHistory: false);
    await refreshProject();
  }

  Future<void> _runPipeline(
    List<PipelineStep> plan, {
    required String title,
    required bool recordHistory,
  }) async {
    final prof = profile!;
    final exe = flutterExe;
    steps
      ..clear()
      ..addAll(plan);
    runState = RunState.running;
    runTitle = title;
    runStarted = DateTime.now();
    runDuration = null;
    runMode = prof.options.mode;
    artifacts = [];
    exported = [];
    exportDest = null;
    exportMessage = null;
    _cancelRequested = false;
    log.add('');
    log.add('══ ${_clock(runStarted!)} · $title · ${prof.path}', level: LogLevel.command);
    notifyListeners();

    var failed = false;
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      if (_cancelRequested || (failed && settings.stopOnError)) {
        step.status = StepStatus.skipped;
        continue;
      }
      step
        ..status = StepStatus.running
        ..started = DateTime.now();
      notifyListeners();
      log.add('');
      log.add('▶ ${step.title}', level: LogLevel.command, step: i);
      log.add('  \$ ${displayCommand(exe, step.args)}', level: LogLevel.dim, step: i);
      final code = await _runner.run(
        exe,
        step.args,
        cwd: prof.path,
        startError: l.errCannotStart,
        onLine: (line, isErr) => log.add(
          line,
          level: isErr && classifyLine(line) == LogLevel.normal ? LogLevel.warning : null,
          step: i,
        ),
      );
      step
        ..exitCode = code
        ..duration = DateTime.now().difference(step.started!);
      if (_cancelRequested) {
        step.status = StepStatus.cancelled;
        log.add('■ ${l.logStepCancelled(step.title)}', level: LogLevel.warning, step: i);
      } else if (code == 0) {
        step.status = StepStatus.success;
        log.add('✔ ${step.title} (${formatDuration(step.duration!, l)})', level: LogLevel.success, step: i);
      } else {
        step.status = StepStatus.failed;
        failed = true;
        log.add(
          '✖ ${l.logStepFailed(step.title, code, formatDuration(step.duration!, l))}',
          level: LogLevel.error,
          step: i,
        );
      }
      notifyListeners();
    }

    runDuration = DateTime.now().difference(runStarted!);
    runState = _cancelRequested
        ? RunState.cancelled
        : failed
        ? RunState.failed
        : RunState.succeeded;

    // Collect what the successful builds produced.
    final since = runStarted!.subtract(const Duration(seconds: 5));
    for (final s in steps) {
      if (s.kind == StepKind.build && s.status == StepStatus.success) {
        final t = BuildTarget.byId(s.targetId!)!;
        artifacts.addAll(await findArtifacts(prof.path, t, runMode, since: since));
      }
    }
    if (artifacts.isNotEmpty) {
      log.add('');
      for (final a in artifacts) {
        log.add('📦 ${a.path}  (${formatBytes(a.sizeBytes)})', level: LogLevel.success);
      }
    }
    log.add(switch (runState) {
      RunState.succeeded => '✔ ${l.logRunDone(formatDuration(runDuration!, l))}',
      RunState.cancelled => '■ ${l.logRunCancelled(formatDuration(runDuration!, l))}',
      _ => '✖ ${l.logRunFailed(formatDuration(runDuration!, l))}',
    }, level: runState == RunState.succeeded ? LogLevel.success : LogLevel.error);

    if (recordHistory && prof.autoExport && artifacts.isNotEmpty) {
      await exportNow(updateHistory: false);
    }
    if (recordHistory) {
      await refreshProject();
      final info = project;
      settings.addHistory(
        HistoryEntry(
          time: runStarted!,
          projectPath: prof.path,
          projectName: info?.displayName ?? p.basename(prof.path),
          version: prof.options.buildName.isNotEmpty ? prof.options.buildName : info?.buildName ?? '',
          mode: runMode.name,
          targets: [
            for (final s in steps)
              if (s.targetId != null) s.targetId!,
          ],
          prep: [
            for (final s in steps)
              if (s.kind == StepKind.prep) s.title,
          ],
          success: runState == RunState.succeeded,
          cancelled: runState == RunState.cancelled,
          duration: runDuration!,
          failedSteps: [
            for (final s in steps)
              if (s.status == StepStatus.failed) s.title,
          ],
          artifacts: [for (final a in artifacts) a.path],
          exported: [for (final e in exported) e.path],
        ),
      );
    }
    _changed();
    if (settings.soundOnFinish) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
  }

  Future<void> cancel() async {
    if (!isBusy) return;
    _cancelRequested = true;
    log.add(l.logStopping, level: LogLevel.warning);
    notifyListeners();
    await _runner.kill();
  }

  String exportDirFor(ProjectProfile prof) =>
      prof.exportDir.trim().isEmpty ? p.join(prof.path, 'dist') : prof.exportDir.trim();

  String _appName(ProjectProfile prof) =>
      project?.name.isNotEmpty == true ? project!.name : p.basename(prof.path);

  String _version(ProjectProfile prof) =>
      prof.options.buildName.trim().isNotEmpty ? prof.options.buildName.trim() : project?.buildName ?? '';

  /// Where the next export of [prof] will go.
  String exportDestFor(ProjectProfile prof) => exportFolder(
    base: exportDirFor(prof),
    app: _appName(prof),
    version: _version(prof),
    versionFolder: prof.versionFolder,
  );

  /// An example of an exported file name, for the settings preview.
  String exportExample(ProjectProfile prof) {
    final id = BuildTarget.all.map((t) => t.id).firstWhere(prof.targets.contains, orElse: () => 'windows');
    final file = producesFile(id);
    final ext = switch (id) {
      'apk' => '.apk',
      'appbundle' => '.aab',
      'ipa' => '.ipa',
      _ => '',
    };
    final mode = prof.options.mode.name;
    return exportName(
      app: _appName(prof),
      version: _version(prof),
      targetId: id,
      mode: mode,
      zip: prof.zipExport,
      artifact: Artifact(
        targetId: id,
        path: file ? 'app-$mode$ext' : (id == 'macos' ? 'App.app' : 'bundle'),
        isDirectory: !file,
        sizeBytes: 0,
        modified: DateTime(2000),
      ),
    );
  }

  /// Copies (and zips) this run's artifacts to the output folder.
  Future<void> exportNow({bool updateHistory = true}) async {
    final prof = profile;
    if (prof == null || artifacts.isEmpty || exporting) return;
    exporting = true;
    notifyListeners();
    final dest = exportDestFor(prof);
    try {
      exported = await exportArtifacts(
        artifacts: artifacts,
        destDir: dest,
        app: _appName(prof),
        version: _version(prof),
        mode: runMode.name,
        zip: prof.zipExport,
        onProgress: (name) {
          exportMessage = l.exportProgress(name);
          notifyListeners();
        },
      );
      exportDest = dest;
      exportMessage = l.exportDone(exported.length, dest);
      log.add('📁 $exportMessage', level: LogLevel.success);
      for (final e in exported) {
        log.add('   → ${e.path}', level: LogLevel.success);
      }
      // A manual export after the run: note it in the run's history entry.
      if (updateHistory && settings.history.isNotEmpty && settings.history.first.time == runStarted) {
        final json = settings.history.first.toJson()..['exported'] = [for (final e in exported) e.path];
        settings.history[0] = HistoryEntry.fromJson(json);
        _changed();
      }
    } catch (e) {
      exportMessage = l.exportFailed('$e');
      log.add(exportMessage!, level: LogLevel.error);
    }
    exporting = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------- Doctor

  Future<void> runDoctor() async {
    if (isBusy) return;
    doctorRunning = true;
    doctorRaw = '';
    notifyListeners();
    final buf = StringBuffer();
    final code = await _runner.run(
      flutterExe,
      prepArgs(PrepStep.doctor),
      cwd: profile?.path ?? Directory.current.path,
      startError: l.errCannotStart,
      onLine: (line, _) {
        buf.writeln(line);
        doctorRaw = buf.toString();
      },
    );
    doctorRaw = buf.toString();
    doctor = parseDoctor(doctorRaw);
    doctorTime = DateTime.now();
    doctorRunning = false;
    if (code != 0 && doctor!.sections.isEmpty) {
      doctorRaw = '${l.doctorExitCode(code)}\n$doctorRaw';
    }
    notifyListeners();
  }

  // --------------------------------------------------------------- History

  /// Puts a past run's targets and mode back into its project.
  Future<void> restoreFromHistory(HistoryEntry h) async {
    if (!settings.projects.any((x) => x.path == h.projectPath)) {
      final err = await addProject(h.projectPath);
      if (err != null) return;
    }
    await selectProject(h.projectPath);
    updateProfile((prof) {
      prof.targets = {...h.targets};
      prof.options.mode = BuildMode.parse(h.mode);
    });
  }

  void clearHistory() => updateSettings((s) => s.history.clear());

  // ---------------------------------------------------------------- Fixes

  Future<void> applyFix(
    Fix fix,
    Future<String?> Function() pickProject,
    Future<String?> Function() pickSdk,
  ) async {
    switch (fix.kind) {
      case FixKind.deselectTarget:
        updateProfile((prof) => prof.targets.remove(fix.value));
      case FixKind.addPlatform:
        await runTool(l.toolAddPlatform(fix.value!), addPlatformArgs([fix.value!]));
      case FixKind.pickProject:
        final dir = await pickProject();
        if (dir != null) await addProject(dir);
      case FixKind.pickSdk:
        final exe = await pickSdk();
        if (exe != null) await setFlutterPath(exe);
    }
  }

  static String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _saveTimer?.cancel();
    log.dispose();
    page.dispose();
    super.dispose();
  }
}
