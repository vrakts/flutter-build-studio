import '../models/build_target.dart';
import '../models/project_profile.dart';

/// Ready-made choices: one click sets platforms, mode and preparation. The
/// project's own details (flavor, defines, output folder...) stay.
enum Preset {
  quickApk({'apk'}),
  playStore({'appbundle'}),
  windowsZip({'windows'}),
  web({'web'}),
  everything({}),

  /// For apps that do not go to the Play Store.
  everythingNoAab({});

  const Preset(this._targets);
  final Set<String> _targets;

  /// The targets it would build here; empty when it does not apply.
  Set<String> targetsFor(HostOs host, Set<String> platformDirs) => {
    for (final t in BuildTarget.all)
      if ((_targets.isEmpty || _targets.contains(t.id)) &&
          !(this == everythingNoAab && t.id == 'appbundle') &&
          t.canBuildOn(host) &&
          platformDirs.contains(t.platformDir))
        t.id,
  };

  /// Without Android there is no AAB to leave out: the same as [everything].
  bool isOffered(HostOs host, Set<String> platformDirs) =>
      this != everythingNoAab || everything.targetsFor(host, platformDirs).contains('appbundle');

  void apply(ProjectProfile prof, HostOs host, Set<String> platformDirs) {
    prof
      ..targets = targetsFor(host, platformDirs)
      ..prep = {PrepStep.pubGet};
    prof.options.mode = BuildMode.release;
    if (this == quickApk) prof.options.splitPerAbi = false;
    if (this == windowsZip) prof.zipExport = true;
  }

  bool isActive(ProjectProfile prof, HostOs host, Set<String> platformDirs) {
    final targets = targetsFor(host, platformDirs);
    return targets.isNotEmpty &&
        prof.targets.length == targets.length &&
        prof.targets.containsAll(targets) &&
        prof.options.mode == BuildMode.release &&
        prof.prep.length == 1 &&
        prof.prep.contains(PrepStep.pubGet) &&
        !(this == quickApk && prof.options.splitPerAbi) &&
        !(this == windowsZip && !prof.zipExport);
  }
}
