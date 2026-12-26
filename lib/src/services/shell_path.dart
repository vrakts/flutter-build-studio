import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Where programs are found. An app opened from Finder or a Linux menu does
/// not get the PATH that the user's terminal has, so flutter, git, CocoaPods
/// and others would seem to be missing. Windows has no such difference.
class ShellPath {
  static String? _path;

  /// The PATH for the programs this app starts; empty on Windows.
  static Map<String, String> get environment => {'PATH': ?_path};

  static List<String> get _folders =>
      (_path ?? Platform.environment['PATH'] ?? '').split(Platform.isWindows ? ';' : ':');

  /// Asks the user's shell for its PATH. Call it before starting programs.
  static Future<void> load({String? shell}) async {
    if (Platform.isWindows) return;
    shell ??= Platform.environment['SHELL'];
    var found = '';
    if (shell != null && shell.isNotEmpty) {
      try {
        // Login and interactive: people set PATH in .zprofile and in .zshrc.
        final proc = await Process.start(shell, ['-ilc', r'printf "\n__PATH__%s__END__\n" "$PATH"']);
        unawaited(proc.stdin.close().catchError((_) {}));
        unawaited(proc.stderr.drain<void>());
        final out = StringBuffer();
        final done = proc.stdout.transform(const Utf8Decoder(allowMalformed: true)).forEach(out.write);
        // A start-up file may wait for an answer that never comes.
        await done.timeout(const Duration(seconds: 5), onTimeout: () => proc.kill(ProcessSignal.sigkill));
        found = parse('$out');
      } catch (_) {}
    }
    _path = merge(found, Platform.environment['PATH'] ?? '', Platform.environment['HOME'] ?? '');
  }

  static String parse(String out) => RegExp('__PATH__(.*?)__END__').firstMatch(out)?.group(1) ?? '';

  static String merge(String shell, String own, String home) => {
    for (final x in [
      ...shell.split(':'),
      ...own.split(':'),
      '/opt/homebrew/bin',
      '/usr/local/bin',
      if (home.isNotEmpty) '$home/.local/bin',
      '/usr/bin',
      '/bin',
      '/usr/sbin',
      '/sbin',
    ])
      if (x.isNotEmpty) x,
  }.join(':');

  /// The full path of a program, or its bare name when it is not found.
  static String find(String name) {
    if (Platform.isWindows || name.contains('/')) return name;
    for (final dir in _folders) {
      final f = File(p.join(dir, name));
      if (dir.isNotEmpty && f.existsSync() && f.statSync().mode & 0x49 != 0) return f.path;
    }
    return name;
  }
}
