import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'flutter_sdk.dart';

/// Runs one flutter command at a time, streaming its output line by line,
/// and can kill it together with its child processes.
class ProcessRunner {
  Process? _proc;
  bool _killed = false;

  bool get isRunning => _proc != null;
  bool get wasKilled => _killed;

  Future<int> run(
    String exe,
    List<String> args, {
    required String cwd,
    required void Function(String line, bool isStderr) onLine,
    String Function(String reason)? startError,
  }) async {
    _killed = false;
    final Process proc;
    try {
      proc = await startFlutter(exe, args, cwd: cwd);
    } on ProcessException catch (e) {
      onLine(startError?.call(e.message) ?? 'Cannot start: ${e.message}', true);
      return -1;
    }
    _proc = proc;
    final decoder = const Utf8Decoder(allowMalformed: true);
    final done = Future.wait([
      proc.stdout.transform(decoder).transform(const LineSplitter()).forEach((l) => onLine(l, false)),
      proc.stderr.transform(decoder).transform(const LineSplitter()).forEach((l) => onLine(l, true)),
    ]);
    final code = await proc.exitCode;
    // Children (gradle, dart) can keep the pipes open after a kill.
    await done.timeout(const Duration(seconds: 3), onTimeout: () => const []);
    _proc = null;
    return code;
  }

  Future<void> kill() async {
    final proc = _proc;
    if (proc == null) return;
    _killed = true;
    if (Platform.isWindows) {
      // flutter.bat runs dart.exe, which runs gradle/msbuild: kill the tree.
      await Process.run('taskkill', ['/PID', '${proc.pid}', '/T', '/F']);
    } else {
      try {
        await Process.run('pkill', ['-TERM', '-P', '${proc.pid}']);
      } catch (_) {}
      proc.kill(ProcessSignal.sigterm);
    }
  }
}
