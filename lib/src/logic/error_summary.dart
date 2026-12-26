import 'log_classifier.dart';

/// What the app can do about a known problem, beyond trying again.
enum ErrorFix { none, cleanAndRetry, developerSettings, acceptLicenses, doctor }

enum ErrorKind {
  fileLocked,
  developerMode(ErrorFix.developerSettings),
  androidLicenses(ErrorFix.acceptLicenses),
  noAndroidSdk(ErrorFix.doctor),
  noVisualStudio(ErrorFix.doctor),
  javaVersion(ErrorFix.doctor),
  keystore,
  minSdk,
  compileSdk,
  outOfMemory,
  diskFull,
  movedProject(ErrorFix.cleanAndRetry),
  localChanges,
  dartCode,
  packages,
  network,
  tests,
  analyzer,
  unknown;

  const ErrorKind([this.fix = ErrorFix.none]);
  final ErrorFix fix;
}

class BuildError {
  const BuildError(this.kind, this.details);
  final ErrorKind kind;

  /// The few lines of output that say what happened.
  final List<String> details;
}

RegExp _r(String s) => RegExp(s, caseSensitive: false);

/// Most telling first: a full disk also makes the compiler complain.
final _known = <(ErrorKind, RegExp)>[
  (ErrorKind.diskFull, _r(r'no space left on device|not enough space on the disk')),
  (ErrorKind.outOfMemory, _r(r'OutOfMemoryError|java heap space|paging file is too small|out of heap space')),
  (ErrorKind.developerMode, _r(r'requires symlink support|enable developer mode')),
  (ErrorKind.androidLicenses, _r(r'licen[cs]es? have not been accepted|not accepted the license')),
  (ErrorKind.noAndroidSdk, _r(r'no android sdk found|unable to locate android sdk|sdk location not found')),
  (ErrorKind.noVisualStudio, _r(r'unable to find suitable visual studio|visual studio not installed')),
  (
    ErrorKind.javaVersion,
    _r(
      r'unsupported class file major version|incompatible with the java version|requires at least jvm|requires java \d+',
    ),
  ),
  (
    ErrorKind.keystore,
    _r(
      r"keystore file .* not found|keystore was tampered|keystore password was incorrect|failed to read key|validatesigning\w*' (failed|\()",
    ),
  ),
  (ErrorKind.minSdk, _r(r'minsdk(version)? \S+ cannot be smaller')),
  (
    ErrorKind.compileSdk,
    _r(r'compile against version \d+|requires android sdk version \d+|increase compilesdk'),
  ),
  (
    ErrorKind.movedProject,
    _r(r'CMakeCache\.txt directory .* is different|does not match the source .* used to generate'),
  ),
  (ErrorKind.localChanges, _r(r'flutter checkout has local changes')),
  (
    ErrorKind.fileLocked,
    _r(
      r'LNK1168|LNK1104|being used by another process|unable to delete (directory|file)|errno = 32\b|MSB3021|MSB3027',
    ),
  ),
  (ErrorKind.dartCode, _r(r'\.dart:\d+:\d+: error:|\.dart\(\d+,\d+\): error')),
  (ErrorKind.packages, _r(r'version solving failed|could not find package|because .* depends on')),
  (
    ErrorKind.network,
    _r(
      r'failed host lookup|could not resolve host|could not (get|head) .https?:|connection (timed out|refused|reset)|SocketException|unknownhostexception',
    ),
  ),
  (ErrorKind.tests, _r(r'some tests failed')),
  (ErrorKind.analyzer, _r(r'^\s*\d+ issues? found')),
];

/// Finds the real cause in the output of a failed step.
BuildError summarizeError(List<String> lines) {
  List<String> tidy(Iterable<String> l) => {
    for (final x in l)
      if (x.trim().isNotEmpty) x.trim().length > 300 ? '${x.trim().substring(0, 300)}…' : x.trim(),
  }.take(3).toList();

  for (final (kind, pattern) in _known) {
    final hits = tidy(lines.where(pattern.hasMatch));
    if (hits.isNotEmpty) return BuildError(kind, hits);
  }
  // Gradle says it in its own paragraph.
  final wrong = lines.lastIndexWhere((l) => l.contains('What went wrong:'));
  if (wrong >= 0) {
    final block = tidy(lines.skip(wrong + 1).takeWhile((l) => !l.startsWith('* ')));
    if (block.isNotEmpty) return BuildError(ErrorKind.unknown, block);
  }
  final errors = tidy(lines.where((l) => classifyLine(l) == LogLevel.error));
  if (errors.isNotEmpty) return BuildError(ErrorKind.unknown, errors);
  final filled = lines.where((l) => l.trim().isNotEmpty).toList();
  return BuildError(ErrorKind.unknown, tidy(filled.skip(filled.length > 3 ? filled.length - 3 : 0)));
}
