import 'dart:async';

import 'package:material_ui/material_ui.dart' show ChangeNotifier;

import '../logic/log_classifier.dart';

class LogLine {
  const LogLine(this.text, this.level, this.step, [this.run = 0]);
  final String text;
  final LogLevel level;

  /// Index of the pipeline step that printed it, or -1.
  final int step;

  /// The run it belongs to; step numbers repeat in every run.
  final int run;
}

/// Console lines. Notifies at most every 80 ms so a chatty build does not
/// rebuild the UI thousands of times a second.
class LogStore extends ChangeNotifier {
  static const maxLines = 60000;

  final List<LogLine> lines = [];
  Timer? _pending;
  int _revision = 0;
  int _run = 0;

  int get run => _run;
  void beginRun() => _run++;

  /// Changes whenever the lines change; lets views cache filtered lists.
  int get revision => _revision;

  void add(String text, {LogLevel? level, int step = -1}) {
    lines.add(LogLine(text, level ?? classifyLine(text), step, _run));
    if (lines.length > maxLines) lines.removeRange(0, lines.length - maxLines);
    _revision++;
    if (_disposed) return;
    _pending ??= Timer(const Duration(milliseconds: 200), () {
      _pending = null;
      notifyListeners();
    });
  }

  void clear() {
    lines.clear();
    _revision++;
    notifyListeners();
  }

  String asText({bool Function(LogLine)? where}) =>
      lines.where(where ?? (_) => true).map((l) => l.text).join('\n');

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _pending?.cancel();
    super.dispose();
  }
}
