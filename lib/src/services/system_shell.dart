import 'dart:io';

import 'package:path/path.dart' as p;

/// What to show for [path]: itself, or the nearest folder above it that
/// exists. Explorer opens an unrelated folder for a path that is missing or
/// that mixes `/` and `\`.
String existingPath(String path) {
  var cur = p.normalize(path);
  while (FileSystemEntity.typeSync(cur) == FileSystemEntityType.notFound) {
    final up = p.dirname(cur);
    if (up == cur) break;
    cur = up;
  }
  return cur;
}

/// Opens folders and files with the desktop's file manager.
class SystemShell {
  /// Opens a folder, or shows a file selected in its folder.
  static Future<void> reveal(String wanted) async {
    final path = existingPath(wanted);
    final isFile = await FileSystemEntity.isFile(path);
    if (Platform.isWindows) {
      await Process.start('explorer.exe', isFile ? ['/select,', path] : [path]);
    } else if (Platform.isMacOS) {
      await Process.start('open', isFile ? ['-R', path] : [path]);
    } else {
      await Process.start('xdg-open', [isFile ? File(path).parent.path : path]);
    }
  }

  /// Opens a file or an address with its default program.
  static Future<void> open(String path) async {
    if (Platform.isWindows) {
      // Not `cmd /c start`: cmd would interpret & and % in the path.
      await Process.start('rundll32.exe', ['url.dll,FileProtocolHandler', path]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [path]);
    } else {
      await Process.start('xdg-open', [path]);
    }
  }

  /// Runs a command that asks questions, in a terminal the user can answer.
  static Future<void> runInTerminal(String exe, List<String> args) async {
    if (Platform.isWindows) {
      // cmd /k keeps the window open. `start` takes a quoted title first.
      await Process.start('cmd', ['/c', 'start', '', 'cmd', '/k', exe, ...args]);
    } else if (Platform.isMacOS) {
      final command = [exe, ...args].map((a) => "'$a'").join(' ');
      await Process.start('osascript', ['-e', 'tell application "Terminal" to do script "$command"']);
    } else {
      await Process.start('x-terminal-emulator', ['-e', exe, ...args]);
    }
  }

  /// Opens a terminal in a folder.
  static Future<void> terminal(String dir) async {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', 'cmd'], workingDirectory: dir);
    } else if (Platform.isMacOS) {
      await Process.start('open', ['-a', 'Terminal', dir]);
    } else {
      for (final t in ['x-terminal-emulator', 'gnome-terminal', 'konsole', 'xterm']) {
        try {
          await Process.start(t, [], workingDirectory: dir);
          return;
        } catch (_) {}
      }
    }
  }
}
