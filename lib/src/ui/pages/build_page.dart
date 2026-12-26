import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../services/system_shell.dart';
import '../../state/app_controller.dart';
import '../build_actions.dart';
import '../widgets/common.dart';
import '../widgets/config_panel.dart';
import '../widgets/platform_grid.dart';
import '../widgets/run_panel.dart';
import '../l10n_ext.dart';

/// Main page: project header, options and the run.
class BuildPage extends StatelessWidget {
  const BuildPage({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    if (c.profile == null) return _EmptyState(c: c);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProjectHeader(c: c),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth >= 980) {
                  final left = (box.maxWidth * 0.4).clamp(400.0, 520.0);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: left,
                        child: ConfigPanel(c: c),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: RunPanel(c: c)),
                    ],
                  );
                }
                return _NarrowLayout(c: c);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Below ~980px the two columns become tabs, and the run tab opens by
/// itself when a build starts.
class _NarrowLayout extends StatefulWidget {
  const _NarrowLayout({required this.c});
  final AppController c;

  @override
  State<_NarrowLayout> createState() => _NarrowLayoutState();
}

class _NarrowLayoutState extends State<_NarrowLayout> with SingleTickerProviderStateMixin {
  late final tabs = TabController(length: 2, vsync: this);
  RunState? _last;

  @override
  void didUpdateWidget(_NarrowLayout old) {
    super.didUpdateWidget(old);
    final state = widget.c.runState;
    if (state == RunState.running && _last != RunState.running) tabs.animateTo(1);
    _last = state;
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Column(
      children: [
        TabBar(
          controller: tabs,
          tabs: [
            Tab(icon: const Icon(Icons.tune, size: 18), text: context.l.tabSettings, height: 52),
            Tab(
              height: 52,
              icon: c.isRunning
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.terminal, size: 18),
              text: context.l.tabRun,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: TabBarView(
            controller: tabs,
            children: [
              ConfigPanel(c: c),
              RunPanel(c: c),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProjectHeader extends StatelessWidget {
  const _ProjectHeader({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final info = c.project;
    final prof = c.profile!;
    final projects = [...c.settings.projects]
      ..sort((a, b) => (b.lastUsed ?? DateTime(2000)).compareTo(a.lastUsed ?? DateTime(2000)));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.flutter_dash, color: scheme.onPrimaryContainer, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PopupMenuButton<String>(
                    tooltip: context.l.changeProject,
                    enabled: !c.isLocked,
                    position: PopupMenuPosition.under,
                    onSelected: (v) => v == '+' ? addProjectFlow(context, c) : c.selectProject(v),
                    itemBuilder: (_) => [
                      for (final pr in projects)
                        PopupMenuItem(
                          value: pr.path,
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              pr.path == prof.path ? Icons.radio_button_checked : Icons.folder_outlined,
                              size: 18,
                            ),
                            title: Text(p.basename(pr.path)),
                            subtitle: Text(pr.path, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: '+',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.add, size: 18),
                          title: Text(context.l.addProjectEllipsis),
                        ),
                      ),
                    ],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            info?.displayName ?? p.basename(prof.path),
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (info?.version.isNotEmpty == true)
                        Pill('v${info!.version}', icon: Icons.sell_outlined, color: scheme.primary),
                      if (info != null && !info.isValid)
                        Pill(context.l.invalidProject, icon: Icons.error_outline, color: scheme.error),
                      for (final d in ['android', 'ios', 'web', 'windows', 'linux', 'macos'])
                        if (info?.platformDirs.contains(d) == true)
                          Pill(d, icon: targetIcon(_iconFor(d)), tooltip: context.l.folderExists(d)),
                      Tooltip(
                        message: prof.path,
                        child: Text(
                          prof.path,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l.refreshProject,
              onPressed: c.isBusy ? null : c.refreshProject,
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: context.l.openFolder,
              onPressed: () => SystemShell.reveal(prof.path),
              icon: const Icon(Icons.folder_open_outlined),
            ),
            IconButton(
              tooltip: context.l.terminalHere,
              onPressed: () => SystemShell.terminal(prof.path),
              icon: const Icon(Icons.terminal),
            ),
            PopupMenuButton<String>(
              tooltip: context.l.more,
              enabled: !c.isLocked,
              onSelected: (v) async {
                if (v == 'remove' &&
                    await confirm(
                      context,
                      title: context.l.removeFromList,
                      message: context.l.removeFromListMsg,
                      ok: context.l.fixRemove,
                      destructive: true,
                      icon: Icons.playlist_remove,
                    )) {
                  await c.removeProject(prof.path);
                }
              },
              itemBuilder: (_) => [PopupMenuItem(value: 'remove', child: Text(context.l.removeFromList))],
            ),
          ],
        ),
      ),
    );
  }

  static String _iconFor(String dir) => switch (dir) {
    'android' => 'apk',
    _ => dir,
  };
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flutter_dash, size: 96, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                context.l.welcomeTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                context.l.welcomeText,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => addProjectFlow(context, c),
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(context.l.fixAddProject),
                style: FilledButton.styleFrom(minimumSize: const Size(220, 48)),
              ),
              if (c.sdk?.ok != true) ...[
                const SizedBox(height: 24),
                Pill(
                  context.l.noSdkSeeDoctor,
                  icon: Icons.warning_amber_rounded,
                  color: theme.colorScheme.error,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
