import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';

/// Reads and writes the settings JSON in the app-support folder.
class SettingsStore {
  SettingsStore([this._dirOverride]);

  final String? _dirOverride;
  String? _path;

  Future<String> get path async {
    if (_path != null) return _path!;
    final dir = _dirOverride ?? (await getApplicationSupportDirectory()).path;
    return _path = p.join(dir, 'settings.json');
  }

  Future<AppSettings> load() async {
    try {
      final f = File(await path);
      if (!await f.exists()) return AppSettings();
      final json = jsonDecode(await f.readAsString());
      return AppSettings.fromJson((json as Map).cast<String, dynamic>());
    } catch (_) {
      // A corrupt file must never stop the app from starting.
      return AppSettings();
    }
  }

  /// Writes atomically: a temp file, then a rename.
  Future<void> save(AppSettings s) async {
    final target = File(await path);
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(const JsonEncoder.withIndent('  ').convert(s.toJson()), flush: true);
    await tmp.rename(target.path);
  }
}
