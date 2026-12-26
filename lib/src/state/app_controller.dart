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
import '../logic/error_summary.dart';
import '../logic/presets.dart';
import '../logic/project_info.dart';
import '../logic/signing.dart';
import '../logic/validator.dart';
import '../logic/version_bump.dart';
import '../models/app_settings.dart';
import '../models/build_target.dart';
import '../models/project_profile.dart';
import '../services/exporter.dart';
import '../services/flutter_releases.dart';
import '../services/flutter_sdk.dart';
import '../services/notifier.dart';
import '../services/process_runner.dart';
import '../services/sdk_repo.dart';
import '../services/shell_path.dart';
import '../services/settings_store.dart';
import '../services/toolchain.dart';
import 'cpu_monitor.dart';
import 'flutter_upgrade.dart';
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

/// What a run was started with. Edits to the project or its options while
/// it runs, or another project being selected later, must not change where
/// its files go and what they are called.
class RunInfo {
  RunInfo({
    required this.projectPath,
    required this.title,
    required this.app,
    required this.version,
    required this.options,
    required this.zip,
    required this.dest,
  });
  final String projectPath;
  final String title;
  final String app;
  final String version;
  final BuildOptions options;
  final bool zip;
  final String dest;
}

enum RunState { idle, running, succeeded, failed, cancelled }

const _platformFolders = ['android', 'ios', 'web', 'windows', 'linux', 'macos'];

class AppController extends ChangeNotifier {
  AppController({SettingsStore? store, HostOs? host})
    : store = store ?? SettingsStore(),
      host = host ?? currentHost;

  final SettingsStore store;
  final ProcessRunner _runner = ProcessRunner();

  late final CpuMonitor cpu = CpuMonitor(_runner);

  /// The latest run; its artifacts are in [artifacts].
  RunInfo? run;
  bool _active = false;
  final LogStore log = LogStore();
  final HostOs host;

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

  /// Who signed each .apk/.aab of the run, by artifact path.
  Map<String, SigningKey> signing = {};

  /// Why the run failed, and in which step (index).
  BuildError? error;
  int errorStep = -1;

  /// Folder the last export went to.
  String? exportDest;
  String? exportMessage;
  bool exporting = false;
  bool _cancelRequested = false;

  // Updates and tools
  String? newFlutter;
  bool checkingUpdate = false;

  /// Result of the last update check, for the diagnostics page.
  String? updateMessage;
  ToolReport? tools;
  bool toolsRunning = false;

  // Doctor
  DoctorReport? doctor;
  String doctorRaw = '';
  bool doctorRunning = false;

  /// flutter upgrade is running.
  bool upgrading = false;
  DateTime? doctorTime;

  /// Navigation index of the shell; the controller can switch pages.
  final ValueNotifier<int> page = ValueNotifier(0);

  bool get isRunning => runState == RunState.running;

  /// Work that must not be disturbed: no other project, no new run.
  bool get isLocked => _active || exporting || doctorRunning || upgrading;
  bool get isBusy => isLocked || sdkProbing;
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
    cpu.setLimit(settings.cpuLimit);
    cpu.start();
    if (store.damagedCopy != null) {
      log.add(l.logSettingsDamaged(store.damagedCopy!), level: LogLevel.warning);
      if (store.fromBackup) log.add(l.logSettingsFromBackup, level: LogLevel.warning);
    }
    notifyListeners();
    await refreshProject();
    await ShellPath.load();
    final saved = settings.flutterPath;
    await refreshSdk(detect: saved.isEmpty || !await File(saved).exists());
    unawaited(refreshTools());
    if (settings.checkUpdates) unawaited(checkFlutterUpdate(quiet: true));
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

  /// Takes effect at once, also on processes that are running.
  void setCpuLimit(int percent) {
    if (percent == settings.cpuLimit) return;
    cpu.setLimit(percent);
    updateSettings((s) => s.cpuLimit = percent);
  }

  /// Applies everything in [s] (import, reset).
  Future<void> replaceSettings(AppSettings s) async {
    settings = s;
    cpu.setLimit(s.cpuLimit);
    await refreshSdk(detect: s.flutterPath.isEmpty);
    await refreshProject();
  }

  // ------------------------------------------------------- Updates, tools

