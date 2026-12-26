@TestOn('windows')
library;

import 'dart:io';

import 'package:build_studio/src/services/build_servers.dart';
import 'package:build_studio/src/services/win_job.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps one core busy in a child process, like Gradle's dartaotruntime.
/// Its own child does the work.
Future<Process> startServer(Directory dir) async {
  final work = File('${dir.path}\\work.ps1');
  await work.writeAsString(r'$end = (Get-Date).AddSeconds(40); while ((Get-Date) -lt $end) {}');
  return Process.start('cmd', [
    '/c',
    'powershell',
    '-NoProfile',
    '-ExecutionPolicy',
    'Bypass',
    '-File',
    work.path,
  ]);
}

Future<double> coresUsed(BuildServers s, int limit, {int seconds = 4}) async {
  s.update(limit);
  final before = s.cpu;
  final clock = Stopwatch()..start();
  for (var i = 0; i < seconds; i++) {
    await Future<void>.delayed(const Duration(seconds: 1));
    s.update(limit);
  }
  return (s.cpu - before).inMicroseconds / clock.elapsedMicroseconds;
}

void main() {
  test('recognises the servers builds are handed to', () {
    bool server(String name, String line) => isBuildServer(name, () => line);
    expect(server('java.exe', 'java -cp x org.gradle.launcher.daemon.bootstrap.GradleDaemon 9.5.0'), isTrue);
    expect(server('java.exe', 'java org.jetbrains.kotlin.daemon.KotlinCompileDaemon --x'), isTrue);
    expect(server('MSBuild.exe', 'MSBuild.exe /nologo /nodemode:1 /nodeReuse:true'), isTrue);
    expect(server('java.exe', 'java -jar minecraft.jar'), isFalse);
    expect(server('MSBuild.exe', 'MSBuild.exe my.sln'), isFalse);
    expect(server('chrome.exe', 'org.gradle.launcher.daemon.bootstrap.GradleDaemon'), isFalse);
  });

  test('reads the command line of a process', () {
    expect(WinJob.commandLineOf(pid).toLowerCase(), contains('flutter_tester'));
  });

  test('a server that was already running is measured, limited, and left alive', () async {
    final dir = await Directory.systemTemp.createTemp('servers');
    final server = await startServer(dir);
    addTearDown(() async {
      await Process.run('taskkill', ['/PID', '${server.pid}', '/T', '/F']);
      await dir.delete(recursive: true);
    });
    await Future<void>.delayed(const Duration(seconds: 3));
    final ours = WinJob.create()!;
    final servers = BuildServers(
      ours,
      isServer: (name, line) => name == 'cmd.exe' && line().contains(dir.path),
    );

    // Its earlier CPU time is not our build's.
    servers.update(100);
    expect(servers.cpu, lessThan(const Duration(milliseconds: 500)));

    expect(await coresUsed(servers, 100), greaterThan(0.4));
    final limited = await coresUsed(servers, 5);
    expect(limited, lessThan(0.05 * Platform.numberOfProcessors * 1.5));
    expect(limited, greaterThan(0));

    servers.release();
    expect(await coresUsed(servers, 100), greaterThan(0.4));
    // Stop, or closing the app, ends our processes only.
    ours.terminate();
    expect(WinJob.cpuOf(server.pid), isNotNull);
    expect(WinJob.processes().containsKey(server.pid), isTrue);
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('a process older than its "parent" is not its child', () {
    // Windows reuses process ids: this test did not start its own parent.
    final parent = WinJob.processParents()[pid]!;
    expect(WinJob.treeOf(pid, {parent: pid}), isEmpty);
    expect(WinJob.treeOf(parent, {pid: parent}), {pid});
  });
}
