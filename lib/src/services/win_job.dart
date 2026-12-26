import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _CreateJobN = IntPtr Function(Pointer<Void>, Pointer<Utf16>);
typedef _CreateJobD = int Function(Pointer<Void>, Pointer<Utf16>);
typedef _SetInfoN = Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32);
typedef _SetInfoD = int Function(int, int, Pointer<Void>, int);
typedef _QueryInfoN = Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32, Pointer<Uint32>);
typedef _QueryInfoD = int Function(int, int, Pointer<Void>, int, Pointer<Uint32>);
typedef _OpenProcessN = IntPtr Function(Uint32, Int32, Uint32);
typedef _OpenProcessD = int Function(int, int, int);
typedef _TwoN = Int32 Function(IntPtr, IntPtr);
typedef _TwoD = int Function(int, int);
typedef _TerminateN = Int32 Function(IntPtr, Uint32);
typedef _OneN = Int32 Function(IntPtr);
typedef _OneD = int Function(int);
typedef _InJobN = Int32 Function(IntPtr, IntPtr, Pointer<Int32>);
typedef _InJobD = int Function(int, int, Pointer<Int32>);
typedef _SnapshotN = IntPtr Function(Uint32, Uint32);
typedef _SnapshotD = int Function(int, int);
typedef _WalkN = Int32 Function(IntPtr, Pointer<Uint8>);
typedef _WalkD = int Function(int, Pointer<Uint8>);
typedef _TimesN = Int32 Function(IntPtr, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>);
typedef _TimesD = int Function(int, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>);

typedef _NtInfoN = Int32 Function(IntPtr, Int32, Pointer<Void>, Uint32, Pointer<Uint32>);
typedef _NtInfoD = int Function(int, int, Pointer<Void>, int, Pointer<Uint32>);

/// Build servers that stay in memory between builds. When one is already
/// running (from Android Studio, a terminal), flutter hands it the work, so
/// the work happens outside the process tree of our build.
bool isBuildServer(String name, String Function() commandLine) => switch (name.toLowerCase()) {
  'java.exe' || 'javaw.exe' => commandLine().contains(
    RegExp(
      r'org\.gradle\.launcher\.daemon\.bootstrap\.GradleDaemon|org\.jetbrains\.kotlin\.daemon\.KotlinCompileDaemon',
    ),
  ),
  'msbuild.exe' => commandLine().toLowerCase().contains('/nodemode:'),
  _ => false,
};

/// All processes below [root] in a pid -> parent pid table.
Set<int> descendantsOf(int root, Map<int, int> parents) {
  final found = <int>{};
  var grew = true;
  while (grew) {
    grew = false;
    parents.forEach((pid, parent) {
      if (pid != root && (parent == root || found.contains(parent)) && found.add(pid)) grew = true;
    });
  }
  return found;
}

/// A Windows job object holding every build process. It gives the CPU time
/// of the whole process tree, limits its CPU while it runs, and ends the
/// tree at once (also if this app itself dies).
class WinJob {
  WinJob._(this._job);

  static final _k = DynamicLibrary.open('kernel32.dll');
  static final _create = _k.lookupFunction<_CreateJobN, _CreateJobD>('CreateJobObjectW');
  static final _set = _k.lookupFunction<_SetInfoN, _SetInfoD>('SetInformationJobObject');
  static final _query = _k.lookupFunction<_QueryInfoN, _QueryInfoD>('QueryInformationJobObject');
  static final _open = _k.lookupFunction<_OpenProcessN, _OpenProcessD>('OpenProcess');
  static final _assign = _k.lookupFunction<_TwoN, _TwoD>('AssignProcessToJobObject');
  static final _terminate = _k.lookupFunction<_TerminateN, _TwoD>('TerminateJobObject');
  static final _close = _k.lookupFunction<_OneN, _OneD>('CloseHandle');
  static final _inJob = _k.lookupFunction<_InJobN, _InJobD>('IsProcessInJob');
  static final _snapshot = _k.lookupFunction<_SnapshotN, _SnapshotD>('CreateToolhelp32Snapshot');
  static final _first = _k.lookupFunction<_WalkN, _WalkD>('Process32FirstW');
  static final _next = _k.lookupFunction<_WalkN, _WalkD>('Process32NextW');
  static final _times = _k.lookupFunction<_TimesN, _TimesD>('GetProcessTimes');

  static final _ntInfo = DynamicLibrary.open(
    'ntdll.dll',
  ).lookupFunction<_NtInfoN, _NtInfoD>('NtQueryInformationProcess');

  final int _job;

  /// With [killOnClose] the processes end together with this app.
  static WinJob? create({bool killOnClose = true}) {
    if (!Platform.isWindows) return null;
    final h = _create(nullptr, nullptr);
    if (h == 0) return null;
    if (!killOnClose) return WinJob._(h);
    // JOBOBJECT_EXTENDED_LIMIT_INFORMATION with KILL_ON_JOB_CLOSE.
    final info = calloc<Uint8>(144);
    (info + 16).cast<Uint32>().value = 0x2000;
    _set(h, 9, info.cast(), 144);
    calloc.free(info);
    return WinJob._(h);
  }

