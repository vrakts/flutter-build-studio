import 'dart:io';

import 'package:build_studio/src/services/shell_path.dart';
import 'package:build_studio/src/services/system_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../tool/licenses.dart' as licenses;
import 'helpers.dart';

void main() {
  test('reads the PATH out of whatever a shell prints', () {
    expect(ShellPath.parse('Welcome!\n__PATH__/a b:/c__END__\nbye'), '/a b:/c');
    expect(ShellPath.parse('command not found'), '');
  });

  test('the PATH of the shell comes first, nothing twice', () {
    final path = ShellPath.merge('/x/flutter/bin:/usr/bin', '/usr/bin:/own', '/home/me').split(':');
    expect(path.take(3), ['/x/flutter/bin', '/usr/bin', '/own']);
    expect(path, contains('/opt/homebrew/bin'));
    expect(path.toSet().length, path.length);
  });

  test('finds a program that only the terminal knows', () async {
    final root = tempDir();
    final exe = fakeProgram(p.join(root.path, 'my sdk'), bat: [], sh: ['echo hi']);
    final shell = File(p.join(root.path, 'shell'))
      ..writeAsStringSync('#!/bin/sh\necho Hello\nPATH="${p.dirname(exe)}:\$PATH"\neval "\$2"\n');
    Process.runSync('chmod', ['+x', shell.path]);
    await ShellPath.load(shell: shell.path);
    addTearDown(ShellPath.load);
    expect(ShellPath.find('flutter'), exe);
    expect(ShellPath.find('no-such-program'), 'no-such-program');
    expect(ShellPath.environment['PATH'], startsWith(p.dirname(exe)));
  }, skip: Platform.isWindows);

  test('a shell that hangs does not stop the app', () async {
    final shell = File(p.join(tempDir().path, 'shell'))..writeAsStringSync('#!/bin/sh\nexec sleep 60\n');
    Process.runSync('chmod', ['+x', shell.path]);
    await ShellPath.load(shell: shell.path).timeout(const Duration(seconds: 15));
    addTearDown(ShellPath.load);
    expect(ShellPath.environment['PATH'], contains('/usr/bin'));
  }, skip: Platform.isWindows);

  test('a command for the Terminal of the Mac is quoted twice', () {
    expect(
      SystemShell.appleTerminalScript(['/a b/flutter', "it's", r'x"y\z']),
      r"""tell application "Terminal" to do script "'/a b/flutter' 'it'\\''s' 'x\"y\\z'" """.trim(),
    );
  });

  test('THIRD_PARTY_LICENSES.md is up to date', () {
    expect(
      File('THIRD_PARTY_LICENSES.md').readAsStringSync().replaceAll('\r\n', '\n') == licenses.document(),
      isTrue,
      reason: 'run: dart run tool/licenses.dart',
    );
  });
}
