import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'flutter_sdk.dart';
import 'win_job.dart';

/// Runs one flutter command at a time, streaming its output line by line,
/// and can kill it together with its child processes.
class ProcessRunner {
  Process? _proc;
  bool _killed = false;

  /// Holds the build processes on Windows (CPU use, CPU limit, stop).
  final WinJob? job = WinJob.create();

  bool get isRunning => _proc != null;
  int? get pid => _proc?.pid;

  Future<int> run(
    String exe,
    List<String> args, {
    required String cwd,
    required void Function(String line, bool isStderr) onLine,
    String root = '',
    Map<String, String> environment = const {},
    String Function(String reason)? startError,
  }) async {
    _killed = false;
    final Process proc;
    try {
      proc = await startFlutter(exe, args, cwd: cwd, root: root, environment: environment);
    } on ProcessException catch (e) {
      onLine(startError?.call(e.message) ?? 'Cannot start: ${e.message}', true);
      return -1;
    }
    _proc = proc;
    job?.addTree(proc.pid);
    final decoder = const Utf8Decoder(allowMalformed: true);
    final done = Future.wait([
      proc.stdout.transform(decoder).transform(const LineSplitter()).forEach((l) => onLine(l, false)),
      proc.stderr.transform(decoder).transform(const LineSplitter()).forEach((l) => onLine(l, true)),
    ]);
    // Stop was pressed while the process was starting.
    if (_killed) await kill();
    final code = await proc.exitCode;
    // Children (gradle, dart) can keep the pipes open after a kill.
    await done.timeout(const Duration(seconds: 3), onTimeout: () => const []);
    _proc = null;
    return code;
  }

  Future<void> kill() async {
    _killed = true;
    final proc = _proc;
    if (proc == null) return;
    if (Platform.isWindows) {
      // flutter.bat runs dart.exe, which runs gradle/msbuild: kill the tree.
      await Process.run('taskkill', ['/PID', '${proc.pid}', '/T', '/F']);
      job?.terminate();
    } else {
      for (final pid in {...descendantsOf(proc.pid, await unixParents()), proc.pid}) {
        Process.killPid(pid);
      }
    }
  }

  /// The parent of every process, on macOS and Linux.
  static Future<Map<int, int>> unixParents() async {
    try {
      final r = await Process.run('ps', ['-A', '-o', 'pid=,ppid=']);
      return {
        for (final line in LineSplitter.split(r.stdout as String))
          if (line.trim().split(RegExp(r'\s+')) case [final pid, final parent])
            int.parse(pid): int.parse(parent),
      };
    } catch (_) {
      return const {};
    }
  }
}