  bool contains(int pid) {
    final h = _open(0x1000, 0, pid);
    if (h == 0) return false;
    final inside = calloc<Int32>();
    final ok = _inJob(h, _job, inside) != 0 && inside.value != 0;
    calloc.free(inside);
    _close(h);
    return ok;
  }

  /// Puts a process in the job; its future children follow by themselves.
  bool add(int pid) {
    final h = _open(0x0100 | 0x0001 | 0x1000, 0, pid); // set quota, terminate, query
    if (h == 0) return false;
    final inside = calloc<Int32>();
    try {
      if (_inJob(h, _job, inside) != 0 && inside.value != 0) return true;
      return _assign(_job, h) != 0;
    } finally {
      calloc.free(inside);
      _close(h);
    }
  }

  /// Adds [pid] and any child it managed to start before it was added.
  void addTree(int pid) {
    add(pid);
    treeOf(pid, processParents()).forEach(add);
  }

  /// The processes below [root]. Windows reuses process ids, so a "child"
  /// older than its parent belongs to somebody else.
  static Set<int> treeOf(int root, Map<int, int> parents) {
    final started = <int, int>{};
    int start(int pid) => started[pid] ??= _timesOf(pid)?.start ?? 0;
    final below = descendantsOf(root, parents);
    return descendantsOf(root, {
      for (final pid in below)
        if (start(pid) >= start(parents[pid]!)) pid: parents[pid]!,
    });
  }

  static Map<int, int> processParents() => processes().map((pid, p) => MapEntry(pid, p.parent));

  static Map<int, ({int parent, String name})> processes() {
    final snap = _snapshot(0x2, 0);
    if (snap == -1) return const {};
    // PROCESSENTRY32W, 64-bit layout.
    final e = calloc<Uint8>(568);
    e.cast<Uint32>().value = 568;
    final out = <int, ({int parent, String name})>{};
    var ok = _first(snap, e);
    while (ok != 0) {
      out[(e + 8).cast<Uint32>().value] = (
        parent: (e + 32).cast<Uint32>().value,
        name: (e + 44).cast<Utf16>().toDartString(),
      );
      ok = _next(snap, e);
    }
    calloc.free(e);
    _close(snap);
    return out;
  }

  /// CPU limit as a share of the whole computer; 100 removes it.
  bool setCpuLimit(int percent) {
    final info = calloc<Uint32>(2);
    if (percent < 100) {
      info[0] = 0x1 | 0x4; // enable, hard cap
      info[1] = percent.clamp(1, 99) * 100;
    }
    final ok = _set(_job, 15, info.cast(), 8);
    calloc.free(info);
    return ok != 0;
  }

  /// CPU time used so far by every process that was ever in the job, and
  /// how many are alive.
  ({Duration cpu, int active}) usage() {
    final info = calloc<Uint8>(48);
    _query(_job, 1, info.cast(), 48, nullptr);
    final ticks = info.cast<Int64>().value + (info + 8).cast<Int64>().value;
    final active = (info + 40).cast<Uint32>().value;
    calloc.free(info);
    return (cpu: Duration(microseconds: ticks ~/ 10), active: active);
  }

  void terminate() => _terminate(_job, 1);

  /// CPU time of this app's own process.
  static Duration ownCpu() => _readTimes(-1)!.cpu; // -1: the current process

  /// CPU time of a process, or null when it has ended or is not ours to see.
  static Duration? cpuOf(int pid) => _timesOf(pid)?.cpu;

  static ({Duration cpu, int start})? _timesOf(int pid) {
    final h = _open(0x1000, 0, pid);
    if (h == 0) return null;
    final t = _readTimes(h);
    _close(h);
    return t;
  }

  static ({Duration cpu, int start})? _readTimes(int handle) {
    final t = calloc<Uint64>(4);
    final ok = _times(handle, t, t + 1, t + 2, t + 3) != 0;
    final out = (cpu: Duration(microseconds: (t[2] + t[3]) ~/ 10), start: t[0]);
    calloc.free(t);
    return ok ? out : null;
  }

  static String commandLineOf(int pid) {
    final h = _open(0x1000, 0, pid);
    if (h == 0) return '';
    const size = 70000; // the longest command line, and its UNICODE_STRING
    final b = calloc<Uint8>(size);
    try {
      if (_ntInfo(h, 60, b.cast(), size, nullptr) != 0) return '';
      final length = b.cast<Uint16>().value ~/ 2;
      final text = Pointer<Utf16>.fromAddress((b + 8).cast<Uint64>().value);
      return length == 0 ? '' : text.toDartString(length: length);
    } finally {
      calloc.free(b);
      _close(h);
    }
  }
}
