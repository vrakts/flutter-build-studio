enum Bump { build, patch, minor, major }

final _version = RegExp(r'^(\d+)\.(\d+)\.(\d+)(-[\w.-]+)?(?:\+(\d+))?$');

/// The next version, or null if [version] is not like `1.2.3+4`. The build
/// number always grows: the stores refuse an upload that reuses one.
String? bumpVersion(String version, Bump bump) {
  final m = _version.firstMatch(version.trim());
  if (m == null) return null;
  var [major, minor, patch] = [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
  final pre = m.group(4);
  final build = int.parse(m.group(5) ?? '0') + 1;
  switch (bump) {
    case Bump.build:
      return '$major.$minor.$patch${pre ?? ''}+$build';
    case Bump.patch:
      if (pre == null) patch++; // 1.2.0-beta -> 1.2.0
    case Bump.minor:
      minor++;
      patch = 0;
    case Bump.major:
      major++;
      minor = patch = 0;
  }
  return '$major.$minor.$patch+$build';
}

/// Changes only the version in the text of a pubspec.yaml; comments, order
/// and line endings stay. Null if it has no `version:` line.
String? setPubspecVersion(String text, String version) {
  final line = RegExp(r'''^version:[ \t]*["']?[\w.+-]*["']?''', multiLine: true);
  if (!line.hasMatch(text)) return null;
  return text.replaceFirst(line, 'version: $version');
}
