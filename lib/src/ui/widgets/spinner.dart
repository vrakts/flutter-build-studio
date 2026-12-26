import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// "Working…" circle that turns in steps, twice a second.
///
/// The Material spinners draw the window 60 times a second. On a modest
/// computer that took 45% of the CPU for as long as a build ran, away from
/// the build itself.
class Spinner extends StatelessWidget {
  const Spinner({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SpinnerPainter(color ?? Theme.of(context).colorScheme.primary),
    ),
  );
}

/// One timer for all spinners, so that they share the same frame.
class _Steps extends ChangeNotifier {
  int value = 0;
  Timer? _timer;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(const Duration(milliseconds: 500), (_) {
      value++;
      notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

final _steps = _Steps();

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter(this.color) : super(repaint: _steps);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = math.max(1.6, size.width / 9);
    final area = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(area, paint..color = color.withValues(alpha: 0.25));
    canvas.drawArc(area, _steps.value % 8 * math.pi / 4, math.pi / 2, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}
