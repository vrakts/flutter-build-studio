import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../logic/artifacts.dart' show formatDuration;
import '../../logic/validator.dart';
import '../../models/build_target.dart';
import '../../models/project_profile.dart';
import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import '../build_actions.dart';
import 'common.dart';
import 'platform_grid.dart';
import 'simple_sections.dart';
import '../l10n_ext.dart';

/// Left column of the build page: every option plus the Build button.
class ConfigPanel extends StatelessWidget {
  const ConfigPanel({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final prof = c.profile;
    if (prof == null) return const SizedBox.shrink();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 12, right: 4),
            children: [
              PresetSection(c: c, prof: prof),
              const SizedBox(height: 12),
              VersionSection(c: c, prof: prof),
              const SizedBox(height: 4),
              Center(
                child: TextButton.icon(
                  onPressed: () => c.updateSettings((s) => s.simpleView = !s.simpleView),
                  icon: Icon(c.settings.simpleView ? Icons.expand_more : Icons.expand_less),
                  label: Text(c.settings.simpleView ? context.l.moreOptions : context.l.fewerOptions),
                ),
              ),
              if (!c.settings.simpleView) ...[
                const SizedBox(height: 4),
                _PrepSection(c: c, prof: prof),
                const SizedBox(height: 12),
                SectionCard(
                  title: context.l.platforms,
                  subtitle: context.l.platformsSub(c.host.label),
                  icon: Icons.devices,
                  trailing: _PlatformMenu(c: c),
                  child: PlatformGrid(
                    selected: prof.targets,
                    host: c.host,
                    project: c.project,
                    onToggle: (id, v) => c.updateProfile((p) => v ? p.targets.add(id) : p.targets.remove(id)),
                  ),
                ),
                const SizedBox(height: 12),
                _ExportSection(c: c, prof: prof),
                const SizedBox(height: 12),
                _ModeSection(c: c, prof: prof),
                const SizedBox(height: 12),
                _AdvancedSection(c: c, prof: prof),
              ],
            ],
          ),
        ),
        _ActionBar(c: c),
      ],
    );
  }
}

class _PrepSection extends StatelessWidget {
  const _PrepSection({required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: context.l.preparation,
      subtitle: context.l.preparationSub,
      icon: Icons.playlist_add_check,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in PrepStep.values)
            Tooltip(
              message: '${prepDescription(context.l, s)}\nflutter ${s.args.join(' ')}',
              waitDuration: const Duration(milliseconds: 400),
              child: FilterChip(
                label: Text(s.label.replaceFirst('flutter ', '')),
                avatar: prof.prep.contains(s) ? null : Icon(_prepIcon(s), size: 16),
                selected: prof.prep.contains(s),
                onSelected: (v) => c.updateProfile((p) => v ? p.prep.add(s) : p.prep.remove(s)),
              ),
            ),
        ],
      ),
    );
  }

  static IconData _prepIcon(PrepStep s) => switch (s) {
    PrepStep.doctor => Icons.medical_services_outlined,
    PrepStep.clean => Icons.cleaning_services_outlined,
    PrepStep.pubGet => Icons.download_outlined,
    PrepStep.pubUpgrade => Icons.upgrade,
    PrepStep.analyze => Icons.manage_search,
    PrepStep.test => Icons.science_outlined,
  };
}

