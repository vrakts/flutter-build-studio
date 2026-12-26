import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../logic/upgrade_error.dart';
import '../services/sdk_repo.dart';
import '../services/system_shell.dart';
import '../state/app_controller.dart';
import '../state/flutter_upgrade.dart';
import 'l10n_ext.dart';
import 'widgets/common.dart';
import 'widgets/spinner.dart';

/// Updates Flutter in one window, from "start" to "force" if need be.
Future<void> upgradeFlow(BuildContext context, AppController c) async {
  final u = c.flutterUpgrade();
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _UpgradeDialog(c: c, u: u),
  );
  u.dispose();
}

class _UpgradeDialog extends StatelessWidget {
  const _UpgradeDialog({required this.c, required this.u});
  final AppController c;
  final FlutterUpgrade u;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: u,
    builder: (context, _) {
      final l = context.l;
      final scheme = Theme.of(context).colorScheme;
      final running = u.stage == UpgradeStage.running;
      final (icon, color, title) = switch (u.stage) {
        UpgradeStage.intro => (Icons.upgrade, scheme.primary, l.upTitle),
        UpgradeStage.running => (Icons.downloading, scheme.primary, l.upTitle),
        UpgradeStage.done => (Icons.check_circle_outline, Colors.green.shade600, l.upDone),
        UpgradeStage.failed => (Icons.error_outline, scheme.error, l.upFailed),
        UpgradeStage.review => (Icons.fact_check_outlined, scheme.primary, l.upReview),
      };
      return PopScope(
        canPop: !running,
        child: AlertDialog(
          icon: Icon(icon, color: color, size: 32),
          title: Text(title),
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: switch (u.stage) {
                  UpgradeStage.intro => [Text(l.upIntro(u.from))],
                  UpgradeStage.running => _running(context),
                  UpgradeStage.done => _done(context),
                  UpgradeStage.failed => _failed(context),
                  UpgradeStage.review => _review(context),
                },
              ),
            ),
          ),
          actions: _actions(context),
        ),
      );
    },
  );

  List<Widget> _actions(BuildContext context) {
    final l = context.l;
    final close = TextButton(onPressed: () => Navigator.pop(context), child: Text(l.upClose));
    final problem = u.problem;
    final canForce = problem?.canForce ?? false;
    switch (u.stage) {
      case UpgradeStage.intro:
        return [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: u.start, child: Text(l.upStart)),
        ];
      case UpgradeStage.running:
        return [
          OutlinedButton.icon(
            onPressed: () {
              u.stopping();
              c.cancel();
            },
            icon: const Icon(Icons.stop, size: 18),
            label: Text(l.stop),
          ),
        ];
      case UpgradeStage.done:
        return [
          if (u.backupFile != null)
            TextButton(onPressed: () => SystemShell.reveal(u.backupFile!), child: Text(l.openFolder)),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.ok)),
        ];
      case UpgradeStage.failed:
        return [
          close,
          if (!canForce && problem != UpgradeProblem.noGit)
            TextButton(onPressed: u.review, child: Text(l.upSeeChanges)),
          if (canForce)
            FilledButton(onPressed: u.review, child: Text(l.upSeeChanges))
          else if (problem?.fix != null)
            FilledButton(
              onPressed: () => u.repair(gitIsRunning: l.upGitRunning),
              child: Text(l.upRepair),
            )
          else
            FilledButton(onPressed: u.start, child: Text(l.upRetry)),
        ];
      case UpgradeStage.review:
        return [
          close,
          TextButton(onPressed: u.back, child: Text(l.upBack)),
          if (canForce)
            FilledButton(
              style: u.state?.losesNothing == true || u.state?.onlyGenerated == true
                  ? null
                  : FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    ),
              onPressed: u.checking ? null : () => u.start(force: true),
              child: Text(l.upForce),
            )
          else
            FilledButton(onPressed: u.checking ? null : u.start, child: Text(l.upRetry)),
        ];
    }
  }

  List<Widget> _running(BuildContext context) => [
    Row(
      children: [
        const Spinner(size: 24),
        const SizedBox(width: 14),
        Expanded(
          child: Text(context.l.upRunning(u.command), style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Text(context.l.upRunningSub),
    const SizedBox(height: 12),
    _Output(u.lines, count: 8),
  ];

  List<Widget> _done(BuildContext context) => [
    Text(u.from == u.to ? context.l.upSame(u.to) : context.l.upDoneSub(u.from, u.to)),
    if (u.backupFile != null) ...[
      const SizedBox(height: 12),
      SelectableText(context.l.upBackupAt(u.backupFile!), style: const TextStyle(fontSize: 12.5)),
    ],
  ];

  List<Widget> _failed(BuildContext context) {
    final l = context.l;
    final (title, message) = switch (u.problem ?? UpgradeProblem.unknown) {
      UpgradeProblem.localChanges => (l.upLocalChanges, l.upLocalChangesMsg),
      UpgradeProblem.unknownVersion => (l.upUnknownVersion, l.upUnknownVersionMsg),
      UpgradeProblem.statusFailed => (l.upStatusFailed, l.upStatusFailedMsg),
      UpgradeProblem.locked => (l.upLocked, l.upLockedMsg),
      UpgradeProblem.longPaths => (l.upLongPaths, l.upLongPathsMsg),
      UpgradeProblem.notTrusted => (l.upNotTrusted, l.upNotTrustedMsg),
      UpgradeProblem.noChannel => (l.upNoChannel, l.upNoChannelMsg),
      UpgradeProblem.noGit => (l.upNoGit, l.upNoGitMsg),
      UpgradeProblem.notOfficial => (l.upNotOfficial, l.upNotOfficialMsg),
      UpgradeProblem.network => (l.upNetwork, l.upNetworkMsg),
      UpgradeProblem.inUse => (l.upInUse, l.upInUseMsg),
      UpgradeProblem.diskFull => (l.upDiskFull, l.upDiskFullMsg),
      UpgradeProblem.stopped => (l.upStopped, l.upStoppedMsg),
      UpgradeProblem.unknown => (l.upUnknown, l.upUnknownMsg),
    };
    return [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 6),
      Text(message),
      if (u.to.isNotEmpty && u.to == u.from) ...[const SizedBox(height: 10), Text(l.upStill(u.to))],
      if (u.note != null) _Note(l.upRepairFailed(u.note!)),
      const SizedBox(height: 8),
      ExpansionTile(
        key: ValueKey(u.problem),
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        initiallyExpanded: u.problem == UpgradeProblem.unknown,
        title: Text(l.upOutput, style: const TextStyle(fontSize: 13)),
        children: [_Output(u.lines, count: 40)],
      ),
    ];
  }

  List<Widget> _review(BuildContext context) {
    final l = context.l;
    final s = u.state;
    if (u.checking || s == null) {
      return const [
        Center(
          child: Padding(padding: EdgeInsets.all(16), child: Spinner(size: 32)),
        ),
      ];
    }
    const most = 100;
    final canForce = u.problem?.canForce ?? false;
    return [
      Text(
        l.upReviewCmd(u.repo.root),
        style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      if (s.error != null) _Note(l.upReviewFailed(s.error!)),
      if (s.error == null && s.files.isEmpty && s.commits.isEmpty) Text(l.upNothing),
      for (final f in s.files.take(most)) _FileRow(file: f, repo: u.repo),
      if (s.files.length > most) Text(l.upMore(s.files.length - most)),
      if (s.commits.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(l.upCommits(s.commits.length), style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        _Output(s.commits, count: 10, last: false),
      ],
      const Divider(height: 28),
      if (canForce) ...[
        Text(l.upForceTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        if (s.error != null) _Point(l.upStatusFailed, good: false),
        if (s.losesNothing) _Point(l.upForceNothing, good: true),
        if (s.onlyGenerated)
          _Point(l.upForceSafe, good: true)
        else if (s.lost.isNotEmpty)
          _Point(l.upForceLoses(s.lost.length), good: false),
        if (s.commits.isNotEmpty) _Point(l.upForceLosesCommits, good: false),
        _Point(l.upForceKeeps, good: true),
        if (!s.losesNothing)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: u.keepBackup,
            onChanged: (v) => u.setKeepBackup(v ?? true),
            title: Text(l.upKeepBackup),
          ),
        if (u.note != null) _Note(l.upBackupFailed(u.note!)),
      ] else
        Text(l.upForceUseless),
    ];
  }
}

/// A changed file; a click shows what changed inside it.
class _FileRow extends StatefulWidget {
  const _FileRow({required this.file, required this.repo});
  final ChangedFile file;
  final SdkRepo repo;

  @override
  State<_FileRow> createState() => _FileRowState();
}

class _FileRowState extends State<_FileRow> {
  String? diff;
  bool open = false;

  Future<void> _toggle() async {
    setState(() => open = !open);
    if (!open || diff != null) return;
    final text = await widget.repo.diff(widget.file);
    if (mounted) setState(() => diff = text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final f = widget.file;
    final label = switch (f.change) {
      FileChange.modified => f.isGenerated ? l.upGenerated : l.upModified,
      FileChange.added => l.upAdded,
      FileChange.deleted => l.upDeleted,
      FileChange.renamed => l.upRenamed,
      FileChange.conflict => l.upConflict,
      FileChange.untracked => l.upUntracked,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: f.lostByForce ? _toggle : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Icon(
                  !f.lostByForce
                      ? Icons.lock_outline
                      : open
                      ? Icons.expand_less
                      : Icons.expand_more,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(f.path, style: monoStyle(context, size: 12.5))),
                const SizedBox(width: 10),
                Text(label, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        if (open)
          diff == null
              ? const Center(child: Spinner(size: 18))
              : _Output(diff!.isEmpty ? ['—'] : diff!.split('\n'), count: 400, last: false),
      ],
    );
  }
}

class _Output extends StatelessWidget {
  const _Output(this.lines, {required this.count, this.last = true});
  final List<String> lines;
  final int count;

  /// Shows the end of a long text instead of its beginning.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final skip = last ? math.max(0, lines.length - count) : 0;
    return Container(
      constraints: const BoxConstraints(maxHeight: 220, minHeight: 40),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        reverse: last,
        child: SelectableText(lines.skip(skip).take(count).join('\n'), style: monoStyle(context, size: 12)),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text, {required this.good});
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          good ? Icons.check_circle_outline : Icons.warning_amber,
          size: 18,
          color: good ? Colors.green.shade600 : Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(8)),
      child: SelectableText(text, style: TextStyle(color: scheme.onErrorContainer)),
    );
  }
}
