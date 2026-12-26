import '../../l10n/app_localizations.dart';
import '../models/build_target.dart';
import '../models/project_profile.dart';
import 'command_builder.dart';
import 'project_info.dart';

enum Severity { error, warning, info }

enum FixKind { pickSdk, pickProject, addPlatform, deselectTarget }

class Fix {
  const Fix(this.kind, this.label, {this.value});
  final FixKind kind;
  final String label;

  /// Platform folder for [FixKind.addPlatform], target id for
  /// [FixKind.deselectTarget].
  final String? value;
}

class Issue {
  const Issue(this.severity, this.message, {this.targetId, this.fixes = const []});
  final Severity severity;
  final String message;

  /// Set when the problem concerns only one build target, so the run can
  /// go on without it.
  final String? targetId;
  final List<Fix> fixes;

  bool get isError => severity == Severity.error;

  @override
  String toString() => '${severity.name}: $message';
}

/// Checks a configuration before running. Pure: the file system is reached
/// only through [fileExists], with paths relative to the project.
List<Issue> validate({
  required AppLocalizations l,
  required ProjectInfo? project,
  required ProjectProfile profile,
  required HostOs host,
  required bool sdkFound,
  required bool Function(String relativePath) fileExists,
}) {
  final issues = <Issue>[];
  if (!sdkFound) {
    issues.add(Issue(Severity.error, l.errNoSdk, fixes: [Fix(FixKind.pickSdk, l.fixPickSdk)]));
  }

  if (project == null) {
    issues.add(Issue(Severity.error, l.errNoProject, fixes: [Fix(FixKind.pickProject, l.fixAddProject)]));
    return issues;
  }
  if (!project.hasPubspec) {
    issues.add(Issue(Severity.error, l.errNoPubspec));
    return issues;
  }
  if (project.pubspecError != null) {
    issues.add(Issue(Severity.error, l.errBadPubspec(project.pubspecError!)));
    return issues;
  }
  if (!project.isFlutter) {
    issues.add(Issue(Severity.error, l.errNotFlutter));
    return issues;
  }

  final targets = [
    for (final t in BuildTarget.all)
      if (profile.targets.contains(t.id)) t,
  ];
  if (targets.isEmpty && profile.prep.isEmpty) {
    issues.add(Issue(Severity.error, l.errNothingSelected));
  }

  final o = profile.options;
  final missingDirs = <String>{};
  for (final t in targets) {
    final remove = Fix(FixKind.deselectTarget, l.fixRemove, value: t.id);
    if (!t.canBuildOn(host)) {
      final where = t.hosts.map((h) => h.label).join(', ');
      issues.add(
        Issue(Severity.error, l.errWrongHost(t.label, host.label, where), targetId: t.id, fixes: [remove]),
      );
      continue;
    }
    if (!project.platformDirs.contains(t.platformDir)) {
      final first = missingDirs.add(t.platformDir);
      issues.add(
        Issue(
          Severity.error,
          l.errMissingDir(t.label, t.platformDir),
          targetId: t.id,
          fixes: [
            if (first) Fix(FixKind.addPlatform, l.fixAddPlatform(t.platformDir), value: t.platformDir),
            remove,
          ],
        ),
      );
      continue;
    }
    if (!t.modes.contains(o.mode)) {
      final modes = t.modes.map((m) => m.label).join(', ');
      issues.add(
        Issue(
          Severity.error,
          l.errModeUnsupported(t.label, o.mode.label, modes),
          targetId: t.id,
          fixes: [remove],
        ),
      );
    }
  }

  // Signing.
  if (project.releaseDebugKey && o.mode == BuildMode.release && project.platformDirs.contains('android')) {
    if (profile.targets.contains('appbundle')) {
      issues.add(Issue(Severity.warning, l.warnDebugKeyAab));
    }
    if (profile.targets.contains('apk')) {
      issues.add(Issue(Severity.info, l.warnDebugKeyApk));
    }
  }

  // Build name / number.
  final name = o.buildName.trim();
  final number = o.buildNumber.trim();
  if (number.isNotEmpty && int.tryParse(number) == null) {
    issues.add(Issue(Severity.error, l.errBuildNumber(number)));
  }
  if (name.isNotEmpty && !RegExp(r'^\d+\.\d+\.\d+([-+.][\w.]+)?$').hasMatch(name)) {
    issues.add(Issue(Severity.warning, l.warnBuildName(name)));
  }

  // Advanced options.
  if (o.obfuscate && targets.isNotEmpty) {
    if (o.mode == BuildMode.debug) {
      issues.add(Issue(Severity.warning, l.warnObfuscateDebug));
    } else if (targets.every((t) => !t.supportsObfuscate)) {
      issues.add(Issue(Severity.info, l.infoObfuscateWeb));
    }
  }
  for (final d in parseDefines(o.dartDefines)) {
    if (!d.contains('=') || d.startsWith('=')) {
      issues.add(Issue(Severity.error, l.errDefine(d)));
    }
  }
  final defFile = o.dartDefineFile.trim();
  if (defFile.isNotEmpty && !fileExists(defFile)) {
    issues.add(Issue(Severity.error, l.errDefineFile(defFile)));
  }
  final entry = o.targetFile.trim();
  if (entry.isNotEmpty && !fileExists(entry)) {
    issues.add(Issue(Severity.error, l.errEntryFile(entry)));
  }
  if (o.flavor.trim().isNotEmpty && targets.isNotEmpty && targets.every((t) => !t.supportsFlavor)) {
    issues.add(Issue(Severity.info, l.infoFlavor));
  }
  if (o.splitPerAbi && !profile.targets.contains('apk')) {
    issues.add(Issue(Severity.info, l.infoSplitPerAbi));
  }
  if ((o.wasm || o.baseHref.trim().isNotEmpty) && !profile.targets.contains('web')) {
    issues.add(Issue(Severity.info, l.infoWebOptions));
  }
  final href = o.baseHref.trim();
  if (href.isNotEmpty && !(href.startsWith('/') && href.endsWith('/'))) {
    issues.add(Issue(Severity.error, l.errBaseHref));
  }
  if (profile.prep.contains(PrepStep.clean) && targets.isEmpty) {
    issues.add(Issue(Severity.info, l.infoCleanOnly));
  }
  return issues;
}

/// Splits issues into those that block the whole run and those that only
/// rule out some targets.
({List<Issue> blocking, Set<String> badTargets}) triage(List<Issue> issues) {
  final blocking = <Issue>[];
  final bad = <String>{};
  for (final i in issues.where((i) => i.isError)) {
    if (i.targetId != null) {
      bad.add(i.targetId!);
    } else {
      blocking.add(i);
    }
  }
  return (blocking: blocking, badTargets: bad);
}
