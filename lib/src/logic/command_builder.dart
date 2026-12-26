import '../models/build_target.dart';
import '../models/project_profile.dart';

/// Global flags put before every flutter sub-command.
const globalFlags = ['--no-color'];

/// Splits a command line into arguments, honouring single and double quotes.
List<String> splitArgs(String input) {
  final args = <String>[];
  final current = StringBuffer();
  String? quote;
  var hasToken = false;
  for (final ch in input.split('')) {
    if (quote != null) {
      if (ch == quote) {
        quote = null;
      } else {
        current.write(ch);
      }
    } else if (ch == '"' || ch == "'") {
      quote = ch;
      hasToken = true;
    } else if (ch.trim().isEmpty) {
      if (hasToken) {
        args.add(current.toString());
        current.clear();
        hasToken = false;
      }
    } else {
      current.write(ch);
      hasToken = true;
    }
  }
  if (hasToken) args.add(current.toString());
  return args;
}

/// Non-empty, non-comment lines of the dart-define box.
List<String> parseDefines(String text) => [
  for (final line in text.split(RegExp(r'\r?\n')))
    if (line.trim().isNotEmpty && !line.trim().startsWith('#')) line.trim(),
];

/// The arguments after `flutter` for one build target.
List<String> buildArgs(BuildTarget t, BuildOptions o) {
  final a = <String>[...globalFlags, ...t.command, o.mode.flag];
  final name = o.buildName.trim();
  final number = o.buildNumber.trim();
  if (name.isNotEmpty) a.add('--build-name=$name');
  if (number.isNotEmpty) a.add('--build-number=$number');
  if (o.obfuscate && t.supportsObfuscate && o.mode != BuildMode.debug) {
    final dir = o.splitDebugInfoDir.trim().isEmpty ? 'build/debug-info' : o.splitDebugInfoDir.trim();
    a
      ..add('--obfuscate')
      ..add('--split-debug-info=$dir/${t.id}');
  }
  for (final d in parseDefines(o.dartDefines)) {
    a.add('--dart-define=$d');
  }
  if (o.dartDefineFile.trim().isNotEmpty) {
    a.add('--dart-define-from-file=${o.dartDefineFile.trim()}');
  }
  if (o.flavor.trim().isNotEmpty && t.supportsFlavor) {
    a.add('--flavor=${o.flavor.trim()}');
  }
  if (o.targetFile.trim().isNotEmpty) a.add('--target=${o.targetFile.trim()}');
  if (t.id == 'apk' && o.splitPerAbi) a.add('--split-per-abi');
  if (t.id == 'web' && o.wasm) a.add('--wasm');
  if (t.id == 'web' && o.baseHref.trim().isNotEmpty) {
    a.add('--base-href=${o.baseHref.trim()}');
  }
  a.addAll(splitArgs(o.extraArgs));
  if (o.verbose) a.add('-v');
  return a;
}

/// The arguments after `flutter` for a preparation step.
List<String> prepArgs(PrepStep step) => [...globalFlags, ...step.args];

/// Arguments that add platform folders to an existing project.
List<String> addPlatformArgs(Iterable<String> platformDirs) => [
  ...globalFlags,
  'create',
  '--platforms=${platformDirs.join(',')}',
  '.',
];

/// A command as a user could paste it in a terminal.
String displayCommand(String exe, List<String> args) {
  String q(String s) => s.contains(' ') ? '"$s"' : s;
  final shown = args.where((a) => !globalFlags.contains(a));
  final base = exe.split(RegExp(r'[\\/]')).last.replaceAll(RegExp(r'\.(bat|exe)$'), '');
  return [q(base), ...shown.map(q)].join(' ');
}
