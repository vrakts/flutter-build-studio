import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../logic/doctor_parser.dart';
import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import '../widgets/common.dart';
import '../widgets/tools_card.dart';
import '../l10n_ext.dart';
import '../widgets/spinner.dart';

/// Flutter SDK details and a readable `flutter doctor`.
class DoctorPage extends StatelessWidget {
  const DoctorPage({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SdkCard(c: c),
                const SizedBox(height: 12),
                ToolsCard(c: c),
                const SizedBox(height: 12),
                _DoctorCard(c: c),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SdkCard extends StatelessWidget {
  const _SdkCard({required this.c});
  final AppController c;

  Future<void> _upgrade(BuildContext context) async {
    final ok = await confirm(
      context,
      title: context.l.upgradeTitle,
      icon: Icons.upgrade,
      message: context.l.upgradeMsg,
      ok: context.l.upgrade,
    );
    if (ok) await c.upgradeFlutter();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sdk = c.sdk;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(k, style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
          Expanded(child: SelectableText(v.isEmpty ? '—' : v, style: monoStyle(context, size: 13))),
        ],
      ),
    );
    return SectionCard(
      title: 'Flutter SDK',
      icon: Icons.flutter_dash,
      trailing: c.sdkProbing
          ? const Spinner(size: 18)
          : sdk?.ok == true
          ? Pill(context.l.sdkOk, icon: Icons.check_circle, color: Colors.green.shade600)
          : Pill(context.l.sdkMissing, icon: Icons.error_outline, color: scheme.error),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(context.l.executable, sdk?.executable ?? c.settings.flutterPath),
          if (sdk?.ok == true) ...[
            row(context.l.version, sdk!.version),
            row(context.l.channel, sdk.channel),
            row('Dart', sdk.dartVersion),
            row('Revision', sdk.revision),
          ],
          if (sdk?.error != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(8)),
              child: Text(sdkErrorText(context.l, sdk!), style: TextStyle(color: scheme.onErrorContainer)),
            ),
          if (c.updateMessage != null && sdk?.ok == true)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.newFlutter != null ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(c.newFlutter != null ? Icons.new_releases_outlined : Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(c.updateMessage!)),
                  if (c.newFlutter != null)
                    FilledButton.icon(
                      onPressed: c.isBusy || c.profile == null ? null : () => _upgrade(context),
                      icon: const Icon(Icons.upgrade, size: 18),
                      label: Text(context.l.updateNow),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: c.isBusy || c.checkingUpdate || sdk?.ok != true ? null : c.checkFlutterUpdate,
                icon: const Icon(Icons.update, size: 18),
                label: Text(context.l.checkUpdate),
              ),
              FilledButton.tonalIcon(
                onPressed: c.isBusy ? null : () => c.refreshSdk(detect: true),
                icon: const Icon(Icons.search, size: 18),
                label: Text(context.l.autoDetect),
              ),
              OutlinedButton.icon(
                onPressed: c.isBusy
                    ? null
                    : () async {
                        final f = await pickFlutterExe();
                        if (f != null) await c.setFlutterPath(f);
                      },
                icon: const Icon(Icons.folder_open, size: 18),
                label: Text(context.l.chooseExe),
              ),
              OutlinedButton.icon(
                onPressed: c.isBusy ? null : () => c.refreshSdk(),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(context.l.recheck),
              ),
              if (sdk?.root.isNotEmpty == true)
                OutlinedButton.icon(
                  onPressed: () => SystemShell.reveal(sdk!.root),
                  icon: const Icon(Icons.folder_outlined, size: 18),
                  label: Text(context.l.sdkFolder),
                ),
              OutlinedButton.icon(
                onPressed: c.isBusy || c.profile == null || sdk?.ok != true ? null : () => _upgrade(context),
                icon: const Icon(Icons.upgrade, size: 18),
                label: const Text('flutter upgrade'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatefulWidget {
  const _DoctorCard({required this.c});
  final AppController c;

  @override
  State<_DoctorCard> createState() => _DoctorCardState();
}

class _DoctorCardState extends State<_DoctorCard> {
  bool raw = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final scheme = Theme.of(context).colorScheme;
    final report = c.doctor;
    final t = c.doctorTime;
    return SectionCard(
      title: 'flutter doctor',
      subtitle: t == null ? context.l.doctorIntro : context.l.lastCheck(hhmm(t)),
      icon: Icons.medical_services_outlined,
      trailing: Wrap(
        spacing: 6,
        children: [
          if (report != null)
            IconButton(
              tooltip: context.l.copyReport,
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: c.doctorRaw));
                toast(context, context.l.reportCopied);
              },
            ),
          if (c.doctorRunning)
            OutlinedButton.icon(
              onPressed: c.cancel,
              icon: const Icon(Icons.stop, size: 18),
              label: Text(context.l.stop),
            )
          else
            FilledButton.icon(
              onPressed: c.isBusy || c.sdk?.ok != true ? null : c.runDoctor,
              icon: const Icon(Icons.play_arrow, size: 18),
              label: Text(report == null ? context.l.run : context.l.again),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.doctorRunning) ...[
            const Align(alignment: Alignment.centerLeft, child: Spinner(size: 24)),
            const SizedBox(height: 8),
            Text(context.l.doctorWait, style: TextStyle(color: scheme.onSurfaceVariant)),
          ] else if (report == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.health_and_safety_outlined, size: 48, color: scheme.outline),
                  const SizedBox(height: 8),
                  Text(context.l.doctorPress, style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            )
          else ...[
            _Summary(report: report),
            const SizedBox(height: 8),
            for (final s in report.sections) _SectionTile(section: s),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => raw = !raw),
                icon: Icon(raw ? Icons.expand_less : Icons.expand_more),
                label: Text(raw ? context.l.hideFullOutput : context.l.fullOutput),
              ),
            ),
          ],
          if (raw || (report != null && report.sections.isEmpty))
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(c.doctorRaw, style: monoStyle(context, size: 12)),
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.report});
  final DoctorReport report;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final good = report.allGood;
    final color = good ? Colors.green.shade600 : Colors.orange.shade700;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(good ? Icons.verified : Icons.report_problem_outlined, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              good
                  ? context.l.doctorAllGood
                  : context.l.doctorIssues(report.issueCount, report.sections.length),
              style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({required this.section});
  final DoctorSection section;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (section.status) {
      DoctorStatus.ok => (Icons.check_circle, Colors.green.shade600),
      DoctorStatus.partial => (Icons.warning_amber_rounded, Colors.orange.shade700),
      DoctorStatus.missing => (Icons.cancel, scheme.error),
      DoctorStatus.notAvailable => (Icons.remove_circle_outline, scheme.outline),
    };
    return ExpansionTile(
      leading: Icon(icon, color: color),
      title: Text(section.title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: section.errorCount + section.hintCount > 0
          ? Text(
              [
                if (section.errorCount > 0) context.l.errorsCount(section.errorCount),
                if (section.hintCount > 0) context.l.warningsCount(section.hintCount),
              ].join(' · '),
              style: TextStyle(color: color, fontSize: 12),
            )
          : null,
      initiallyExpanded: section.status != DoctorStatus.ok,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 4),
      childrenPadding: const EdgeInsets.fromLTRB(48, 0, 8, 12),
      children: [
        for (final d in section.details)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    switch (d.kind) {
                      DetailKind.info => Icons.circle,
                      DetailKind.hint => Icons.warning_amber_rounded,
                      DetailKind.error => Icons.close,
                    },
                    size: d.kind == DetailKind.info ? 6 : 15,
                    color: switch (d.kind) {
                      DetailKind.info => scheme.onSurfaceVariant,
                      DetailKind.hint => Colors.orange.shade700,
                      DetailKind.error => scheme.error,
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: SelectableText(d.text, style: const TextStyle(fontSize: 13))),
              ],
            ),
          ),
      ],
    );
  }
}