  /// Looks for a newer Flutter. When [quiet], being offline is no news.
  Future<void> checkFlutterUpdate({bool quiet = false}) async {
    final current = sdk;
    if (current == null || !current.ok || checkingUpdate) return;
    checkingUpdate = true;
    notifyListeners();
    try {
      if (!const {'stable', 'beta'}.contains(current.channel)) {
        newFlutter = null;
        updateMessage = quiet ? null : l.flutterCheckChannel(current.channel);
      } else {
        newFlutter = newerRelease(await fetchReleases(host), current.channel, current.version);
        updateMessage = newFlutter == null
            ? l.flutterUpToDate(current.channel)
            : l.flutterUpdateSub(current.version, newFlutter!);
      }
    } catch (e) {
      if (!quiet) updateMessage = l.flutterCheckFailed('$e');
    }
    checkingUpdate = false;
    notifyListeners();
  }

  /// The step-by-step upgrade of the installed Flutter.
  FlutterUpgrade flutterUpgrade() {
    // Kept from the start: a half-done upgrade may not answer --version.
    final exe = flutterExe;
    final root = sdk?.root.isNotEmpty == true ? sdk!.root : p.dirname(p.dirname(exe));
    return FlutterUpgrade(
      repo: SdkRepo(p.normalize(root)),
      version: () => sdk?.version ?? '',
      backupFolder: () async => p.join(p.dirname(await store.path), 'flutter-backups'),
      run: (args, onLine) async {
        if (isBusy) return -1;
        upgrading = true;
        notifyListeners();
        log.beginRun();
        log.add('▶ flutter ${args.join(' ')}', level: LogLevel.command);
        final code = await _runner.run(
          exe,
          [...globalFlags, ...args],
          // Not in the project: flutter also upgrades the packages of the
          // project it is started in.
          cwd: Directory.systemTemp.path,
          root: root,
          environment: const {'LC_ALL': 'C'},
          startError: l.errCannotStart,
          onLine: (line, isError) {
            log.add(line, level: isError ? LogLevel.warning : LogLevel.normal);
            onLine(line);
          },
        );
        await refreshSdk();
        upgrading = false;
        notifyListeners();
        if (code == 0) unawaited(checkFlutterUpdate(quiet: true));
        return code;
      },
    );
  }

