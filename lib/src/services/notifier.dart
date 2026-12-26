import 'dart:io';

import 'package:flutter/services.dart';

/// Desktop notifications. On Windows the runner shows them
/// (windows/runner/notifier.cpp).
class Notifier {
  static const _channel = MethodChannel('build_studio/notifier');

  static Future<void> show(String title, String body) async {
    try {
      if (Platform.isWindows) {
        await _channel.invokeMethod<void>('show', {'title': title, 'body': body});
      } else if (Platform.isMacOS) {
        String q(String s) => '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
        await Process.run('osascript', ['-e', 'display notification ${q(body)} with title ${q(title)}']);
      } else {
        await Process.run('notify-send', [title, body]);
      }
    } catch (_) {
      // A missing notification must never disturb a build.
    }
  }
}
