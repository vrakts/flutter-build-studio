import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../logic/command_builder.dart';
import '../logic/validator.dart';
import '../models/build_target.dart';
import '../state/app_controller.dart';
import 'widgets/common.dart';
import 'l10n_ext.dart';

/// Checks the configuration, explains any problem, then starts the run.
Future<void> requestBuild(BuildContext context, AppController c, {bool cleanFirst = false}) async {
  if (c.isBusy) {
    toast(context, context.l.busyAlready);
    return;
  }
  await c.refreshProject(); // the files may have changed since the last look
  if (!context.mounted) return;
  final prof = c.profile;
  final t = triage(c.issues);
  if (t.blocking.isNotEmpty) {
    await showError(context, context.l.cannotStart, t.blocking.map((i) => '• ${i.message}').join('\n\n'));
    return;
  }
  if (prof == null) return;
  if (t.badTargets.isNotEmpty) {
    final remaining = prof.targets.difference(t.badTargets);
    final msgs = c.issues
        .where((i) => i.isError && i.targetId != null)
        .map((i) => '• ${i.message}')
        .join('\n\n');
    if (remaining.isEmpty && prof.prep.isEmpty) {
      await showError(context, context.l.noTargetBuildable, msgs);
      return;
    }
    final names = remaining.map((id) => BuildTarget.byId(id)!.label).join(', ');
    final go = await confirm(
      context,
      title: context.l.unavailableTargets,
      icon: Icons.warning_amber_rounded,
      message:
          '$msgs\n\n'
          '${remaining.isEmpty ? context.l.onlyPrepWillRun : context.l.continueOnlyWith(names)}',
      ok: context.l.continueWithout,
    );
    if (!go) return;
  }
  await c.startBuild(skipTargets: t.badTargets, cleanFirst: cleanFirst);
}

/// Shows the exact commands that a run would execute.
Future<void> showCommandPreview(BuildContext context, AppController c) async {
  final prof = c.profile;
  if (prof == null) return;
  final bad = triage(c.issues).badTargets;
  final steps = c.planSteps(prof, skipTargets: bad);
  final text = [
    'cd "${prof.path}"',
    for (final s in steps) displayCommand(c.flutterExe.isEmpty ? 'flutter' : c.flutterExe, s.args),
  ].join('\n');
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.code),
      title: Text(ctx.l.commandsTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: SelectableText(steps.isEmpty ? ctx.l.nothing : text, style: monoStyle(ctx)),
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.copy, size: 18),
          label: Text(ctx.l.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: text));
            Navigator.pop(ctx);
            toast(context, context.l.commandsCopied);
          },
        ),
        FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l.close)),
      ],
    ),
  );
}

Future<void> addProjectFlow(BuildContext context, AppController c) async {
  final dir = await pickDirectory(initial: c.profile?.path);
  if (dir == null || !context.mounted) return;
  final err = await c.addProject(dir);
  if (err != null && context.mounted) {
    await showError(context, context.l.invalidProject, err);
  }
}

Future<void> applyFixFlow(BuildContext context, AppController c, Fix fix) async {
  if (fix.kind == FixKind.addPlatform) {
    final ok = await confirm(
      context,
      title: context.l.addPlatformTitle,
      icon: Icons.add_box_outlined,
      message: context.l.addPlatformMessage(fix.value!),
      ok: context.l.add,
    );
    if (!ok) return;
  }
  await c.applyFix(fix, () => pickDirectory(), () => pickFlutterExe());
}
