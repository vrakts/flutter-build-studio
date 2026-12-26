@TestOn('windows')
library;

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:build_studio/src/logic/artifacts.dart';
import 'package:build_studio/src/logic/command_builder.dart';
import 'package:build_studio/src/models/app_settings.dart';
import 'package:build_studio/src/models/build_target.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/exporter.dart';
import 'package:build_studio/src/services/flutter_sdk.dart';
import 'package:build_studio/src/services/process_runner.dart';
import 'package:build_studio/src/services/settings_store.dart';
import 'package:build_studio/src/services/system_shell.dart';
import 'package:build_studio/src/services/win_job.dart';
import 'package:build_studio/src/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

final old = DateTime.now().subtract(const Duration(days: 2));

void file(String path, [String text = 'x', DateTime? time]) {
  final f = File(path)..createSync(recursive: true);
  f.writeAsStringSync(text);
  if (time != null) f.setLastModifiedSync(time);
}

String winOutput(String project) => p.join(project, 'build', 'windows', 'x64', 'runner', 'Release');

ProjectProfile winProfile(String path) => ProjectProfile(path: path, prep: {}, targets: {'windows'});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('results', () {
    test('an unchanged build still has its result', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      file(p.join(winOutput(a), 'alpha.exe'), 'exe', old);
      final c = await controller(root, [winProfile(a)]);
      await c.startBuild();
      expect(c.runState, RunState.succeeded);
      expect(c.artifacts, hasLength(1));
      expect(c.exported.single.name, 'alpha-1.0.0-windows-release.zip');
    });

    test('leftover APKs of other options are not results', () async {
      final d = tempDir().path;
      final out = p.join(d, 'build', 'app', 'outputs', 'flutter-apk');
      for (final n in ['app-release', 'app-dev-release', 'app-arm64-v8a-release', 'app-x86_64-release']) {
        file(p.join(out, '$n.apk'), 'x', old);
      }
      final apk = BuildTarget.byId('apk')!;
      Future<List<String>> names({String flavor = '', bool split = false}) async => [
        for (final a in await findArtifacts(
          d,
          apk,
          BuildMode.release,
          since: DateTime.now(),
          flavor: flavor,
          splitPerAbi: split,
        ))
          a.name,
      ]..sort();
      expect(await names(), ['app-release.apk']);
      expect(await names(flavor: 'dev'), ['app-dev-release.apk']);
      expect(await names(split: true), ['app-arm64-v8a-release.apk', 'app-x86_64-release.apk']);
    });

    test('the version is read again before the build', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      file(p.join(winOutput(a), 'alpha.exe'));
      final c = await controller(root, [winProfile(a)]);
      writePubspec(a, 'alpha', '2.0.0');
      await c.startBuild();
      expect(c.exported.single.name, 'alpha-2.0.0-windows-release.zip');
      expect(c.settings.history.first.version, '2.0.0');
    });

    test('collecting after switching project keeps the build in its own project', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0'), b = makeProject(root, 'beta', '9.0.0');
      file(p.join(winOutput(a), 'alpha.exe'));
      final c = await controller(root, [winProfile(a)..autoExport = false, winProfile(b)]);
      await c.startBuild();
      expect(c.exported, isEmpty);
      await c.selectProject(b);
      await c.exportNow();
      expect(c.exported.single.path, p.join(a, 'dist', 'alpha-1.0.0', 'alpha-1.0.0-windows-release.zip'));
      expect(Directory(p.join(b, 'dist')).existsSync(), isFalse);
    });

    test('edits and removal during a run do not affect it', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0'), b = makeProject(root, 'beta', '9.0.0');
      file(p.join(winOutput(a), 'alpha.exe'));
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.test},
        winProfile(b),
      ]);
      final run = c.startBuild();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(c.isLocked, isTrue);
      c.updateProfile((x) => x.options.buildName = '7.7.7');
      await c.removeProject(a);
      await c.selectProject(b);
      expect(c.profile!.path, a);
      await run;
      expect(c.exported.single.name, 'alpha-1.0.0-windows-release.zip');
      expect(c.settings.history.first.projectName, 'alpha');
      expect(c.settings.history.first.version, '1.0.0');
    });

    test('no new run while files are being collected', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      file(p.join(winOutput(a), 'alpha.exe'), 'x' * 3000000);
      final c = await controller(root, [winProfile(a)]);
      final states = <bool>[];
      c.addListener(() {
        if (c.exporting) states.add(c.isBusy);
      });
      final run = c.startBuild();
      await run;
      expect(states, isNotEmpty);
      expect(states, everyElement(isTrue));
      expect(c.isBusy, isFalse);
    });

    test('debug symbols are collected', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      file(p.join(winOutput(a), 'alpha.exe'));
      file(p.join(a, 'build', 'debug-info', 'windows', 'app.symbols'), 'sym');
      final c = await controller(root, [winProfile(a)..options.obfuscate = true]);
      // No real SDK here, but the arguments need none of the special ones.
      await c.startBuild();
      expect(c.exported.map((e) => e.name), [
        'alpha-1.0.0-windows-release.zip',
        'alpha-1.0.0-windows-release-symbols.zip',
      ]);
    });

    test('a zipped .app keeps its own folder', () async {
      final d = tempDir().path;
      file(p.join(d, 'My.app', 'Contents', 'Info.plist'));
      final out = await exportArtifacts(
        artifacts: [
          Artifact(
            targetId: 'macos',
            path: p.join(d, 'My.app'),
            isDirectory: true,
            sizeBytes: 1,
            modified: old,
          ),
        ],
        destDir: p.join(d, 'dist'),
        app: 'my',
        version: '1.0.0',
        mode: 'release',
        zip: true,
      );
      final names = ZipDecoder().decodeBytes(File(out.single.path).readAsBytesSync()).map((f) => f.name);
      expect(names, contains('My.app/Contents/Info.plist'));
    });

    test('a relative output folder is inside the project', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [winProfile(a)..exportDir = 'out/x']);
      expect(c.exportDirFor(c.profile!), p.join(a, 'out', 'x'));
      c.profile!.exportDir = root.path;
      expect(c.exportDirFor(c.profile!), root.path);
    });
  });

  group('settings', () {
    test('every project option survives a restart', () async {
      final prof = ProjectProfile(
        path: '/p',
        autoExport: false,
        zipExport: false,
        versionFolder: false,
        exportDir: 'x',
        lastUsed: DateTime(2026),
      );
      final back = ProjectProfile.fromJson(prof.toJson());
      expect(back.toJson(), prof.toJson());
      final s = AppSettings(simpleView: false, notifyOnFinish: true, checkUpdates: false, cpuLimit: 40);
      expect(AppSettings.fromJson(s.toJson()).toJson(), s.toJson());
    });

    test('one bad value does not cost the rest', () async {
      final s = AppSettings.fromJson({
        'accent': 'bad',
        'cpuLimit': 3,
        'projects': [
          {
            'path': '/a',
            'targets': ['web', 5],
            'options': {'wasm': 'yes', 'flavor': 'dev'},
          },
          'junk',
        ],
        'history': [
          {'time': 12, 'durationMs': 1.5},
        ],
      });
      expect(s.projects.single.targets, {'web'});
      expect(s.projects.single.options.flavor, 'dev');
      expect(s.cpuLimit, AppSettings.minCpuLimit);
      expect(s.history, hasLength(1));
    });

    test('a damaged file is kept and the backup is used', () async {
      final d = tempDir().path;
      final store = SettingsStore(d);
      await store.save(AppSettings(projects: [ProjectProfile(path: '/a')]));
      await store.save(
        AppSettings(
          projects: [
            ProjectProfile(path: '/a'),
            ProjectProfile(path: '/b'),
          ],
        ),
      );
      File(p.join(d, 'settings.json')).writeAsStringSync('{broken');
      final again = SettingsStore(d);
      final s = await again.load();
      expect(again.fromBackup, isTrue);
      expect(s.projects.map((x) => x.path), ['/a']);
      expect(File(again.damagedCopy!).readAsStringSync(), '{broken');
      await again.save(s);
      expect(jsonDecode(File(p.join(d, 'settings.json')).readAsStringSync()), isA<Map<String, dynamic>>());
    });

    test('saves at the same time do not collide', () async {
      final store = SettingsStore(tempDir().path);
      await Future.wait([for (var i = 10; i < 30; i++) store.save(AppSettings(cpuLimit: i))]);
      expect((await store.load()).cpuLimit, 29);
    });
  });

  group('commands', () {
    test('special characters reach the flutter tool unchanged', () async {
      final sdk = p.join(tempDir().path, 'my sdk');
      final cache = Directory(p.join(sdk, 'bin', 'cache'))..createSync(recursive: true);
      final realDart = p.join(Platform.environment['FLUTTER_ROOT']!, 'bin', 'cache', 'dart-sdk');
      final link = Link(p.join(cache.path, 'dart-sdk'))..createSync(realDart);
      addTearDown(link.deleteSync); // the link only, before the folder goes
      File(p.join(cache.path, 'flutter_tools.snapshot')).writeAsStringSync(
        "import 'dart:convert'; void main(List<String> a) => print(base64.encode(utf8.encode(jsonEncode(a))));",
      );
      final args = [
        '--dart-define=U=http://h/?a=1&b=2',
        '--dart-define=N=My App',
        '--dart-define=P=50%PATHEXT%',
        '--dart-define=Q=say "hi" ^ | <x>!',
        '--dart-define=G=Ελλάδα',
      ];
      final exe = Platform.isWindows
          ? p.join(sdk, 'bin', 'flutter.bat')
          : fakeProgram(
              sdk,
              bat: [],
              sh: [r'cd "$(dirname "$0")/cache"', r'exec dart-sdk/bin/dart flutter_tools.snapshot "$@"'],
            );
      final proc = await startFlutter(exe, args);
      final out = await proc.stdout.transform(utf8.decoder).join();
      expect(await proc.exitCode, 0);
      expect(jsonDecode(utf8.decode(base64.decode(out.trim()))), args);
    });

    test('define values stay out of the log', () async {
      final args = buildArgs(BuildTarget.byId('web')!, BuildOptions(dartDefines: 'KEY=secret-123456\nX=1'));
      final shown = displayCommand('flutter.bat', args, hideDefines: true);
      expect(shown, contains('--dart-define=KEY=•••'));
      expect(shown, isNot(contains('secret')));
      expect(displayCommand('flutter.bat', args), contains('secret-123456'));
      expect(hideValues('x secret-123456 1', defineValues(args)), 'x ••• 1');
    });

    test('a copied command quotes what a terminal would split', () {
      expect(displayCommand('flutter', ['--a=1&2']), 'flutter "--a=1&2"');
    });
  });

  group('stopping', () {
    Future<Set<int>> childrenOf(AppController c) async =>
        descendantsOf(pid, Platform.isWindows ? WinJob.processParents() : await ProcessRunner.unixParents());

    test('stop ends the whole tree', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.clean},
      ]);
      final before = await childrenOf(c);
      final run = c.startBuild();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final started = (await childrenOf(c)).difference(before);
      expect(started.length, greaterThanOrEqualTo(2)); // the shell and ping or sleep
      await c.cancel();
      await run;
      expect(c.runState, RunState.cancelled);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect((await childrenOf(c)).intersection(started), isEmpty);
    });

    test('stop right at the start is not lost', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.clean},
      ]);
      final run = c.startBuild();
      while (!c.isRunning) {
        await Future<void>.delayed(Duration.zero);
      }
      await c.cancel();
      await run.timeout(const Duration(seconds: 10));
      expect(c.runState, RunState.cancelled);
    });

    test('closing the app stops the run and saves', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.clean},
      ]);
      final run = c.startBuild();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await c.shutdown();
      await run;
      expect(c.isLocked, isFalse);
      expect((await c.store.load()).history.single.cancelled, isTrue);
    });
  });

  group('project', () {
    test('the step filter knows which run a line belongs to', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.pubGet},
      ]);
      await c.startBuild();
      await c.startBuild();
      final step0 = c.log.lines.where((l) => l.step == 0 && l.text.startsWith('▶')).toList();
      expect(step0, hasLength(2));
      expect(step0.where((l) => l.run == c.log.run), hasLength(1));
    });

    test('history brings back every option', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [
        winProfile(a)..prep = {PrepStep.pubGet},
      ]);
      c.profile!.options
        ..flavor = 'dev'
        ..buildName = '3.0.0';
      await c.startBuild();
      c.updateProfile((x) {
        x.options = BuildOptions(mode: BuildMode.debug);
        x.prep = {PrepStep.test};
        x.targets = {'web'};
      });
      final entry = HistoryEntry.fromJson(c.settings.history.first.toJson());
      await c.restoreFromHistory(entry);
      expect(c.profile!.options.flavor, 'dev');
      expect(c.profile!.options.buildName, '3.0.0');
      expect(c.profile!.options.mode, BuildMode.release);
      expect(c.profile!.prep, {PrepStep.pubGet});
      expect(c.profile!.targets, {'windows'});
    });

    test('the time estimate is for the same mode', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, [winProfile(a)]);
      await c.startBuild();
      expect(c.estimate, isNotNull);
      c.updateProfile((x) => x.options.mode = BuildMode.debug);
      expect(c.estimate, isNull);
    });

    test('the same folder is not added twice; pubspec.yaml means its folder', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      final c = await controller(root, []);
      expect(await c.addProject(a), isNull);
      expect(await c.addProject(a.toUpperCase()), isNull);
      expect(await c.addProject(p.join(a, 'pubspec.yaml')), isNull);
      expect(c.settings.projects, hasLength(1));
    });

    test('an unreadable pubspec is an issue, not a crash', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      File(p.join(a, 'pubspec.yaml')).writeAsBytesSync([0x6e, 0xff, 0xfe, 0x80]);
      final c = await controller(root, [winProfile(a)]);
      expect(c.project!.pubspecError, isNotNull);
      expect(c.issues.single.isError, isTrue);
    });

    test('a missing folder shows the nearest one that exists', () {
      final d = tempDir().path;
      expect(existingPath('$d/build/windows'), p.normalize(d));
      file(p.join(d, 'build', 'a.apk'));
      expect(existingPath('$d/build/a.apk'), p.join(d, 'build', 'a.apk'));
    });
  });
}