class _PlatformMenu extends StatelessWidget {
  const _PlatformMenu({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final dirs = c.project?.platformDirs ?? const <String>{};
    return PopupMenuButton<String>(
      tooltip: context.l.quickSelect,
      icon: const Icon(Icons.more_horiz),
      onSelected: (v) => c.updateProfile((p) {
        switch (v) {
          case 'available':
            p.targets = {
              for (final t in BuildTarget.all)
                if (t.canBuildOn(c.host) && dirs.contains(t.platformDir)) t.id,
            };
          case 'none':
            p.targets = {};
          case 'desktop':
            p.targets = {
              for (final id in ['windows', 'linux', 'macos'])
                if (BuildTarget.byId(id)!.canBuildOn(c.host)) id,
            };
          case 'mobile':
            p.targets = {'apk', 'appbundle', if (c.host == HostOs.macos) 'ipa'};
        }
      }),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'available', child: Text(context.l.selAvailable)),
        PopupMenuItem(value: 'desktop', child: Text(context.l.selDesktop)),
        PopupMenuItem(value: 'mobile', child: Text(context.l.selStores)),
        const PopupMenuDivider(),
        PopupMenuItem(value: 'none', child: Text(context.l.selNone)),
      ],
    );
  }
}

class _ModeSection extends StatelessWidget {
  const _ModeSection({required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    final o = prof.options;
    final info = c.project;
    final numberError = o.buildNumber.trim().isNotEmpty && int.tryParse(o.buildNumber.trim()) == null
        ? context.l.onlyInteger
        : null;
    return SectionCard(
      title: context.l.modeAndOverride,
      icon: Icons.tune,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<BuildMode>(
            segments: const [
              ButtonSegment(
                value: BuildMode.release,
                label: Text('Release'),
                icon: Icon(Icons.rocket_launch_outlined),
              ),
              ButtonSegment(value: BuildMode.profile, label: Text('Profile'), icon: Icon(Icons.speed)),
              ButtonSegment(
                value: BuildMode.debug,
                label: Text('Debug'),
                icon: Icon(Icons.bug_report_outlined),
              ),
            ],
            selected: {o.mode},
            onSelectionChanged: (s) => c.updateProfile((p) => p.options.mode = s.first),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: SyncedTextField(
                  value: o.buildName,
                  label: context.l.buildNameLabel,
                  hint: info?.buildName.isNotEmpty == true ? info!.buildName : '1.0.0',
                  helper: context.l.emptyFromPubspec,
                  onChanged: (v) => c.updateProfile((p) => p.options.buildName = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SyncedTextField(
                  value: o.buildNumber,
                  label: context.l.buildNumberLabel,
                  hint: info?.buildNumber.isNotEmpty == true ? info!.buildNumber : '1',
                  errorText: numberError,
                  keyboardType: TextInputType.number,
                  onChanged: (v) => c.updateProfile((p) => p.options.buildNumber = v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdvancedSection extends StatelessWidget {
  const _AdvancedSection({required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    final o = prof.options;
    final n = o.advancedCount;
    final scheme = Theme.of(context).colorScheme;
    void set(void Function(BuildOptions o) fn) => c.updateProfile((p) => fn(p.options));
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.science_outlined, color: scheme.primary, size: 20),
        title: Text(
          context.l.advanced,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          n == 0 ? context.l.advancedNone : context.l.advancedActive(n),
          style: TextStyle(fontSize: 12, color: n == 0 ? scheme.onSurfaceVariant : scheme.primary),
        ),
        shape: const Border(),
        collapsedShape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l.obfuscate),
            subtitle: Text(context.l.obfuscateSub),
            value: o.obfuscate,
            onChanged: (v) => set((o) => o.obfuscate = v),
          ),
          if (o.obfuscate) ...[
            SyncedTextField(
              value: o.splitDebugInfoDir,
              label: context.l.symbolsFolder,
              mono: true,
              onChanged: (v) => set((o) => o.splitDebugInfoDir = v),
            ),
            const SizedBox(height: 12),
          ],
          SyncedTextField(
            value: o.dartDefines,
            label: context.l.definesLabel,
            hint: 'API_URL=https://example.com\nFEATURE_X=true',
            mono: true,
            minLines: 2,
            maxLines: 6,
            onChanged: (v) => set((o) => o.dartDefines = v),
          ),
          const SizedBox(height: 12),
          SyncedTextField(
            value: o.dartDefineFile,
            label: context.l.defineFileLabel,
            mono: true,
            suffix: IconButton(
              icon: const Icon(Icons.folder_open, size: 18),
              tooltip: context.l.chooseFile,
              onPressed: () async {
                final f = await pickFile(initial: prof.path, extensions: const ['json', 'env']);
                if (f != null) set((o) => o.dartDefineFile = f);
              },
            ),
            onChanged: (v) => set((o) => o.dartDefineFile = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SyncedTextField(
                  value: o.flavor,
                  label: 'Flavor',
                  hint: context.l.flavorHint,
                  onChanged: (v) => set((o) => o.flavor = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SyncedTextField(
                  value: o.targetFile,
                  label: context.l.entryFile,
                  hint: 'lib/main.dart',
                  mono: true,
                  onChanged: (v) => set((o) => o.targetFile = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l.splitPerAbi),
            subtitle: Text(context.l.splitPerAbiSub),
            value: o.splitPerAbi,
            onChanged: (v) => set((o) => o.splitPerAbi = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l.wasm),
            subtitle: const Text('--wasm'),
            value: o.wasm,
            onChanged: (v) => set((o) => o.wasm = v),
          ),
          SyncedTextField(
            value: o.baseHref,
            label: 'Web base href',
            hint: '/my-app/',
            mono: true,
            onChanged: (v) => set((o) => o.baseHref = v),
          ),
          const SizedBox(height: 12),
          SyncedTextField(
            value: o.extraArgs,
            label: context.l.extraArgs,
            hint: '--no-tree-shake-icons',
            mono: true,
            onChanged: (v) => set((o) => o.extraArgs = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l.verbose),
            value: o.verbose,
            onChanged: (v) => set((o) => o.verbose = v),
          ),
        ],
      ),
    );
  }
}

class _ExportSection extends StatelessWidget {
  const _ExportSection({required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final base = c.exportDirFor(prof);
    final dest = c.exportDestFor(prof);
    return SectionCard(
      title: l.outputSectionTitle,
      subtitle: l.outputSectionSubtitle,
      icon: Icons.inventory_2_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SyncedTextField(
            value: prof.exportDir,
            label: l.outputFolderLabel,
            hint: base,
            helper: prof.exportDir.trim().isEmpty ? l.outputFolderDefault : null,
            mono: true,
            suffix: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.chooseFolder,
                  icon: const Icon(Icons.drive_folder_upload_outlined, size: 18),
                  onPressed: () async {
                    final d = await pickDirectory(initial: base);
                    if (d != null) c.updateProfile((p) => p.exportDir = d);
                  },
                ),
                IconButton(
                  tooltip: l.openFolder,
                  icon: const Icon(Icons.folder_open, size: 18),
                  onPressed: () async {
                    await Directory(base).create(recursive: true);
                    await SystemShell.reveal(base);
                  },
                ),
              ],
            ),
            onChanged: (v) => c.updateProfile((p) => p.exportDir = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l.autoCollect),
            subtitle: Text(l.autoCollectSub),
            value: prof.autoExport,
            onChanged: (v) => c.updateProfile((p) => p.autoExport = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l.versionFolder),
            subtitle: Text(l.versionFolderSub),
            value: prof.versionFolder,
            onChanged: (v) => c.updateProfile((p) => p.versionFolder = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l.zipFolders),
            subtitle: Text(l.zipFoldersSub),
            value: prof.zipExport,
            onChanged: (v) => c.updateProfile((p) => p.zipExport = v),
          ),
          const SizedBox(height: 4),
          // What the result will look like.
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.exampleResult, style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                SelectableText(p.join(dest, c.exportExample(prof)), style: monoStyle(context, size: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = [...c.issues]..sort((a, b) => a.severity.index.compareTo(b.severity.index));
    final errors = shown.where((i) => i.isError).length;
    final est = c.estimate;
    final prof = c.profile!;
    final count = prof.prep.length + prof.targets.length;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, size: 18, color: Colors.green.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l.allReady,
                      style: TextStyle(color: Colors.green.shade600, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            )
          else
            _IssuesBox(c: c, issues: shown),
          if (prof.targets.isNotEmpty || prof.prep.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                context.l.willBuild(
                  [
                    for (final t in BuildTarget.all)
                      if (prof.targets.contains(t.id)) t.label,
                    if (prof.targets.isEmpty)
                      for (final s in PrepStep.values)
                        if (prof.prep.contains(s)) s.label,
                  ].join(', '),
                  prof.options.mode.label,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: c.isRunning
                      ? FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: scheme.error),
                          onPressed: c.cancel,
                          icon: const Icon(Icons.stop_rounded),
                          label: Text(context.l.stopButton),
                        )
                      : FilledButton.icon(
                          onPressed: c.isBusy ? null : () => requestBuild(context, c),
                          icon: Icon(errors > 0 ? Icons.warning_amber_rounded : Icons.play_arrow_rounded),
                          label: Text(
                            context.l.buildButton(count),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: context.l.previewCommands,
                onPressed: () => showCommandPreview(context, c),
                icon: const Icon(Icons.code),
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                tooltip: context.l.openBuildFolder,
                onPressed: () => SystemShell.reveal('${prof.path}/build'),
                icon: const Icon(Icons.folder_outlined),
              ),
            ],
          ),
          if (est != null && !c.isRunning)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                context.l.lastTime(formatDuration(est, context.l)),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

/// The validation messages. More than two collapse behind a summary line
/// so the options above keep their room on small screens.
class _IssuesBox extends StatefulWidget {
  const _IssuesBox({required this.c, required this.issues});
  final AppController c;
  final List<Issue> issues;

  @override
  State<_IssuesBox> createState() => _IssuesBoxState();
}

class _IssuesBoxState extends State<_IssuesBox> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final issues = widget.issues;
    final errors = issues.where((i) => i.isError).length;
    final warnings = issues.where((i) => i.severity == Severity.warning).length;
    final infos = issues.length - errors - warnings;
    final collapsible = issues.length > 2;
    final rows = !collapsible || open ? issues : issues.take(1).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (collapsible)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => open = !open),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    if (errors > 0)
                      Pill(context.l.errorsCount(errors), icon: Icons.error_outline, color: scheme.error),
                    if (warnings > 0) ...[
                      const SizedBox(width: 6),
                      Pill(
                        context.l.warningsCount(warnings),
                        icon: Icons.warning_amber_rounded,
                        color: Colors.orange.shade700,
                      ),
                    ],
                    if (infos > 0) ...[
                      const SizedBox(width: 6),
                      Pill(context.l.notesCount(infos), icon: Icons.info_outline, color: scheme.primary),
                    ],
                    const Spacer(),
                    Text(
                      open ? context.l.less : context.l.filterAll,
                      style: TextStyle(fontSize: 12, color: scheme.primary),
                    ),
                    Icon(open ? Icons.expand_less : Icons.expand_more, size: 18, color: scheme.primary),
                  ],
                ),
              ),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 150),
            child: ListView(
              shrinkWrap: true,
              children: [for (final i in rows) _IssueRow(c: widget.c, issue: i)],
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.c, required this.issue});
  final AppController c;
  final Issue issue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (issue.severity) {
      Severity.error => (Icons.error_outline, scheme.error),
      Severity.warning => (Icons.warning_amber_rounded, Colors.orange.shade700),
      Severity.info => (Icons.info_outline, scheme.primary),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(issue.message, style: TextStyle(fontSize: 12.5, color: scheme.onSurface)),
                for (final f in issue.fixes)
                  SizedBox(
                    height: 26,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      onPressed: c.isBusy ? null : () => applyFixFlow(context, c, f),
                      child: Text(f.label),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
