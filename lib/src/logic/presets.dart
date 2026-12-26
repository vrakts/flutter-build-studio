import '../models/build_target.dart';
import '../models/project_profile.dart';

/// Ready-made choices: one click sets platforms, mode and preparation. The
/// project's own details (flavor, defines, output folder...) stay.
enum Preset {
  quickApk({'apk'}),
  playStore({'appbundle'}),
  windowsZip({'windows'}),
  web({'web'}),
  everything({});

  const Preset(this._targets);
  final Set<String> _targets;

  /// The targets it would build here; empty when it does not apply.
  Set<String> targetsFor(HostOs host, Set<String> platformDirs) => {
    for (final t in BuildTarget.all)
      if ((_targets.isEmpty || _targets.contains(t.id)) &&
          t.canBuildOn(host) &&
          platformDirs.contains(t.platformDir))
        t.id,
  };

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
