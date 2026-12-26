import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../logic/artifacts.dart';
import '../../logic/signing.dart';
import '../../models/build_target.dart';
import '../../services/exporter.dart';
import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import 'common.dart';
import '../install_flow.dart';
import 'console.dart';
import 'error_card.dart';
import 'platform_grid.dart';
import '../l10n_ext.dart';

/// Right column of the build page: progress, steps, results and console.
class RunPanel extends StatefulWidget {
  const RunPanel({super.key, required this.c});
  final AppController c;

  @override
  State<RunPanel> createState() => _RunPanelState();
}

class _RunPanelState extends State<RunPanel> {
  int? stepFilter;
  Timer? ticker;

  @override
  void initState() {
    super.initState();
    // Refresh the elapsed time while running.
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.c.isRunning && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    if (stepFilter != null && stepFilter! >= c.steps.length) stepFilter = null;
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // In a low window the results scroll, so the console keeps its room.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: (box.maxHeight - 170).clamp(100, double.infinity)),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    c: c,
                    selected: stepFilter,
                    onStep: (i) => setState(() => stepFilter = stepFilter == i ? null : i),
                  ),
                  if (c.error != null && c.errorStep < c.steps.length && c.runState == RunState.failed) ...[
                    const SizedBox(height: 12),
                    ErrorCard(c: c, onShowStep: (i) => setState(() => stepFilter = i)),
                  ],
                  if (c.artifacts.isNotEmpty && !c.isRunning) ...[const SizedBox(height: 12), _Results(c: c)],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Console(
              c: c,
              stepFilter: stepFilter,
              onClearStep: () => setState(() => stepFilter = null),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.c, required this.selected, required this.onStep});
  final AppController c;
  final int? selected;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final elapsed = c.runStarted == null ? null : (c.runDuration ?? DateTime.now().difference(c.runStarted!));
    final (icon, color, label) = switch (c.runState) {
      RunState.idle => (Icons.hourglass_empty, scheme.onSurfaceVariant, context.l.stateIdle),
      RunState.running => (Icons.autorenew, scheme.primary, context.l.stateRunning),
      RunState.succeeded => (Icons.check_circle, Colors.green.shade600, context.l.stateSucceeded),
      RunState.failed => (Icons.cancel, scheme.error, context.l.stateFailed),
      RunState.cancelled => (Icons.stop_circle, Colors.orange.shade700, context.l.stateCancelled),
    };
    final running = c.currentStep >= 0 ? c.steps[c.currentStep] : null;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (c.isRunning)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
                  )
                else
                  Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.steps.isEmpty ? context.l.nothingRunYet : c.runTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        c.steps.isEmpty
                            ? context.l.pickAndPressBuild
                            : running != null
                            ? context.l.stepOf(c.currentStep + 1, c.steps.length, running.title)
                            : '$label · ${c.runMode.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                if (elapsed != null)
                  Pill(formatDuration(elapsed, context.l), icon: Icons.timer_outlined, color: color),
              ],
            ),
            if (c.steps.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: c.isRunning ? (c.progress == 0 ? null : c.progress) : 1,
                  minHeight: 6,
                  color: color,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < c.steps.length; i++) ...[
                      if (i > 0) Icon(Icons.chevron_right, size: 16, color: scheme.outline),
                      _StepChip(step: c.steps[i], selected: selected == i, onTap: () => onStep(i)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.step, required this.selected, required this.onTap});
  final PipelineStep step;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (step.status) {
      StepStatus.pending => (Icons.radio_button_unchecked, scheme.outline),
      StepStatus.running => (Icons.more_horiz, scheme.primary),
      StepStatus.success => (Icons.check_circle, Colors.green.shade600),
      StepStatus.failed => (Icons.cancel, scheme.error),
      StepStatus.skipped => (Icons.remove_circle_outline, scheme.outline),
      StepStatus.cancelled => (Icons.stop_circle_outlined, Colors.orange.shade700),
    };
    final dur =
        step.duration ??
        (step.started != null && step.status == StepStatus.running
            ? DateTime.now().difference(step.started!)
            : null);
    return Tooltip(
      message:
          '${context.l.stepFilterTip}'
          '${step.exitCode != null && step.exitCode != 0 ? '\n${context.l.exitCode(step.exitCode!)}' : ''}',
      waitDuration: const Duration(milliseconds: 500),
      child: Material(
        color: selected ? scheme.secondaryContainer : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (step.status == StepStatus.running)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: color),
                  )
                else
                  Icon(step.targetId != null ? targetIcon(step.targetId!) : icon, size: 15, color: color),
                const SizedBox(width: 6),
                Text(step.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                if (dur != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    formatDuration(dur, context.l),
                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final byPath = {for (final e in c.exported) e.source.path: e};
    final total = c.artifacts.fold<int>(0, (s, a) => s + (byPath[a.path]?.sizeBytes ?? a.sizeBytes));
    final dest = c.exportDest;
    return SectionCard(
      title: l.results,
      subtitle: '${l.filesCount(c.artifacts.length)} · ${formatBytes(total)}',
      icon: Icons.inventory_2_outlined,
      trailing: FilledButton.tonalIcon(
        onPressed: c.isLocked ? null : c.exportNow,
        icon: c.exporting
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.drive_file_move_outline, size: 18),
        label: Text(c.exported.isEmpty ? l.collectNow : l.collectAgain),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.artifacts.any((a) => !a.symbols && (a.targetId == 'apk' || a.targetId == 'windows')))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (c.artifacts.any((a) => a.targetId == 'apk' && !a.symbols))
                    FilledButton.icon(
                      onPressed: c.isLocked ? null : () => installFlow(context, c),
                      icon: const Icon(Icons.install_mobile, size: 18),
                      label: Text(l.installOnPhone),
                    ),
                  if (Platform.isWindows && c.artifacts.any((a) => a.targetId == 'windows' && !a.symbols))
                    FilledButton.icon(
                      onPressed: c.isLocked ? null : () => runWindowsBuild(context, c),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(l.runApp),
                    ),
                ],
              ),
            ),
          // Where the copies are.
          Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
            decoration: BoxDecoration(
              color: (dest != null ? Colors.green.shade600 : scheme.primary).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  dest != null ? Icons.check_circle_outline : Icons.info_outline,
                  size: 18,
                  color: dest != null ? Colors.green.shade600 : scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: dest != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.outputFolderLabel,
                              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                            ),
                            SelectableText(dest, style: monoStyle(context, size: 12)),
                          ],
                        )
                      : Text(
                          c.exporting ? (c.exportMessage ?? '') : l.notCollectedYet,
                          style: TextStyle(fontSize: 12.5, color: scheme.onSurface),
                        ),
                ),
                if (dest != null)
                  TextButton.icon(
                    onPressed: () => SystemShell.reveal(dest),
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(l.openFolder),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 230),
            child: ListView(
              shrinkWrap: true,
              children: [for (final a in c.artifacts) _ArtifactRow(c: c, artifact: a, copy: byPath[a.path])],
            ),
          ),
          if (c.exportMessage != null && dest == null && !c.exporting)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(c.exportMessage!, style: TextStyle(fontSize: 12, color: scheme.error)),
            ),
        ],
      ),
    );
  }
}

