@Timeout(Duration(minutes: 15))
library;

import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:build_studio/src/models/app_settings.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/flutter_sdk.dart';
import 'package:build_studio/src/services/settings_store.dart';
import 'package:build_studio/src/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

/// Builds a new project with the real Flutter, the way the app does. Takes
/// minutes, so only .github/workflows/release.yml runs it, on every system.
void main() {
  test('a real project, from build to a zip that can be handed out', () async {
    final root = Directory(tempDir().resolveSymbolicLinksSync());
    final windows = Platform.isWindows;
    final exe = p.join(Platform.environment['FLUTTER_ROOT']!, 'bin', windows ? 'flutter.bat' : 'flutter');
    final os = currentHost.name;
    final made = await Process.run(
      exe,
      ['create', '--platforms=$os', '--project-name=sample', 'sample'],
      workingDirectory: root.path,
      runInShell: windows,
    );
    expect(made.exitCode, 0, reason: '${made.stdout}${made.stderr}');

    final c = AppController(store: SettingsStore(p.join(root.path, 'settings')));
    addTearDown(c.dispose);
    await c.store.save(
      AppSettings(
        projects: [
          ProjectProfile(path: p.join(root.path, 'sample'), targets: {os}),
        ],
        flutterPath: exe,
        soundOnFinish: false,
        checkUpdates: false,
      ),
    );
    await c.init();
    expect(c.sdk!.ok, isTrue, reason: c.sdk!.detail);
    await c.startBuild();
    expect(c.runState, RunState.succeeded, reason: c.log.lines.map((l) => l.text).join('\n'));

    final zip = c.exported.single;
    expect(zip.path, endsWith('.zip'));
    final files = ZipDecoder().decodeBytes(File(zip.path).readAsBytesSync());
    final program = files.firstWhere(
      (f) => switch (os) {
        'windows' => f.name.endsWith('sample.exe'),
        'macos' => f.name.endsWith('Contents/MacOS/sample'),
        _ => p.posix.basename(f.name) == 'sample',
      },
    );
    if (!windows) expect(program.mode & 0x49, isNot(0), reason: 'it can be run');
  }, skip: Platform.environment['REAL_BUILD'] == null ? 'set REAL_BUILD=1' : false);
}
