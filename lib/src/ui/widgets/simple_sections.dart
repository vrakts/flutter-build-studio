import 'package:material_ui/material_ui.dart';

import '../../logic/presets.dart';
import '../../logic/version_bump.dart';
import '../../models/project_profile.dart';
import '../../state/app_controller.dart';
import '../l10n_ext.dart';
import 'common.dart';

/// The ready-made profiles: one click decides what gets built.
class PresetSection extends StatelessWidget {
  const PresetSection({super.key, required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final dirs = c.project?.platformDirs ?? const <String>{};
    (IconData, String, String) look(Preset p) => switch (p) {
      Preset.quickApk => (Icons.android, l.presetQuickApk, l.presetQuickApkSub),
      Preset.playStore => (Icons.shop_two_outlined, l.presetPlayStore, l.presetPlayStoreSub),
      Preset.windowsZip => (Icons.window, l.presetWindowsZip, l.presetWindowsZipSub),
      Preset.web => (Icons.language, l.presetWeb, l.presetWebSub),
      Preset.everything => (Icons.all_inclusive, l.presetAll, l.presetAllSub),
      Preset.everythingNoAab => (Icons.layers_outlined, l.presetNoAab, l.presetNoAabSub),
    };
    return SectionCard(
      title: l.presets,
      subtitle: l.presetsSub,
      icon: Icons.bolt,
      child: LayoutBuilder(
        builder: (context, box) {
          final cols = (box.maxWidth / 170).floor().clamp(1, 3);
          const gap = 8.0;
          final width = (box.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final p in Preset.values)
                if (p.isOffered(c.host, dirs))
                  SizedBox(
                    width: width,
                    child: _PresetTile(
                      look: look(p),
                      active: p.isActive(prof, c.host, dirs),
                      onTap: p.targetsFor(c.host, dirs).isEmpty ? null : () => c.applyPreset(p),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({required this.look, required this.active, required this.onTap});
  final (IconData, String, String) look;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, title, sub) = look;
    final fg = active ? scheme.onPrimaryContainer : scheme.onSurface;
    return Tooltip(
      message: onTap == null ? context.l.presetUnavailable : '',
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Material(
          color: active ? scheme.primaryContainer : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: active ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.6),
              width: active ? 1.6 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            selected: active,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                child: Row(
                  children: [
                    Icon(icon, size: 24, color: active ? scheme.primary : fg),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w700, color: fg),
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.75)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The project's version with one-click increments.
class VersionSection extends StatelessWidget {
  const VersionSection({super.key, required this.c, required this.prof});
  final AppController c;
  final ProjectProfile prof;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final version = c.project?.version ?? '';
    final o = prof.options;
    final fixed = [
      if (o.buildName.trim().isNotEmpty) o.buildName.trim(),
      if (o.buildNumber.trim().isNotEmpty) '+${o.buildNumber.trim()}',
    ].join();
    return SectionCard(
      title: l.versionTitle,
      subtitle: l.versionSub,
      icon: Icons.sell_outlined,
      trailing: SelectableText(
        version.isEmpty ? '—' : version,
        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in Bump.values)
                Tooltip(
                  message: '$version → ${bumpVersion(version, b) ?? l.versionNone}',
                  child: OutlinedButton(
                    onPressed: c.isLocked || bumpVersion(version, b) == null
                        ? null
                        : () async {
                            final error = await c.bump(b);
                            if (!context.mounted) return;
                            toast(
                              context,
                              error ?? l.versionSet(c.project?.version ?? ''),
                              error: error != null,
                            );
                          },
                    child: Text('+ ${b.name}'),
                  ),
                ),
            ],
          ),
          if (fixed.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(Icons.push_pin_outlined, size: 16, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.versionOverride(fixed), style: const TextStyle(fontSize: 12.5))),
                  TextButton(
                    onPressed: () => c.updateProfile((p) {
                      p.options
                        ..buildName = ''
                        ..buildNumber = '';
                    }),
                    child: Text(l.useProjectVersion),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
