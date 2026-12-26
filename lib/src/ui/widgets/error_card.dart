import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../logic/error_summary.dart';
import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import '../build_actions.dart';
import '../l10n_ext.dart';
import 'common.dart';

String errorText(AppLocalizations l, ErrorKind k) => switch (k) {
  ErrorKind.fileLocked => l.ekFileLocked,
  ErrorKind.developerMode => l.ekDeveloperMode,
  ErrorKind.androidLicenses => l.ekAndroidLicenses,
  ErrorKind.noAndroidSdk => l.ekNoAndroidSdk,
  ErrorKind.noVisualStudio => l.ekNoVisualStudio,
  ErrorKind.javaVersion => l.ekJavaVersion,
  ErrorKind.keystore => l.ekKeystore,
  ErrorKind.minSdk => l.ekMinSdk,
  ErrorKind.compileSdk => l.ekCompileSdk,
  ErrorKind.outOfMemory => l.ekOutOfMemory,
  ErrorKind.diskFull => l.ekDiskFull,
  ErrorKind.movedProject => l.ekMovedProject,
  ErrorKind.localChanges => l.ekLocalChanges,
  ErrorKind.dartCode => l.ekDartCode,
  ErrorKind.packages => l.ekPackages,
  ErrorKind.network => l.ekNetwork,
  ErrorKind.tests => l.ekTests,
  ErrorKind.analyzer => l.ekAnalyzer,
  ErrorKind.unknown => l.ekUnknown,
};

/// Why the run failed, in a few lines, with what can be done about it.
class ErrorCard extends StatelessWidget {
  const ErrorCard({super.key, required this.c, required this.onShowStep});
  final AppController c;
  final ValueChanged<int> onShowStep;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final error = c.error!;
    final step = c.steps[c.errorStep];
    final isTool = step.kind == StepKind.tool;
    final fix = switch (error.kind.fix) {
      ErrorFix.cleanAndRetry when !isTool => (
        l.cleanRetry,
        Icons.cleaning_services_outlined,
        () => requestBuild(context, c, cleanFirst: true),
      ),
      ErrorFix.developerSettings when Platform.isWindows => (
        l.openDevSettings,
        Icons.settings_outlined,
        () => SystemShell.open('ms-settings:developers'),
      ),
      ErrorFix.acceptLicenses => (
        l.acceptLicenses,
        Icons.fact_check_outlined,
        () => SystemShell.runInTerminal(c.flutterExe, ['doctor', '--android-licenses']),
      ),
      ErrorFix.doctor => (l.openDiagnostics, Icons.medical_services_outlined, () => c.page.value = 1),
      _ => null,
    };
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.errorContainer.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: scheme.error, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.errorTitle(step.title), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(errorText(l, error.kind)),
            if (error.details.isNotEmpty) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 96),
                child: SingleChildScrollView(
                  child: SelectableText(error.details.join('\n'), style: monoStyle(context, size: 11.5)),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (fix case (final label, final icon, final run))
                  FilledButton.icon(
                    onPressed: c.isBusy ? null : run,
                    icon: Icon(icon, size: 18),
                    label: Text(label),
                  ),
                if (!isTool)
                  OutlinedButton.icon(
                    onPressed: c.isBusy ? null : () => requestBuild(context, c),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l.retry),
                  ),
                TextButton.icon(
                  onPressed: () => onShowStep(c.errorStep),
                  icon: const Icon(Icons.filter_alt_outlined, size: 18),
                  label: Text(l.showLog),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
