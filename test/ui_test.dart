@TestOn('windows')
library;

import 'dart:io';

import 'package:build_studio/src/logic/artifacts.dart';
import 'package:build_studio/src/logic/error_summary.dart';
import 'package:build_studio/src/logic/signing.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/android_device.dart';
import 'package:build_studio/src/services/toolchain.dart';
import 'package:build_studio/src/state/app_controller.dart';
import 'package:build_studio/src/ui/app.dart';
import 'package:build_studio/src/ui/widgets/cpu_bar.dart';
import 'package:build_studio/src/ui/install_flow.dart';
import 'package:build_studio/src/ui/widgets/spinner.dart';
import 'package:build_studio/src/version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'features_test.dart' show apkBytes;
import 'helpers.dart';

/// A phone that keeps what was asked of it.
class FakePhone {
  FakePhone({this.installed = false, this.sameKey = true});
  bool installed;
  bool sameKey;
  final calls = <String>[];

  Future<ProcessResult> run(String exe, List<String> args) async {
    if (exe.contains('aapt2')) return ProcessResult(0, 0, 'gr.test.app\n', '');
    final a = args.first == '-s' ? args.skip(2).toList() : args;
    ProcessResult ok([String out = '']) => ProcessResult(0, 0, out, '');
    switch (a.first) {
      case 'devices':
        return ok('List of devices attached\nX1 device model:Pixel_9\n');
      case 'install':
        calls.add('install');
        if (installed && !sameKey) {
          return ProcessResult(0, 1, '', 'Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: x]');
        }
        installed = true;
        return ok('Success');
      case 'uninstall':
        calls.add('uninstall ${a[1]}');
        installed = false;
        sameKey = true;
        return ok('Success');
      case 'shell' when a[1] == 'getprop':
        return ok('arm64-v8a\n');
      case 'shell' when a[1] == 'pm':
        return ok(installed ? 'package:/data/app/x.apk' : '');
      case 'shell':
        calls.add('launch');
        return ok('Events injected: 1');
    }
    return ok();
  }
}

Future<AppController> open(
  WidgetTester tester, {
  Size size = const Size(1400, 900),
  String lang = 'el',
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late AppController c;
  await tester.runAsync(() async {
    final root = tempDir();
    final a = makeProject(root, 'alpha', '1.0.0+1', dirs: ['windows', 'android', 'web']);
    c = await controller(root, [
      ProjectProfile(path: a, targets: {'windows'}),
    ]);
  });
  c
    ..settings.language = lang
    ..ready = true;
  await tester.pumpWidget(BuildStudioApp(c: c));
  await tester.pumpAndSettle();
  return c;
}

void addApk(AppController c, {String owner = 'Android Debug'}) {
  final f = File(p.join(c.profile!.path, 'app-release.apk'))..writeAsBytesSync(apkBytes(owner: owner));
  c.artifacts = [
    Artifact(targetId: 'apk', path: f.path, isDirectory: false, sizeBytes: 9, modified: DateTime.now()),
  ];
  c.signing = {f.path: SigningKey.debug};
}

/// Lets real file and process work go on until [done], however slow the
/// computer is.
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  final clock = Stopwatch()..start();
  while (!done() && clock.elapsed < const Duration(seconds: 90)) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(done(), isTrue, reason: 'timed out');
  await tester.pump(const Duration(milliseconds: 400));
}

bool shown(String text) => find.text(text).evaluate().isNotEmpty;