/// One platform's result: where it is (the collected copy if there is one,
/// otherwise the project's build folder) with buttons to reach it.
class _ArtifactRow extends StatelessWidget {
  const _ArtifactRow({required this.c, required this.artifact, required this.copy});
  final AppController c;
  final Artifact artifact;
  final ExportedItem? copy;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final target = BuildTarget.byId(artifact.targetId);
    final path = copy?.path ?? artifact.path;
    final isDir = copy?.isDirectory ?? artifact.isDirectory;
    final size = copy?.sizeBytes ?? artifact.sizeBytes;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(targetIcon(artifact.targetId), color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      target?.label ?? artifact.targetId,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Pill(formatBytes(size)),
                    if (c.signing[artifact.path] == SigningKey.debug)
                      Pill(
                        l.debugKeyPill,
                        icon: Icons.key_off_outlined,
                        color: Colors.orange.shade700,
                        tooltip: l.debugKeyPillTip,
                      ),
                    if (copy == null) Pill(l.inBuildFolder, color: Colors.orange.shade700),
                  ],
                ),
                const SizedBox(height: 2),
                Text(p.basename(path), style: const TextStyle(fontWeight: FontWeight.w500)),
                Tooltip(
                  message: path,
                  child: Text(
                    p.dirname(path),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(context, size: 11, color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.showInFolder,
            icon: const Icon(Icons.folder_open, size: 20),
            onPressed: () => SystemShell.reveal(path),
          ),
          IconButton(
            tooltip: l.copyPath,
            icon: const Icon(Icons.content_copy, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: path));
              toast(context, l.pathCopied);
            },
          ),
          if (!isDir)
            IconButton(
              tooltip: l.open,
              icon: const Icon(Icons.open_in_new, size: 18),
              onPressed: () => SystemShell.open(path),
            ),
        ],
      ),
    );
  }
}
