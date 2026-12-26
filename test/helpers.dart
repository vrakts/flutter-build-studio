import 'dart:io';

import 'package:build_studio/src/models/app_settings.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/flutter_sdk.dart';
import 'package:build_studio/src/services/settings_store.dart';
import 'package:build_studio/src/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Directory tempDir() {
  final d = Directory.systemTemp.createTempSync('bs test ');
  addTearDown(() async {
    // Windows keeps files locked for a moment after a process ends.
    for (var i = 0; i < 20; i++) {
      try {
        return d.deleteSync(recursive: true);
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  });
  return d;
}

String makeProject(Directory root, String name, String version, {List<String> dirs = const ['windows']}) {
  final d = Directory(p.join(root.path, name))..createSync();
  for (final x in dirs) {
    Directory(p.join(d.path, x)).createSync();
  }
  writePubspec(d.path, name, version);
  return d.path;
}

void writePubspec(String dir, String name, String version) => File(
  p.join(dir, 'pubspec.yaml'),
).writeAsStringSync('name: $name\nversion: $version\ndependencies:\n  flutter:\n    sdk: flutter\n');

/// A stand-in for flutter.bat: `clean` hangs (with a child process),
/// `analyze` fails, `test` takes two seconds, the rest succeed at once.
String fakeFlutter(Directory root) {
  final bin = Directory(p.join(root.path, 'sdk', 'bin'))..createSync(recursive: true);
  final f = File(p.join(bin.path, 'flutter.bat'));
  f.writeAsStringSync(
    [
      '@echo off',
      'echo ARGS %*',
      'if "%2"=="clean" ping -n 60 127.0.0.1 >nul',
      'if "%2"=="test" ping -n 3 127.0.0.1 >nul',
      'if "%2"=="analyze" exit /b 1',
      'exit /b 0',
    ].join('\r\n'),
  );
  return f.path;
}

Future<AppController> controller(Directory root, List<ProjectProfile> projects) async {
  final c = AppController(store: SettingsStore(p.join(root.path, 'settings')));
  addTearDown(c.dispose);
  final exe = fakeFlutter(root);
  c
    ..settings = AppSettings(projects: projects, flutterPath: exe, soundOnFinish: false)
    ..sdk = SdkInfo(executable: exe);
  await c.refreshProject();
  return c;
}
