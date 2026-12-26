import 'dart:convert';
import 'dart:io';

import '../models/build_target.dart';
import 'android_device.dart' show compareVersions;

/// The newest version on [channel] in Flutter's public release list, if it
/// is newer than [installed].
String? newerRelease(Map<String, dynamic> list, String channel, String installed) {
  final hash = (list['current_release'] as Map?)?[channel];
  for (final r in (list['releases'] as List? ?? const [])) {
    if (r is Map && r['hash'] == hash && r['channel'] == channel) {
      final version = '${r['version']}'.replaceFirst(RegExp('^v'), '');
      return compareVersions(version, installed) > 0 ? version : null;
    }
  }
  return null;
}

/// Downloads the list. Throws when offline.
Future<Map<String, dynamic>> fetchReleases(HostOs host) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(
      Uri.https('storage.googleapis.com', '/flutter_infra_release/releases/releases_${host.name}.json'),
    );
    final res = await req.close();
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
    final text = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 30));
    return jsonDecode(text) as Map<String, dynamic>;
  } finally {
    client.close(force: true);
  }
}
