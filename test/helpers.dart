import 'dart:io';

import 'package:build_studio/src/models/app_settings.dart';
import 'package:build_studio/src/models/build_target.dart';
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

/// Writes a program that stands in for flutter: a batch file, or a shell
/// script on macOS and Linux.
String fakeProgram(String sdk, {required List<String> bat, required List<String> sh}) {
  final f = File(p.join(sdk, 'bin', Platform.isWindows ? 'flutter.bat' : 'flutter'))
    ..createSync(recursive: true);
  if (Platform.isWindows) {
    f.writeAsStringSync(['@echo off', ...bat].join('\r\n'));
  } else {
    f.writeAsStringSync(['#!/bin/sh', ...sh, ''].join('\n'));
    Process.runSync('chmod', ['+x', f.path]);
  }
  return f.path;
}

/// A stand-in for flutter: `clean` hangs (with a child process),
/// `analyze` fails, `test` takes two seconds, the rest succeed at once.
String fakeFlutter(Directory root) => fakeProgram(
  p.join(root.path, 'sdk'),
  bat: [
    'echo ARGS %*',
    'if "%2"=="clean" ping -n 60 127.0.0.1 >nul',
    'if "%2"=="test" ping -n 3 127.0.0.1 >nul',
    'if "%2"=="analyze" exit /b 1',
    'exit /b 0',
  ],
  sh: [
    r'echo "ARGS $*"',
    r'case "$2" in clean) sleep 60 ;; test) sleep 2 ;; analyze) exit 1 ;; esac',
    'exit 0',
  ],
);

Future<AppController> controller(Directory root, List<ProjectProfile> projects) async {
  // The projects of the tests are for Windows, wherever the tests run.
  final c = AppController(store: SettingsStore(p.join(root.path, 'settings')), host: HostOs.windows);
  addTearDown(c.dispose);
  final exe = fakeFlutter(root);
  c
    ..settings = AppSettings(projects: projects, flutterPath: exe, soundOnFinish: false)
    ..sdk = SdkInfo(executable: exe);
  await c.refreshProject();
  return c;
}
