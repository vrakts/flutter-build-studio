import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

/// The key that signed an .apk or .aab. Android's debug key is made on each
/// computer, so Google Play refuses it and an app signed with another key
/// cannot be updated with it.
enum SigningKey { debug, release, none }

/// The owner's name in every debug certificate.
final _debugOwner = ascii.encode('Android Debug');

bool _contains(Uint8List data, List<int> part) {
  outer:
  for (var i = 0; i <= data.length - part.length; i++) {
    for (var j = 0; j < part.length; j++) {
      if (data[i + j] != part[j]) continue outer;
    }
    return true;
  }
  return false;
}

Future<SigningKey> signingKeyOf(String path) => Isolate.run(() => _signingKey(path));

SigningKey _signingKey(String path) {
  final block = _apkSigningBlock(path);
  if (block != null) return _contains(block, _debugOwner) ? SigningKey.debug : SigningKey.release;
  // Bundles and old APKs: a certificate inside META-INF.
  final input = InputFileStream(path);
  try {
    var signed = false;
    for (final f in ZipDecoder().decodeStream(input)) {
      if (!RegExp(r'^META-INF/[^/]+\.(RSA|DSA|EC)$', caseSensitive: false).hasMatch(f.name)) continue;
      signed = true;
      if (_contains(f.readBytes() ?? Uint8List(0), _debugOwner)) return SigningKey.debug;
    }
    return signed ? SigningKey.release : SigningKey.none;
  } finally {
    input.closeSync();
  }
}

/// The "APK Signing Block" (signature scheme v2+), just before the zip's
/// central directory.
Uint8List? _apkSigningBlock(String path) {
  final f = File(path).openSync();
  try {
    final length = f.lengthSync();
    final tailSize = length < 65557 ? length : 65557; // end record + longest comment
    f.setPositionSync(length - tailSize);
    final tail = f.readSync(tailSize);
    var end = tail.length - 22;
    while (end >= 0 &&
        !(tail[end] == 0x50 && tail[end + 1] == 0x4b && tail[end + 2] == 5 && tail[end + 3] == 6)) {
      end--;
    }
    if (end < 0) return null;
    final directory = ByteData.sublistView(tail).getUint32(end + 16, Endian.little);
    if (directory < 32 || directory > length) return null;
    f.setPositionSync(directory - 24);
    final footer = f.readSync(24);
    if (latin1.decode(footer.sublist(8)) != 'APK Sig Block 42') return null;
    final size = ByteData.sublistView(footer).getUint64(0, Endian.little);
    if (size < 24 || size > directory - 8) return null;
    f.setPositionSync(directory - size);
    return f.readSync(size - 24);
  } finally {
    f.closeSync();
  }
}

/// Whether the release build type in an app's build.gradle(.kts) signs with
/// the debug key, as `flutter create` sets it up.
bool releaseUsesDebugKey(String gradle) {
  final code = gradle
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
      .replaceAll(RegExp(r'(^|\s)//.*'), '');
  final debugKey = RegExp(
    r'''signingConfig\s*=?\s*signingConfigs\s*(\.\s*debug\b|\.\s*getByName\(\s*["']debug["']\s*\)|\[\s*["']debug["']\s*\])''',
  );
  for (final m in RegExp(r'''\brelease\b["']?\s*\)?\s*\{''').allMatches(code)) {
    var depth = 1;
    var i = m.end;
    while (i < code.length && depth > 0) {
      if (code[i] == '{') depth++;
      if (code[i] == '}') depth--;
      i++;
    }
    if (debugKey.hasMatch(code.substring(m.end, i))) return true;
  }
  return false;
}