  Future<void> refreshTools() async {
    if (toolsRunning) return;
    toolsRunning = true;
    notifyListeners();
    while (true) {
      final path = profile?.path;
      final report = await detectTools(host, path, project?.platformDirs ?? const {});
      if (path != profile?.path) continue; // another project was selected
      tools = report;
      break;
    }
    toolsRunning = false;
    notifyListeners();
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
    if (isLocked) return l.busyAlready;
    var normalized = p.normalize(path);
    // A dropped pubspec.yaml means its folder.
    if (p.basename(normalized) == 'pubspec.yaml') normalized = p.dirname(normalized);
    if (!await File(p.join(normalized, 'pubspec.yaml')).exists()) {
      return l.errAddProject(normalized);
    }
    // p.equals: on Windows C:\\App and c:\\app are the same folder.
    final existing = settings.projects.where((x) => p.equals(x.path, normalized));
    if (existing.isNotEmpty) {
      normalized = existing.first.path;
    } else {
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
    if (isLocked) return;
    settings.selectedPath = path;
    profile?.lastUsed = DateTime.now();
    await refreshProject();
    unawaited(refreshTools());
  }

  Future<void> removeProject(String path) async {
    if (isLocked) return;
    settings.projects.removeWhere((x) => x.path == path);
    if (settings.selectedPath == path) {
      settings.selectedPath = settings.projects.isEmpty ? null : settings.projects.first.path;
    }
    await refreshProject();
    unawaited(refreshTools());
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
    try {
      var debugKey = false;
      for (final name in ['build.gradle.kts', 'build.gradle']) {
        final gradle = File(p.join(path, 'android', 'app', name));
        if (await gradle.exists()) debugKey |= releaseUsesDebugKey(await gradle.readAsString());
      }
      return parsePubspec(path, await pubspec.readAsString(), dirs, releaseDebugKey: debugKey);
    } on FileSystemException catch (e) {
      // Locked by another program, or not UTF-8.
      return ProjectInfo(path: path, hasPubspec: true, platformDirs: dirs, pubspecError: e.message);
    }
  }

  /// Reads the project from disk again. pubspec.yaml is usually edited in
  /// another program, so this also runs before each build and whenever the
  /// window gets the focus.
  Future<void> refreshProject({bool save = true}) async {
    final prof = profile;
    final info = prof == null ? null : await _readProject(prof.path);
    if (prof != profile) return; // another project was selected meanwhile
    project = info;
    _changed(save: save);
  }

  void applyPreset(Preset preset) => updateProfile((prof) {
    preset.apply(prof, host, project?.platformDirs ?? const {});
  });

  /// Writes the next version to pubspec.yaml. Returns the error, if any.
  Future<String?> bump(Bump kind) async {
    final prof = profile;
    if (prof == null || isLocked) return l.busyAlready;
    try {
      final file = File(p.join(prof.path, 'pubspec.yaml'));
      final text = await file.readAsString();
      final next = bumpVersion(parsePubspec(prof.path, text, const {}).version, kind);
      final changed = next == null ? null : setPubspecVersion(text, next);
      if (changed == null) return l.versionNone;
      await file.writeAsString(changed, flush: true);
    } catch (e) {
      return l.versionFailed('$e');
    }
    // A fixed version would hide the new one.
    prof.options
      ..buildName = ''
      ..buildNumber = '';
    await refreshProject();
    return null;
  }

  void _revalidate() {
    final prof = profile;
    if (prof == null) {
      issues = validate(
        l: l,
        project: null,
        profile: ProjectProfile(path: ''),
        host: host,
        sdkFound: sdkProbing || (sdk?.ok ?? false),
        fileExists: (_) => false,
      );
      return;
    }
    issues = validate(
      l: l,
      project: project,
      profile: prof,
      host: host,
      // While still looking for the SDK there is nothing to complain about.
      sdkFound: sdkProbing || (sdk?.ok ?? false),
      fileExists: (rel) => File(p.join(prof.path, rel)).existsSync(),
    );
  }

  /// Duration of the last successful run with the same targets and mode.
  Duration? get estimate {
    final prof = profile;
    if (prof == null) return null;
    final key = (prof.targets.toList()..sort()).join(',');
    for (final h in settings.history) {
      if (h.projectPath == prof.path &&
          h.success &&
          h.mode == prof.options.mode.name &&
          (List.of(h.targets)..sort()).join(',') == key) {
        return h.duration;
      }
    }
    return null;
  }

  // ------------------------------------------------------------------ Run

  /// Builds the step list. [skipTargets] are left out (e.g. unsupported).
  List<PipelineStep> planSteps(
    ProjectProfile prof, {
    Set<String> skipTargets = const {},
    bool cleanFirst = false,
  }) => [
    for (final s in PrepStep.values)
      if (prof.prep.contains(s) || (cleanFirst && s == PrepStep.clean))
        PipelineStep(s.label, prepArgs(s), StepKind.prep),
    for (final t in BuildTarget.all)
      if (prof.targets.contains(t.id) && !skipTargets.contains(t.id))
        PipelineStep('Build ${t.label}', buildArgs(t, prof.options), StepKind.build, targetId: t.id),
  ];

  Future<void> startBuild({Set<String> skipTargets = const {}, bool cleanFirst = false}) async {
    final prof = profile;
    if (prof == null || isBusy) return;
    await refreshProject();
    if (prof != profile || isBusy) return;
    await _runPipeline(
      planSteps(prof, skipTargets: skipTargets, cleanFirst: cleanFirst),
      title: project?.displayName ?? p.basename(prof.path),
      recordHistory: true,
    );
  }

  RunInfo _runInfo(ProjectProfile prof, String title) => RunInfo(
    projectPath: prof.path,
    title: title,
    app: _appName(prof),
    version: _version(prof),
    options: prof.options.copy(),
    zip: prof.zipExport,
    dest: exportDestFor(prof),
  );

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
    final info = run = _runInfo(prof, title);
    final secrets = {for (final s in plan) ...defineValues(s.args)};
    _active = true;
    log.beginRun();
    steps
      ..clear()
      ..addAll(plan);
    runState = RunState.running;
    runTitle = title;
    runStarted = DateTime.now();
    runDuration = null;
    runMode = info.options.mode;
    artifacts = [];
    exported = [];
    signing = {};
    error = null;
    errorStep = -1;
    exportDest = null;
    exportMessage = null;
    _cancelRequested = false;
    log.add('');
    log.add('══ ${_clock(runStarted!)} · $title · ${info.projectPath}', level: LogLevel.command);
    notifyListeners();
    try {
      await _runSteps(info, exe, secrets, prof, recordHistory);
    } catch (e) {
      // A disk problem while collecting must not leave the app "busy".
      log.add(l.logUnexpected('$e'), level: LogLevel.error);
      if (isRunning) runState = RunState.failed;
      runDuration ??= DateTime.now().difference(runStarted!);
    } finally {
      _active = false;
    }
    await refreshProject();
    if (settings.notifyOnFinish) {
      final title = switch (runState) {
        RunState.succeeded => l.notifyOk,
        RunState.cancelled => l.notifyCancelled,
        _ => l.notifyFailed,
      };
      unawaited(
        Notifier.show(
          title,
          '${info.app} ${info.version} · ${formatDuration(runDuration ?? Duration.zero, l)}',
        ),
      );
    }
    if (settings.soundOnFinish) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
  }

