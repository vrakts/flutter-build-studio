import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../logic/artifacts.dart' show formatDuration;
import '../../models/app_settings.dart';
import '../../models/build_target.dart';
import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import '../widgets/common.dart';
import '../widgets/platform_grid.dart';
import '../l10n_ext.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.c});
  final AppController c;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  bool onlyCurrent = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = c.settings.history;
    final list = onlyCurrent && c.profile != null
        ? all.where((h) => h.projectPath == c.profile!.path).toList()
        : all;
    final ok = list.where((h) => h.success).length;
    final finished = list.where((h) => !h.cancelled).length;
    final avg = list.isEmpty
        ? Duration.zero
        : Duration(milliseconds: list.fold<int>(0, (s, h) => s + h.duration.inMilliseconds) ~/ list.length);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Stat(label: context.l.runs, value: '${list.length}', icon: Icons.history),
                  _Stat(
                    label: context.l.successRate,
                    value: finished == 0 ? '—' : '${(ok * 100 / finished).round()}%',
                    icon: Icons.check_circle_outline,
                  ),
                  _Stat(
                    label: context.l.avgDuration,
                    value: list.isEmpty ? '—' : formatDuration(avg, context.l),
                    icon: Icons.timer_outlined,
                  ),
                  FilterChip(
                    label: Text(context.l.onlyCurrent),
                    selected: onlyCurrent,
                    onSelected: (v) => setState(() => onlyCurrent = v),
                  ),
                  TextButton.icon(
                    onPressed: all.isEmpty
                        ? null
                        : () async {
                            if (await confirm(
                              context,
                              title: context.l.clearHistory,
                              message: context.l.clearHistoryMsg(all.length),
                              ok: context.l.delete,
                              destructive: true,
                              icon: Icons.delete_outline,
                            )) {
                              c.clearHistory();
                            }
                          },
                    icon: const Icon(Icons.delete_outline),
                    label: Text(context.l.clear),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(context.l.noRunsYet, style: TextStyle(color: scheme.onSurfaceVariant)),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => _Entry(c: c, h: list[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text(label, style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.c, required this.h});
  final AppController c;
  final HistoryEntry h;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = h.cancelled
        ? (Icons.stop_circle, Colors.orange.shade700)
        : h.success
        ? (Icons.check_circle, Colors.green.shade600)
        : (Icons.cancel, scheme.error);
    final t = h.time;
    final date =
        '${t.day}/${t.month}/${t.year} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    // Prefer the collected copies; fall back to the build folder.
    final existing = [
      for (final a in [...h.exported, ...h.artifacts])
        if (FileSystemEntity.typeSync(a) != FileSystemEntityType.notFound) a,
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: h.projectName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (h.version.isNotEmpty)
                          TextSpan(
                            text: '  v${h.version}',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Pill(BuildMode.parse(h.mode).label, icon: Icons.tune),
                      for (final id in h.targets)
                        Pill(
                          BuildTarget.byId(id)?.label ?? id,
                          icon: targetIcon(id),
                          color: h.failedSteps.any((f) => f.endsWith(BuildTarget.byId(id)?.label ?? id))
                              ? scheme.error
                              : scheme.primary,
                        ),
                      if (h.targets.isEmpty) Pill(h.prep.join(', ')),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$date · ${formatDuration(h.duration, context.l)}'
                    '${h.failedSteps.isNotEmpty ? ' · ${context.l.failedSteps(h.failedSteps.join(', '))}' : ''}',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (existing.isNotEmpty)
              IconButton(
                tooltip: context.l.showResult,
                icon: const Icon(Icons.folder_open_outlined),
                onPressed: () => SystemShell.reveal(existing.first),
              ),
            IconButton(
              tooltip: context.l.restoreSettings,
              icon: const Icon(Icons.replay),
              onPressed: c.isBusy
                  ? null
                  : () async {
                      await c.restoreFromHistory(h);
                      c.page.value = 0;
                    },
            ),
          ],
        ),
      ),
    );
  }
}
