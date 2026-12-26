import 'win_job.dart';

/// The build servers that were already running before our build (see
/// [isBuildServer]), together with everything they start.
///
/// They get a job of their own that only measures and limits. It never ends
/// them: they may belong to Android Studio.
class BuildServers {
  BuildServers(this._ours, {this.isServer = isBuildServer});

  final WinJob _ours;
  final bool Function(String name, String Function() commandLine) isServer;
  final WinJob? _job = WinJob.create(killOnClose: false);

  final _known = <int, bool>{};
  final _inJob = <int>{};
  // Processes that Windows does not let us put in the job: only measured.
  final _loose = <int, Duration>{};
  Duration _last = Duration.zero;
  Duration _cpu = Duration.zero;
  int _limit = 100;

  /// CPU time they used while our builds were running.
  Duration get cpu => _cpu;

  /// Call every second while a build runs.
  void update(int limit) {
    final job = _job;
    if (job == null) return;
    _cpu += job.usage().cpu - _last;
    for (final pid in _loose.keys.toList()) {
      final now = WinJob.cpuOf(pid);
      if (now == null) {
        _loose.remove(pid);
      } else {
        _cpu += now - _loose[pid]!;
        _loose[pid] = now;
      }
    }

    final all = WinJob.processes();
    _known.removeWhere((pid, _) => !all.containsKey(pid));
    _inJob.removeWhere((pid) => !all.containsKey(pid));
    final parents = all.map((pid, p) => MapEntry(pid, p.parent));
    for (final MapEntry(key: pid, value: p) in all.entries) {
      final server = _known[pid] ??=
          isServer(p.name, () => WinJob.commandLineOf(pid)) && !_ours.contains(pid);
      if (!server) continue;
      for (final id in {pid, ...WinJob.treeOf(pid, parents)}) {
        if (_inJob.contains(id) || _loose.containsKey(id)) continue;
        if (job.add(id)) {
          _inJob.add(id);
        } else if (WinJob.cpuOf(id) case final now?) {
          _loose[id] = now;
        }
      }
    }
    // A process brings its earlier CPU time along: that is not our build's.
    _last = job.usage().cpu;
    setLimit(limit);
  }

  void setLimit(int percent) {
    if (percent == _limit) return;
    _limit = percent;
    _job?.setCpuLimit(percent);
  }

  /// The build ended: the servers go back to full speed.
  void release() {
    setLimit(100);
    _known.clear();
    _loose.clear();
    if (_job case final job?) _last = job.usage().cpu;
  }
}