  Future<void> _runSteps(
    RunInfo info,
    String exe,
    Set<String> secrets,
    ProjectProfile prof,
    bool recordHistory,
  ) async {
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
      log.add('  \$ ${displayCommand(exe, step.args, hideDefines: true)}', level: LogLevel.dim, step: i);
      final code = await _runner.run(
        exe,
        step.args,
        cwd: info.projectPath,
        root: sdk?.root ?? '',
        startError: l.errCannotStart,
        onLine: (line, isErr) => log.add(
          hideValues(line, secrets),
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
        if (error == null) {
          errorStep = i;
          error = summarizeError([
            for (final x in log.lines)
              if (x.run == log.run && x.step == i && x.level != LogLevel.command && x.level != LogLevel.dim)
                x.text,
          ]);
        }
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
        final o = info.options;
        artifacts.addAll(
          await findArtifacts(
            info.projectPath,
            t,
            o.mode,
            since: since,
            flavor: t.supportsFlavor ? o.flavor.trim() : '',
            splitPerAbi: o.splitPerAbi,
          ),
        );
        // `flutter clean` deletes the symbols; keep them with the build.
        if (o.obfuscate && t.supportsObfuscate && o.mode != BuildMode.debug) {
          final symbols = await findSymbols(info.projectPath, t, symbolsDir(o));
          if (symbols != null) artifacts.add(symbols);
        }
      }
    }
    for (final a in artifacts) {
      if (a.symbols || !const {'.apk', '.aab'}.contains(p.extension(a.path))) continue;
      try {
        signing[a.path] = await signingKeyOf(a.path);
      } catch (_) {} // unknown is fine: it is only used for a warning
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
      settings.addHistory(
        HistoryEntry(
          time: runStarted!,
          projectPath: info.projectPath,
          projectName: info.app,
          version: info.version,
          options: info.options,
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
  }

  /// Stops everything and saves, before the app closes.
  Future<void> shutdown() async {
    if (_runner.isRunning) await cancel();
    cpu.release();
    for (var i = 0; i < 50 && isLocked; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await saveNow();
  }

  Future<void> cancel() async {
    if (!isRunning && !doctorRunning && !upgrading) return;
    _cancelRequested = true;
    log.add(l.logStopping, level: LogLevel.warning);
    notifyListeners();
    await _runner.kill();
  }

  String exportDirFor(ProjectProfile prof) =>
      p.normalize(p.join(prof.path, prof.exportDir.trim().isEmpty ? 'dist' : prof.exportDir.trim()));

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
    final info = run;
    if (info == null || artifacts.isEmpty || exporting) return;
    exporting = true;
    notifyListeners();
    // The folder and zip options may have been changed since, on purpose;
    // the name and version stay those of the build.
    final prof = settings.projects.where((x) => x.path == info.projectPath).firstOrNull;
    final dest = prof == null
        ? info.dest
        : exportFolder(
            base: exportDirFor(prof),
            app: info.app,
            version: info.version,
            versionFolder: prof.versionFolder,
          );
    try {
      exported = await exportArtifacts(
        artifacts: artifacts,
        destDir: dest,
        app: info.app,
        version: info.version,
        mode: runMode.name,
        zip: prof?.zipExport ?? info.zip,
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
      cwd: profile != null && Directory(profile!.path).existsSync() ? profile!.path : Directory.current.path,
      root: sdk?.root ?? '',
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

  /// Puts everything a past run was started with back into its project.
  Future<void> restoreFromHistory(HistoryEntry h) async {
    if (!settings.projects.any((x) => x.path == h.projectPath)) {
      final err = await addProject(h.projectPath);
      if (err != null) return;
    }
    await selectProject(h.projectPath);
    updateProfile((prof) {
      prof.targets = {...h.targets};
      prof.prep = {
        for (final s in PrepStep.values)
          if (h.prep.contains(s.label)) s,
      };
      if (h.options != null) {
        prof.options = h.options!.copy();
      } else {
        prof.options.mode = BuildMode.parse(h.mode);
      }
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

  bool _disposed = false;

  /// Background work (updates, tools) may end after the app has closed.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    cpu.dispose();
    log.dispose();
    page.dispose();
    super.dispose();
  }
}
