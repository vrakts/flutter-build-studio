import 'dart:io';

/// Opens folders and files with the desktop's file manager.
class SystemShell {
  /// Opens a folder, or shows a file selected in its folder.
  static Future<void> reveal(String path) async {
    final isFile = await FileSystemEntity.isFile(path);
    if (Platform.isWindows) {
      await Process.start('explorer.exe', isFile ? ['/select,', path] : [path]);
    } else if (Platform.isMacOS) {
      await Process.start('open', isFile ? ['-R', path] : [path]);
    } else {
      await Process.start('xdg-open', [isFile ? File(path).parent.path : path]);
    }
  }

  /// Opens a file with its default program.
  static Future<void> open(String path) async {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', path]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [path]);
    } else {
      await Process.start('xdg-open', [path]);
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
