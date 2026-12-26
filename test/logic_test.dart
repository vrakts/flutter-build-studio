import 'dart:io';
import 'dart:ui' show Locale;

import 'package:build_studio/l10n/app_localizations.dart';
import 'package:build_studio/src/logic/artifacts.dart';
import 'package:build_studio/src/logic/command_builder.dart';
import 'package:build_studio/src/logic/doctor_parser.dart';
import 'package:build_studio/src/logic/log_classifier.dart';
import 'package:build_studio/src/logic/project_info.dart';
import 'package:build_studio/src/logic/validator.dart';
import 'package:build_studio/src/models/app_settings.dart';
import 'package:build_studio/src/models/build_target.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/exporter.dart';
import 'package:build_studio/src/services/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

BuildTarget t(String id) => BuildTarget.byId(id)!;

final el = lookupAppLocalizations(const Locale('el'));
final en = lookupAppLocalizations(const Locale('en'));

const pubspec = '''
name: my_app
description: A test app.
version: 1.4.2+17
environment:
  sdk: ^3.0.0
dependencies:
  flutter:
    sdk: flutter
''';

ProjectInfo project({Set<String> dirs = const {'android', 'web', 'windows'}}) =>
    parsePubspec('/p', pubspec, dirs);

List<Issue> check(
  ProjectProfile prof, {
  HostOs host = HostOs.windows,
  ProjectInfo? info,
  bool sdk = true,
  AppLocalizations? l,
}) => validate(
  l: l ?? el,
  project: info ?? project(),
  profile: prof,
  host: host,
  sdkFound: sdk,
  fileExists: (rel) => rel == 'lib/main_prod.dart',
);

