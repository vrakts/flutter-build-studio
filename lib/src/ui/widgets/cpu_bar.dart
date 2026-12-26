import 'package:material_ui/material_ui.dart';

import '../../models/app_settings.dart';
import '../../state/app_controller.dart';
import '../l10n_ext.dart';

/// CPU use of the app and its builds, with the limit next to it. Always in
/// the status bar.
class CpuBar extends StatelessWidget {
  const CpuBar({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final limit = c.settings.cpuLimit;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListenableBuilder(
          listenable: c.cpu,
          builder: (context, _) {
            final total = c.cpu.total.clamp(0, 100);
            final color = total > 85
                ? scheme.error
                : total > 50
                ? Colors.orange.shade700
                : Colors.green.shade600;
            return Tooltip(
              message: l.cpuTip(c.cpu.app.round(), c.cpu.builds.round()),
              child: Row(
                children: [
                  Icon(Icons.memory, size: 14, color: color),
                  const SizedBox(width: 4),
                  SizedBox(width: 62, child: Text(l.cpuUse(total.round()), style: style)),
                  SizedBox(
                    width: 48,
                    child: LinearProgressIndicator(
                      value: total / 100,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(3),
                      color: color,
                      backgroundColor: scheme.outlineVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (c.cpu.canLimit)
          Tooltip(
            message: l.cpuLimitTip,
            child: Row(
              children: [
                SizedBox(
                  width: 130,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                      tickMarkShape: SliderTickMarkShape.noTickMark,
                    ),
                    child: Slider(
                      min: AppSettings.minCpuLimit.toDouble(),
                      max: 100,
                      divisions: (100 - AppSettings.minCpuLimit) ~/ 5,
                      value: limit.toDouble(),
                      semanticFormatterCallback: (v) => l.cpuLimit(v.round()),
                      onChanged: (v) => c.setCpuLimit(v.round()),
                    ),
                  ),
                ),
                SizedBox(
                  width: 74,
                  child: Text(limit >= 100 ? l.cpuNoLimit : l.cpuLimit(limit), style: style),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
