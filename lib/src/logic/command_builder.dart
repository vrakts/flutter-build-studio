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

/// Folder for the debug symbols of obfuscated builds.
String symbolsDir(BuildOptions o) =>
    o.splitDebugInfoDir.trim().isEmpty ? 'build/debug-info' : o.splitDebugInfoDir.trim();

/// The arguments after `flutter` for one build target.
List<String> buildArgs(BuildTarget t, BuildOptions o) {
  final a = <String>[...globalFlags, ...t.command, o.mode.flag];
  final name = o.buildName.trim();
  final number = o.buildNumber.trim();
  if (name.isNotEmpty) a.add('--build-name=$name');
  if (number.isNotEmpty) a.add('--build-number=$number');
  if (o.obfuscate && t.supportsObfuscate && o.mode != BuildMode.debug) {
    final dir = symbolsDir(o);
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

const hiddenValue = '•••';
final _define = RegExp(r'^(--dart-define=[^=]*=)(.+)$', dotAll: true);

/// The dart-define values in a command. They are often API keys.
Set<String> defineValues(List<String> args) => {
  for (final a in args)
    if (_define.firstMatch(a) case final m?) m.group(2)!,
};

/// Hides [values] in a line of output. Short ones ("true", "1") are not
/// secrets and hiding them would garble the text.
String hideValues(String line, Set<String> values) {
  for (final v in values) {
    if (v.length >= 8) line = line.replaceAll(v, hiddenValue);
  }
  return line;
}

/// A command as a user could paste it in a terminal. With [hideDefines]
/// the dart-define values are left out, for logs.
String displayCommand(String exe, List<String> args, {bool hideDefines = false}) {
  String q(String s) => RegExp(r'[\s&|<>^();]').hasMatch(s) ? '"$s"' : s;
  final shown = args
      .where((a) => !globalFlags.contains(a))
      .map((a) => hideDefines ? a.replaceFirstMapped(_define, (m) => '${m.group(1)}$hiddenValue') : a);
  final base = exe.split(RegExp(r'[\\/]')).last.replaceAll(RegExp(r'\.(bat|exe)$'), '');
  return [q(base), ...shown.map(q)].join(' ');
}
