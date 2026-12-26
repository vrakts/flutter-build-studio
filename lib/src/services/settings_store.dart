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

  /// Set by [load] when settings.json could not be read: where the damaged
  /// file was kept.
  String? damagedCopy;

  /// Set by [load] when the settings came from the backup.
  bool fromBackup = false;

  Future<AppSettings> load() async {
    damagedCopy = null;
    fromBackup = false;
    final f = File(await path);
    try {
      if (await f.exists()) return await _read(f);
    } catch (_) {
      // Never lose the file: the next save would write over it.
      final stamp = DateTime.now().toIso8601String().substring(0, 19).replaceAll(':', '-');
      final copy = '${f.path}.damaged-$stamp';
      try {
        await f.copy(copy);
        damagedCopy = copy;
      } catch (_) {}
    }
    try {
      final backup = File('${f.path}.bak');
      if (await backup.exists()) {
        final s = await _read(backup);
        fromBackup = true;
        return s;
      }
    } catch (_) {}
    // A corrupt file must never stop the app from starting.
    return AppSettings();
  }

  Future<AppSettings> _read(File f) async =>
      AppSettings.fromJson((jsonDecode(await f.readAsString()) as Map).cast<String, dynamic>());

  Future<void> _last = Future.value();

  /// Writes atomically: a temp file, then a rename. The previous file stays
  /// as a backup. Saves run one after the other.
  Future<void> save(AppSettings s) {
    final text = const JsonEncoder.withIndent('  ').convert(s.toJson());
    final next = _last.then((_) => _write(text));
    _last = next.catchError((_) {});
    return next;
  }

  Future<void> _write(String text) async {
    final target = File(await path);
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(text, flush: true);
    if (await target.exists()) {
      // Keep only a readable file as backup.
      try {
        jsonDecode(await target.readAsString());
        await target.copy('${target.path}.bak');
      } catch (_) {}
    }
    await tmp.rename(target.path);
  }
}