void main() {
  group('splitArgs', () {
    test('splits on spaces and keeps quoted text', () {
      expect(splitArgs('--a  --b="x y" \'c d\''), ['--a', '--b=x y', 'c d']);
      expect(splitArgs('   '), isEmpty);
      expect(splitArgs('""'), ['']);
    });
  });

  group('buildArgs', () {
    test('plain release build', () {
      expect(buildArgs(t('apk'), BuildOptions()), ['--no-color', 'build', 'apk', '--release']);
    });

    test('all options are mapped', () {
      final o = BuildOptions(
        mode: BuildMode.profile,
        buildName: '2.0.0',
        buildNumber: '42',
        obfuscate: true,
        dartDefines: 'A=1\n# comment\n\nB=two',
        flavor: 'prod',
        targetFile: 'lib/main_prod.dart',
        splitPerAbi: true,
        extraArgs: '--no-tree-shake-icons',
        verbose: true,
      );
      expect(buildArgs(t('apk'), o), [
        '--no-color',
        'build',
        'apk',
        '--profile',
        '--build-name=2.0.0',
        '--build-number=42',
        '--obfuscate',
        '--split-debug-info=build/debug-info/apk',
        '--dart-define=A=1',
        '--dart-define=B=two',
        '--flavor=prod',
        '--target=lib/main_prod.dart',
        '--split-per-abi',
        '--no-tree-shake-icons',
        '-v',
      ]);
    });

    test('target-specific options are dropped elsewhere', () {
      final o = BuildOptions(obfuscate: true, flavor: 'prod', splitPerAbi: true, wasm: true, baseHref: '/x/');
      final web = buildArgs(t('web'), o);
      expect(web, containsAll(['--wasm', '--base-href=/x/']));
      expect(web.any((a) => a.startsWith('--obfuscate') || a.startsWith('--flavor')), isFalse);
      final win = buildArgs(t('windows'), o);
      expect(
        win.any((a) => a.contains('wasm') || a.contains('flavor') || a.contains('split-per-abi')),
        isFalse,
      );
      expect(win, contains('--obfuscate'));
    });

    test('no obfuscation in debug', () {
      final o = BuildOptions(mode: BuildMode.debug, obfuscate: true);
      expect(buildArgs(t('windows'), o), isNot(contains('--obfuscate')));
    });

    test('ios builds without signing', () {
      expect(buildArgs(t('ios'), BuildOptions()), containsAllInOrder(['build', 'ios', '--no-codesign']));
    });

    test('display command hides global flags and the path', () {
      expect(
        displayCommand(r'C:\flutter\bin\flutter.bat', ['--no-color', 'build', 'web', '--base-href=/a b/']),
        'flutter build web "--base-href=/a b/"',
      );
    });
  });

  group('validate', () {
    test('a good configuration has no errors', () {
      final prof = ProjectProfile(path: '/p', targets: {'windows', 'apk', 'web'});
      expect(check(prof).where((i) => i.isError), isEmpty);
    });

    test('missing SDK and empty selection block the run', () {
      final prof = ProjectProfile(path: '/p', prep: {}, targets: {});
      final r = triage(check(prof, sdk: false));
      expect(r.blocking, hasLength(2));
    });

    test('no project', () {
      final issues = validate(
        l: el,
        project: null,
        profile: ProjectProfile(path: ''),
        host: HostOs.linux,
        sdkFound: true,
        fileExists: (_) => false,
      );
      expect(issues.single.fixes.single.kind, FixKind.pickProject);
    });

    test('non-flutter pubspec', () {
      final info = parsePubspec('/p', 'name: x\n', {});
      final issues = check(ProjectProfile(path: '/p'), info: info);
      expect(issues.single.isError, isTrue);
    });

    test('platform not buildable on this host is a target error', () {
      final prof = ProjectProfile(path: '/p', targets: {'windows', 'ios', 'macos'});
      final r = triage(
        check(
          prof,
          host: HostOs.linux,
          info: project(dirs: {'windows', 'ios', 'macos'}),
        ),
      );
      expect(r.blocking, isEmpty);
      expect(r.badTargets, {'windows', 'ios', 'macos'});
    });

    test('missing platform folder offers one add-fix per folder', () {
      final prof = ProjectProfile(path: '/p', targets: {'apk', 'appbundle'});
      final issues = check(prof, info: project(dirs: {}));
      final adds = issues.expand((i) => i.fixes).where((f) => f.kind == FixKind.addPlatform);
      expect(adds.map((f) => f.value), ['android']);
      expect(triage(issues).badTargets, {'apk', 'appbundle'});
    });

    test('ipa only in release', () {
      final prof = ProjectProfile(
        path: '/p',
        targets: {'ipa'},
        options: BuildOptions(mode: BuildMode.debug),
      );
      final issues = check(
        prof,
        host: HostOs.macos,
        info: project(dirs: {'ios'}),
      );
      expect(triage(issues).badTargets, {'ipa'});
    });

    test('bad build number, defines, files and href', () {
      final prof = ProjectProfile(
        path: '/p',
        targets: {'web'},
        options: BuildOptions(
          buildNumber: '1.2',
          dartDefines: 'GOOD=1\nBAD',
          dartDefineFile: 'missing.json',
          targetFile: 'lib/main_prod.dart',
          baseHref: 'app',
        ),
      );
      final errors = triage(check(prof)).blocking.map((i) => i.message).toList();
      expect(errors, hasLength(4));
    });

    test('odd version is only a warning', () {
      final prof = ProjectProfile(
        path: '/p',
        targets: {'web'},
        options: BuildOptions(buildName: 'v2'),
      );
      final issues = check(prof);
      expect(issues.single.severity, Severity.warning);
    });
  });

  group('languages', () {
    test('messages exist in Greek and English', () {
      final prof = ProjectProfile(path: '/p', targets: {'ios'});
      final g = check(
        prof,
        host: HostOs.windows,
        info: project(dirs: {'ios'}),
        l: el,
      ).single.message;
      final e = check(
        prof,
        host: HostOs.windows,
        info: project(dirs: {'ios'}),
        l: en,
      ).single.message;
      expect(g, contains('δεν μπορεί να γίνει build σε Windows'));
      expect(e, 'iOS: cannot be built on Windows. Only supported on macOS.');
    });

    test('plurals', () {
      expect(el.filesCount(1), '1 αρχείο');
      expect(el.filesCount(3), '3 αρχεία');
      expect(en.filesCount(3), '3 files');
      expect(en.exportDone(2, '/d'), '2 files copied to /d');
    });
  });

  group('pubspec', () {
    test('reads name and version parts', () {
      final p = project();
      expect(p.isValid, isTrue);
      expect(p.name, 'my_app');
      expect(p.buildName, '1.4.2');
      expect(p.buildNumber, '17');
    });

    test('broken yaml is reported', () {
      final p = parsePubspec('/p', 'name: [', {});
      expect(p.pubspecError, isNotNull);
      expect(p.isValid, isFalse);
    });
  });

  group('doctor', () {
    const out = '''
[✓] Flutter (Channel stable, 3.50.3, on Microsoft Windows [Version 10.0.22631], locale el-GR) [1,234ms]
    • Flutter version 3.50.3 on channel stable at C:\\src\\flutter
    • Dart version 3.14.3
[√] Windows Version (Windows 11 or higher, 23H2) [2.1s]
[!] Android toolchain - develop for Android devices (Android SDK version 35.0.0)
    • Android SDK at C:\\Android
    ! Some Android licenses not accepted.
      Run `flutter doctor --android-licenses` to accept them.
[✗] Chrome - develop for the web (Cannot find Chrome executable at google-chrome)
    ✗ Cannot find Chrome. Try setting CHROME_EXECUTABLE to a Chrome executable.
[X] Visual Studio - develop Windows apps
    X Visual Studio not installed; this is necessary to develop Windows apps.

! Doctor found issues in 3 categories.
''';

    test('sections, statuses and details', () {
      final r = parseDoctor(out);
      expect(r.sections.map((s) => s.status), [
        DoctorStatus.ok,
        DoctorStatus.ok,
        DoctorStatus.partial,
        DoctorStatus.missing,
        DoctorStatus.missing,
      ]);
      expect(r.sections.first.title, startsWith('Flutter (Channel stable'));
      expect(r.sections.first.title, isNot(contains('1,234ms')));
      final android = r.sections[2];
      expect(android.hintCount, 1);
      expect(android.details.last.text, contains('--android-licenses'));
      expect(r.sections[3].errorCount, 1);
      expect(r.sections[4].errorCount, 1);
      expect(r.issueCount, 3);
      expect(r.summary, 'Doctor found issues in 3 categories.');
    });

    test('all good', () {
      final r = parseDoctor('[✓] Flutter (Channel stable)\n    • ok\n\n• No issues found!\n');
      expect(r.allGood, isTrue);
      expect(r.summary, 'No issues found!');
    });
  });

  group('log classifier', () {
    test('levels', () {
      expect(classifyLine('lib/main.dart:3:1: Error: Undefined name'), LogLevel.error);
      expect(classifyLine('FAILURE: Build failed with an exception.'), LogLevel.error);
      expect(classifyLine('warning: unused import'), LogLevel.warning);
      expect(
        classifyLine('✓ Built build/app/outputs/flutter-apk/app-release.apk (20.1MB)'),
        LogLevel.success,
      );
      expect(classifyLine('Got dependencies!'), LogLevel.success);
      expect(classifyLine('No issues found! (ran in 3.1s)'), LogLevel.success);
      expect(classifyLine('0 errors, 0 warnings'), isNot(LogLevel.error));
      expect(classifyLine('Compiling lib/main.dart'), LogLevel.normal);
    });
  });

  group('artifacts', () {
    test('rules point at the flutter output folders', () {
      expect(outputFolder(t('windows'), BuildMode.release), 'build/windows/x64/runner/Release');
      expect(outputFolder(t('linux'), BuildMode.profile), 'build/linux/x64/profile/bundle');
      expect(outputFolder(t('apk'), BuildMode.release), 'build/app/outputs/flutter-apk');
      expect(outputFolder(t('web'), BuildMode.debug), 'build/web');
    });

    test('finds only the outputs of the mode', () async {
      final dir = await Directory.systemTemp.createTemp('bs');
      addTearDown(() => dir.delete(recursive: true));
      final apkDir = Directory('${dir.path}/build/app/outputs/flutter-apk')..createSync(recursive: true);
      File('${apkDir.path}/app-release.apk').writeAsStringSync('x' * 2048);
      File('${apkDir.path}/app-release.apk.sha1').writeAsStringSync('sha');
      File('${apkDir.path}/app-debug.apk').writeAsStringSync('d');
      final found = await findArtifacts(dir.path, t('apk'), BuildMode.release);
      expect(found.map((a) => a.name), ['app-release.apk']);
      expect(found.single.sizeBytes, 2048);
      final unchanged = await findArtifacts(
        dir.path,
        t('apk'),
        BuildMode.release,
        since: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(unchanged.map((a) => a.name), ['app-release.apk']);
    });

    test('formatting', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(20 * 1024 * 1024 + 100000), '20.1 MB');
      expect(formatDuration(const Duration(seconds: 42), el), '42 δευτ.');
      expect(formatDuration(const Duration(seconds: 125), el), '2:05 λεπτά');
      expect(formatDuration(const Duration(seconds: 125), en), '2:05 min');
      expect(formatDuration(const Duration(minutes: 75), en), '1 h 15 min');
    });
  });

  group('export names', () {
    Artifact a(String path, {bool dir = false}) =>
        Artifact(targetId: 'apk', path: path, isDirectory: dir, sizeBytes: 0, modified: DateTime(2026));

    test('files keep ABI, folders get zip', () {
      expect(
        exportName(
          app: 'my_app',
          version: '1.2.0',
          targetId: 'apk',
          mode: 'release',
          artifact: a('/b/app-arm64-v8a-release.apk'),
          zip: true,
        ),
        'my_app-1.2.0-apk-arm64-v8a-release.apk',
      );
      expect(
        exportName(
          app: 'my_app',
          version: '1.2.0',
          targetId: 'apk',
          mode: 'release',
          artifact: a('/b/app-release.apk'),
          zip: true,
        ),
        'my_app-1.2.0-apk-release.apk',
      );
      expect(
        exportName(
          app: 'my_app',
          version: '',
          targetId: 'windows',
          mode: 'release',
          artifact: a('/b/Release', dir: true),
          zip: true,
        ),
        'my_app-windows-release.zip',
      );
    });

    test('exports files and zips folders', () async {
      final dir = await Directory.systemTemp.createTemp('bs');
      addTearDown(() => dir.delete(recursive: true));
      final bundle = Directory('${dir.path}/Release')..createSync();
      File('${bundle.path}/app.exe').writeAsStringSync('exe');
      Directory('${bundle.path}/data').createSync();
      File('${bundle.path}/data/x.dat').writeAsStringSync('data');
      final apk = File('${dir.path}/app-release.apk')..writeAsStringSync('apk');
      final out = await exportArtifacts(
        artifacts: [
          Artifact(
            targetId: 'windows',
            path: bundle.path,
            isDirectory: true,
            sizeBytes: 7,
            modified: DateTime.now(),
          ),
          Artifact(
            targetId: 'apk',
            path: apk.path,
            isDirectory: false,
            sizeBytes: 3,
            modified: DateTime.now(),
          ),
        ],
        destDir: '${dir.path}/dist',
        app: 'game',
        version: '1.0.0',
        mode: 'release',
        zip: true,
      );
      expect(out.map((e) => e.name), ['game-1.0.0-windows-release.zip', 'game-1.0.0-apk-release.apk']);
      expect(out.map((e) => e.targetId), ['windows', 'apk']);
      expect(out.first.isDirectory, isFalse);
      expect(out.first.sizeBytes, File(out.first.path).lengthSync());
      expect(out.first.sizeBytes, greaterThan(0));
      expect(out.last.source.path, apk.path);

      // Without zip, folders are copied as folders.
      final copies = await exportArtifacts(
        artifacts: [
          Artifact(
            targetId: 'web',
            path: bundle.path,
            isDirectory: true,
            sizeBytes: 7,
            modified: DateTime.now(),
          ),
        ],
        destDir: '${dir.path}/dist2',
        app: 'game',
        version: '',
        mode: 'release',
        zip: false,
      );
      expect(copies.single.name, 'game-web-release');
      expect(copies.single.isDirectory, isTrue);
      expect(File('${copies.single.path}/data/x.dat').readAsStringSync(), 'data');
    });

    test('output folder per version', () {
      expect(
        exportFolder(base: '/d', app: 'game', version: '1.2.0', versionFolder: true),
        p.join('/d', 'game-1.2.0'),
      );
      expect(exportFolder(base: '/d', app: 'game', version: '', versionFolder: true), p.join('/d', 'game'));
      expect(exportFolder(base: '/d', app: 'game', version: '1.2.0', versionFolder: false), '/d');
    });
  });

  group('settings', () {
    test('round trip through the store', () async {
      final dir = await Directory.systemTemp.createTemp('bs');
      addTearDown(() => dir.delete(recursive: true));
      final store = SettingsStore(dir.path);
      final s = AppSettings(flutterPath: '/f/flutter', stopOnError: false);
      s.projects.add(
        ProjectProfile(
          path: '/p',
          prep: {PrepStep.doctor, PrepStep.pubGet},
          targets: {'web', 'apk'},
          options: BuildOptions(mode: BuildMode.profile, dartDefines: 'A=1', wasm: true),
          autoExport: true,
        ),
      );
      s.selectedPath = '/p';
      s.addHistory(
        HistoryEntry(
          time: DateTime(2026, 12, 20, 10),
          projectPath: '/p',
          projectName: 'p',
          version: '1.0.0',
          mode: 'release',
          targets: ['web'],
          prep: ['flutter pub get'],
          success: true,
          cancelled: false,
          duration: const Duration(seconds: 90),
          failedSteps: [],
          artifacts: ['/p/build/web'],
        ),
      );
      await store.save(s);
      final back = await store.load();
      expect(back.flutterPath, '/f/flutter');
      expect(back.stopOnError, isFalse);
      final prof = back.selected!;
      expect(prof.prep, {PrepStep.doctor, PrepStep.pubGet});
      expect(prof.targets, {'web', 'apk'});
      expect(prof.options.mode, BuildMode.profile);
      expect(prof.options.wasm, isTrue);
      expect(prof.autoExport, isTrue);
      expect(back.history.single.duration, const Duration(seconds: 90));
    });

    test('a corrupt file gives defaults', () async {
      final dir = await Directory.systemTemp.createTemp('bs');
      addTearDown(() => dir.delete(recursive: true));
      File('${dir.path}/settings.json').writeAsStringSync('{not json');
      final s = await SettingsStore(dir.path).load();
      expect(s.projects, isEmpty);
    });

    test('unknown targets are dropped', () {
      final p = ProjectProfile.fromJson({
        'path': '/p',
        'targets': ['web', 'fuchsia'],
      });
      expect(p.targets, {'web'});
    });
  });
}
