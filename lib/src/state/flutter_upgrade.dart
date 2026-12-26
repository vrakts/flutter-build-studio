import 'dart:io';

import 'package:material_ui/material_ui.dart' show ChangeNotifier;

import '../logic/upgrade_error.dart';
import '../services/sdk_repo.dart';

enum UpgradeStage { intro, running, done, failed, review }

/// Runs flutter with these arguments and returns the exit code.
typedef RunFlutter = Future<int> Function(List<String> args, void Function(String line) onLine);

/// The Flutter upgrade, step by step: try the normal way; when it fails say
/// why, show what changed in the SDK, repair what can be repaired, and offer
/// `--force` only where it helps.
class FlutterUpgrade extends ChangeNotifier {
  FlutterUpgrade({
    required this.repo,
    required this.run,
    required this.version,
    required this.backupFolder,
    this.extraArgs = const [],
  }) : from = version() {
    to = from;
  }

  final SdkRepo repo;
  final RunFlutter run;

  /// The version that is installed now.
  final String Function() version;
  final Future<String> Function() backupFolder;
  final List<String> extraArgs;

  final String from;
  late String to;
  UpgradeStage stage = UpgradeStage.intro;
  UpgradeProblem? problem;

  /// Why a repair or the backup did not work.
  String? note;
  final List<String> lines = [];
  RepoState? state;
  bool checking = false;
  bool keepBackup = true;
  bool forced = false;
  String? backupFile;
  bool _stopped = false;
  bool _disposed = false;

  /// The window may be closed while git still works.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// The new version is in place, but its tools were not all downloaded. A
  /// plain "flutter upgrade" would now say "already up to date" and stop.
  bool _halfDone = false;

  /// The command that runs, as shown to the user.
  String get command => 'flutter upgrade${forced ? ' --force' : ''}';

  Future<void> start({bool force = false}) async {
    if (stage == UpgradeStage.running) return;
    stage = UpgradeStage.running;
    forced = force;
    problem = null;
    note = null;
    _stopped = false;
    lines.clear();
    notifyListeners();
    if (force && keepBackup) {
      try {
        // Read again: something may have changed since it was shown.
        final now = await repo.state();
        if (now.error != null) throw now.error!;
        backupFile = await repo.backup(await backupFolder(), now, DateTime.now());
      } catch (e) {
        // Without the backup that was asked for, nothing is thrown away.
        note = '$e';
        stage = UpgradeStage.review;
        notifyListeners();
        return;
      }
    }
    final code = await _run(
      _halfDone
          ? ['upgrade', '--continue', '--no-version-check']
          : ['upgrade', if (force) '--force', ...extraArgs],
    );
    to = version();
    if (code == 0) {
      _halfDone = false;
      stage = UpgradeStage.done;
    } else {
      if (lines.any((l) => l.contains('Upgrading engine...'))) _halfDone = true;
      problem = _stopped ? UpgradeProblem.stopped : findUpgradeProblem(lines);
      stage = UpgradeStage.failed;
    }
    notifyListeners();
  }

  Future<int> _run(List<String> args) => run(args, (line) {
    lines.add(line);
    notifyListeners();
  });

  void stopping() => _stopped = true;

  /// Runs git status and shows the result.
  Future<void> review() async {
    stage = UpgradeStage.review;
    note = null;
    checking = true;
    notifyListeners();
    state = await repo.state();
    checking = false;
    notifyListeners();
  }

  void back() {
    stage = UpgradeStage.failed;
    note = null;
    notifyListeners();
  }

  void setKeepBackup(bool on) {
    keepBackup = on;
    notifyListeners();
  }

  /// Repairs the problem and tries again; [note] says why it could not.
  Future<void> repair({required String gitIsRunning}) async {
    final fix = problem?.fix;
    if (fix == null) return;
    note = null;
    try {
      switch (fix) {
        case UpgradeFix.removeLock:
          if (!await repo.removeLock()) throw gitIsRunning;
        case UpgradeFix.allowLongPaths:
          await repo.allowLongPaths();
        case UpgradeFix.trustFolder:
          await repo.trustFolder();
        case UpgradeFix.stableChannel:
          stage = UpgradeStage.running;
          lines.clear();
          notifyListeners();
          final code = await _run(['channel', 'stable']);
          stage = UpgradeStage.failed;
          if (code != 0) {
            throw lines.where((l) => l.trim().isNotEmpty).lastOrNull ?? 'exit code $code';
          }
      }
    } catch (e) {
      note = e is ProcessException ? e.message : '$e';
      notifyListeners();
      return;
    }
    await start();
  }
}
