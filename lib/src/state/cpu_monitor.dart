import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart' show ChangeNotifier;

import '../services/build_servers.dart';
import '../services/process_runner.dart';
import '../services/win_job.dart';

/// Samples the CPU used by this app and by the build processes, as a
/// percentage of the whole computer.
class CpuMonitor extends ChangeNotifier {
  CpuMonitor(this._runner);
  final ProcessRunner _runner;
  late final BuildServers? _servers = switch (_runner.job) {
    final job? => BuildServers(job),
    null => null,
  };
  int _limit = 100;

  double app = 0;
  double builds = 0;
  double get total => app + builds;

  /// Limiting needs a Windows job object.
  bool get canLimit => _runner.job != null;

  /// CPU limit of the builds; takes effect at once.
  void setLimit(int percent) {
    _limit = percent;
    _runner.job?.setCpuLimit(percent);
    if (_runner.isRunning) _servers?.setLimit(percent);
  }

  /// Leaves programs that are not ours without a limit.
  void release() => _servers?.release();

  Timer? _timer;
  final _clock = Stopwatch()..start();
  Duration? _lastTime, _lastApp, _lastBuilds;
  bool _sampling = false;

  void start() => _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => sample());

  Future<void> sample() async {
    if (_sampling) return;
    _sampling = true;
    try {
      final job = _runner.job;
      if (job != null) {
        // A child that started before its parent was in the job.
        if (_runner.pid case final pid?) {
          job.addTree(pid);
          _servers!.update(_limit);
        } else {
          release();
        }
        _update(WinJob.ownCpu(), job.usage().cpu + _servers!.cpu);
      } else {
        await _sampleUnix();
      }
    } finally {
      _sampling = false;
    }
  }

  void _update(Duration appCpu, Duration buildCpu) {
    final now = _clock.elapsed;
    if (_lastTime != null) {
      final span = (now - _lastTime!).inMicroseconds * Platform.numberOfProcessors;
      double share(Duration a, Duration b) =>
          span <= 0 ? 0 : ((a - b).inMicroseconds / span * 100).clamp(0, 100);
      app = share(appCpu, _lastApp!);
      builds = share(buildCpu, _lastBuilds!);
      notifyListeners();
    }
    _lastTime = now;
    _lastApp = appCpu;
    _lastBuilds = buildCpu;
  }

  Future<void> _sampleUnix() async {
    try {
      final r = await Process.run('ps', ['-A', '-o', 'pid=,ppid=,pcpu=']);
      final parents = <int, int>{};
      final use = <int, double>{};
      for (final line in LineSplitter.split(r.stdout as String)) {
        final f = line.trim().split(RegExp(r'\s+'));
        if (f.length != 3) continue;
        final id = int.parse(f[0]);
        parents[id] = int.parse(f[1]);
        use[id] = double.tryParse(f[2].replaceFirst(',', '.')) ?? 0;
      }
      app = (use[pid] ?? 0) / Platform.numberOfProcessors;
      builds =
          descendantsOf(pid, parents).fold<double>(0, (s, x) => s + (use[x] ?? 0)) /
          Platform.numberOfProcessors;
      notifyListeners();
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    release();
    super.dispose();
  }
}