/// Lets the 400 ms save timer finish before the test ends.
Future<void> finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('simple view: profile, version, build', (tester) async {
    final c = await open(tester);
    expect(find.text('Γρήγορο APK'), findsOneWidget);
    expect(find.text('Προετοιμασία'), findsNothing);
    c.updateProfile((p) {
      p.targets.clear();
      p.prep.clear();
    });
    await tester.pump();
    expect(find.textContaining('· Release'), findsNothing);
    await tester.tap(find.text('Γρήγορο APK'));
    await tester.pump();
    expect(c.profile!.targets, {'apk'});
    expect(find.text('Android APK · Release'), findsOneWidget);
    await tester.tap(find.text('+ patch'));
    await waitFor(tester, () => c.project!.version != '1.0.0+1');
    expect(c.project!.version, '1.0.1+2');
    // The message must not cover the CPU load.
    await tester.pump(const Duration(milliseconds: 400));
    final bar = tester.getRect(find.byType(CpuBar));
    final message = tester.getRect(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
    );
    expect(message.overlaps(bar), isFalse);
    await tester.tap(find.text('Περισσότερες επιλογές'));
    await tester.pumpAndSettle();
    expect(c.settings.simpleView, isFalse);
    expect(find.text('Προετοιμασία'), findsOneWidget);
    await finish(tester);
  });

  test('the version shown is the one of pubspec.yaml', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('\nversion: $appVersion+'));
  });

  testWidgets('waiting does not keep the computer busy', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: Spinner())));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
    // Material's own spinners draw 60 times a second for the whole build.
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final code = f.readAsStringSync();
      expect(code.contains('CircularProgressIndicator('), isFalse, reason: f.path);
      expect(RegExp(r'LinearProgressIndicator\((?!\s*value:)').hasMatch(code), isFalse, reason: f.path);
    }
  });

  testWidgets('CPU limit in the status bar', (tester) async {
    final c = await open(tester);
    expect(find.text('CPU 0%'), findsOneWidget);
    expect(find.text('Χωρίς όριο'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(Slider)));
    await tester.pump();
    expect(c.settings.cpuLimit, inInclusiveRange(50, 60));
    expect(find.text('Όριο ${c.settings.cpuLimit}%'), findsOneWidget);
    await finish(tester);
  }, skip: !Platform.isWindows);

  testWidgets('no CPU limit where it cannot work', (tester) async {
    await open(tester);
    expect(find.text('CPU 0%'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Χωρίς όριο'), findsNothing);
  }, skip: Platform.isWindows);

  // Any overflow fails these by itself.
  for (final size in [
    const Size(860, 600),
    const Size(1000, 640),
    const Size(1400, 900),
    const Size(1920, 1080),
  ]) {
    for (final lang in ['el', 'en']) {
      testWidgets('everything fits at ${size.width.toInt()}x${size.height.toInt()} $lang', (tester) async {
        final c = await open(tester, size: size, lang: lang);
        addApk(c);
        c
          ..steps.add(PipelineStep('Build Windows', const [], StepKind.build, targetId: 'windows'))
          ..runState = RunState.failed
          ..errorStep = 0
          ..error = const BuildError(ErrorKind.developerMode, ['line one', 'line two'])
          ..newFlutter = '3.51.0'
          ..updateMessage = 'x'
          ..lastSaved = DateTime(2026)
          ..tools = const ToolReport(
            computer: [
              ToolInfo('Git', '2.56', needed: true),
              ToolInfo('Java', null, needed: true),
              ToolInfo('NDK', null),
            ],
            project: [ToolInfo('Gradle', '9.1.0', detail: 'gradle-wrapper.properties')],
            packages: [ToolInfo('http', '1.2.0')],
          );
        c.profile!.options.buildName = '9.9.9';
        c.updateSettings((s) => s.simpleView = false);
        await tester.pumpAndSettle();
        if (size.width < 1100) {
          await tester.tap(find.byIcon(Icons.terminal).last);
          await tester.pumpAndSettle();
        }
        expect(find.textContaining('line one'), findsOneWidget);
        expect(find.textContaining(appVersion), findsOneWidget);
        for (final page in [1, 2, 3]) {
          c.page.value = page;
          await tester.pumpAndSettle();
          expect(find.textContaining(appVersion), findsWidgets, reason: 'page $page');
        }
        await finish(tester);
      });
    }
  }

  group('Flutter upgrade', () {
    /// An SDK in git with a changed file, and a flutter.bat that refuses to
    /// upgrade it without --force.
    Future<(AppController, String)> start(
      WidgetTester tester, {
      required Size size,
      required String lang,
    }) async {
      final c = await open(tester, size: size, lang: lang);
      late String root;
      await tester.runAsync(() async {
        root = p.join(tempDir().path, 'sdk');
        final exe = fakeProgram(
          root,
          bat: [
            'if "%2"=="--version" goto version',
            'if "%3"=="--force" goto force',
            'echo Your flutter checkout has local changes that would be erased by upgrading.',
            'exit /b 1',
            ':force',
            'git -C "%~dp0.." reset -q --hard',
            'echo 3.50.4> "%~dp0version.txt"',
            'exit /b 0',
            ':version',
            'set V=3.50.3',
            'if exist "%~dp0version.txt" set V=3.50.4',
            'echo {"frameworkVersion":"%V%","channel":"stable","dartSdkVersion":"3"}',
          ],
          sh: [
            r'cd "$(dirname "$0")"',
            r'if [ "$2" = --version ]; then',
            '  V=3.50.3; [ -f version.txt ] && V=3.50.4',
            r'''  echo "{\"frameworkVersion\":\"$V\",\"channel\":\"stable\",\"dartSdkVersion\":\"3\"}";''',
            r'elif [ "$3" = --force ]; then git -C .. reset -q --hard; echo 3.50.4 > version.txt',
            'else echo "Your flutter checkout has local changes that would be erased by upgrading."; exit 1; fi',
          ],
        );
        final file = File(p.join(root, 'pubspec.lock'))..writeAsStringSync('old\n');
        for (final args in [
          ['init', '-q'],
          ['add', '.'],
          ['-c', 'user.name=t', '-c', 'user.email=t@t', 'commit', '-qm', 'x'],
        ]) {
          expect(Process.runSync('git', args, workingDirectory: root).exitCode, 0);
        }
        file.writeAsStringSync('changed\n');
        c.settings.checkUpdates = false;
        await c.setFlutterPath(exe);
      });
      expect(c.sdk!.version, '3.50.3');
      c.page.value = 1;
      await tester.pumpAndSettle();
      await tester.tap(find.text('flutter upgrade'));
      await tester.pumpAndSettle();
      return (c, root);
    }

    for (final (size, lang, words) in [
      (
        const Size(860, 600),
        'en',
        ['Start', 'See what changed', 'pubspec.lock', 'Update with force', 'Flutter was updated'],
      ),
      (
        const Size(1400, 900),
        'el',
        ['Ξεκίνα', 'Δες τι έχει αλλάξει', 'pubspec.lock', 'Ενημέρωση με force', 'Το Flutter ενημερώθηκε'],
      ),
    ]) {
      testWidgets('fails, shows the changes, forces ($lang)', (tester) async {
        final (c, root) = await start(tester, size: size, lang: lang);
        final [begin, see, file, force, done] = words;
        await tester.tap(find.text(begin));
        await waitFor(tester, () => shown(see));
        expect(find.text(force), findsNothing);
        await tester.tap(find.text(see));
        await waitFor(tester, () => shown(file));
        await tester.tap(find.text(file));
        await waitFor(tester, () => find.textContaining('+changed').evaluate().isNotEmpty);
        await tester.tap(find.text(force));
        await waitFor(tester, () => shown(done));
        expect(find.textContaining('3.50.4'), findsWidgets);
        expect(c.sdk!.version, '3.50.4');
        expect(File(p.join(root, 'pubspec.lock')).readAsStringSync().trim(), 'old');
        await tester.tap(find.widgetWithText(FilledButton, lang == 'el' ? 'Εντάξει' : 'OK'));
        await finish(tester);
        expect(find.text(done), findsNothing);
      });
    }
  });

  group('install', () {
    Future<void> start(
      WidgetTester tester,
      FakePhone phone,
      bool Function() until, {
      String owner = 'Android Debug',
    }) async {
      final c = await open(tester, lang: 'en');
      addApk(c, owner: owner);
      final sdk = p.join(c.profile!.path, 'sdk');
      File(p.join(sdk, 'build-tools', '36.0.0', 'aapt2.exe')).createSync(recursive: true);
      installFlow(
        tester.element(find.byType(Scaffold).first),
        c,
        installer: AndroidInstaller(sdk, run: phone.run),
      );
      await waitFor(tester, until);
    }

    bool warned() => shown('Careful: debug key');

    testWidgets('a new app goes straight on', (tester) async {
      final phone = FakePhone();
      await start(tester, phone, () => phone.calls.contains('launch'));
      expect(phone.calls, ['install', 'launch']);
      await finish(tester);
    });

    testWidgets('debug key over an installed app: warns, then removes', (tester) async {
      final phone = FakePhone(installed: true);
      await start(tester, phone, warned);
      expect(phone.calls, isEmpty);
      await tester.tap(find.text('Remove & install'));
      await waitFor(tester, () => phone.calls.contains('launch'));
      expect(phone.calls, ['uninstall gr.test.app', 'install', 'launch']);
      await finish(tester);
    });

    testWidgets('debug key: cancel touches nothing', (tester) async {
      final phone = FakePhone(installed: true);
      await start(tester, phone, warned);
      await tester.tap(find.text('Cancel'));
      await waitFor(tester, () => !warned());
      await finish(tester);
      expect(phone.calls, isEmpty);
    });

    testWidgets('keeping the data, until the phone refuses', (tester) async {
      final phone = FakePhone(installed: true, sameKey: false);
      await start(tester, phone, warned);
      await tester.tap(find.text('Try without removing'));
      await waitFor(tester, () => shown('The old app must be removed'));
      expect(phone.calls, ['install']);
      await tester.tap(find.text('Remove & install'));
      await waitFor(tester, () => phone.calls.contains('launch'));
      expect(phone.calls, ['install', 'uninstall gr.test.app', 'install', 'launch']);
      await finish(tester);
    });

    testWidgets('own key: updates without a question', (tester) async {
      final phone = FakePhone(installed: true);
      await start(tester, phone, () => phone.calls.contains('launch'), owner: 'My Company');
      expect(phone.calls, ['install', 'launch']);
      await finish(tester);
    });
  });
}
