// Writes THIRD_PARTY_LICENSES.md: every package that ends up in the program,
// with its license, its site and the full text. Run it after the packages
// change: `dart run tool/licenses.dart`. A test fails when it is out of date.
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

const flutterPackages = {'flutter', 'flutter_localizations', 'flutter_web_plugins', 'sky_engine'};

typedef Package = ({String name, String version, String site, String license, String text});

String kind(String text) {
  if (text.contains('Mozilla Public License')) return 'MPL-2.0';
  if (text.contains('Redistribution and use')) {
    return text.contains('Neither the name') || text.contains('contributors may be used')
        ? 'BSD-3-Clause'
        : 'BSD-2-Clause';
  }
  if (text.contains('Permission is hereby granted')) return 'MIT';
  if (text.contains('Apache License')) return 'Apache-2.0';
  throw 'Unknown license:\n$text';
}

/// The packages below the dependencies of this project, without those that
/// are only for development.
List<Package> packages() {
  final file = File('.dart_tool/package_config.json');
  final config = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final roots = {
    for (final p in config['packages'] as List)
      p['name'] as String: Directory.fromUri(file.absolute.uri.resolve('${p['rootUri']}/')),
  };
  final seen = <String>{};
  void visit(YamlMap pubspec) {
    for (final name in (pubspec['dependencies'] as YamlMap? ?? YamlMap()).keys.cast<String>()) {
      final dir = roots[name];
      if (dir == null || !seen.add(name)) continue;
      visit(loadYaml(File.fromUri(dir.uri.resolve('pubspec.yaml')).readAsStringSync()) as YamlMap);
    }
  }

  visit(loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap);
  return [
    for (final name in seen.toList()..sort())
      if (!flutterPackages.contains(name))
        () {
          final dir = roots[name]!.uri;
          final pubspec = loadYaml(File.fromUri(dir.resolve('pubspec.yaml')).readAsStringSync()) as YamlMap;
          final files = Directory.fromUri(dir).listSync().whereType<File>().where(
            (f) => f.uri.pathSegments.last.toUpperCase().startsWith('LICENSE'),
          );
          // LICENSE first, then what it borrows (LICENSE-other).
          final texts = [
            for (final f in files.toList()..sort((a, b) => a.path.length.compareTo(b.path.length)))
              f.readAsStringSync().replaceAll('\r\n', '\n').trimRight(),
          ];
          return (
            name: name,
            version: '${pubspec['version']}',
            site: '${pubspec['repository'] ?? pubspec['homepage'] ?? 'https://pub.dev/packages/$name'}',
            license: kind(texts.first),
            text: texts.join('\n\n'),
          );
        }(),
  ];
}

const links = {
  'MIT': 'https://opensource.org/license/mit',
  'BSD-3-Clause': 'https://opensource.org/license/bsd-3-clause',
  'BSD-2-Clause': 'https://opensource.org/license/bsd-2-clause',
  'Apache-2.0': 'https://www.apache.org/licenses/LICENSE-2.0',
  'MPL-2.0': 'https://www.mozilla.org/MPL/2.0/',
};

String document() {
  final list = packages();
  final out = StringBuffer(File('tool/licenses_intro.md').readAsStringSync().replaceAll('\r\n', '\n'));
  out
    ..writeln('| Πακέτο | Έκδοση | Άδεια | Πηγαίος κώδικας |')
    ..writeln('|---|---|---|---|');
  for (final p in list) {
    out.writeln(
      '| [${p.name}](https://pub.dev/packages/${p.name}) | ${p.version} | '
      '[${p.license}](${links[p.license]}) | <${p.site}> |',
    );
  }
  out.writeln('\n## Πλήρη κείμενα (full license texts)');
  // Many packages share the same text.
  final texts = <String, List<Package>>{};
  for (final p in list) {
    (texts[p.text] ??= []).add(p);
  }
  texts.forEach((text, users) {
    out
      ..writeln('\n### ${users.map((p) => p.name).join(', ')}')
      ..writeln('\n${users.first.license}\n\n````text\n$text\n````');
  });
  return '$out';
}

void main() => File('THIRD_PARTY_LICENSES.md').writeAsStringSync(document());
