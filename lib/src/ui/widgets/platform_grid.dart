import 'package:material_ui/material_ui.dart';

import '../../logic/project_info.dart';
import '../../models/build_target.dart';
import '../l10n_ext.dart';

IconData targetIcon(String id) => switch (id) {
  'windows' => Icons.window,
  'linux' => Icons.terminal,
  'macos' => Icons.laptop_mac,
  'apk' => Icons.android,
  'appbundle' => Icons.shop_two_outlined,
  'ios' => Icons.phone_iphone,
  'ipa' => Icons.apple,
  'web' => Icons.language,
  _ => Icons.devices_other,
};

/// Selectable tiles, one per build target, showing whether this computer
/// and this project can build each.
class PlatformGrid extends StatelessWidget {
  const PlatformGrid({
    super.key,
    required this.selected,
    required this.host,
    required this.project,
    required this.onToggle,
  });

  final Set<String> selected;
  final HostOs host;
  final ProjectInfo? project;
  final void Function(String id, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final cols = (box.maxWidth / 190).floor().clamp(1, 4);
        const gap = 8.0;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in BuildTarget.all)
              SizedBox(
                width: w,
                child: _Tile(
                  target: t,
                  selected: selected.contains(t.id),
                  hostOk: t.canBuildOn(host),
                  dirOk: project?.platformDirs.contains(t.platformDir) ?? true,
                  host: host,
                  onTap: () => onToggle(t.id, !selected.contains(t.id)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.target,
    required this.selected,
    required this.hostOk,
    required this.dirOk,
    required this.host,
    required this.onTap,
  });

  final BuildTarget target;
  final bool selected;
  final bool hostOk;
  final bool dirOk;
  final HostOs host;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final problem = !hostOk || !dirOk;
    final bad = selected && problem;
    final String note;
    final String tip;
    if (!hostOk) {
      final only = target.hosts.map((h) => h.label).join('/');
      note = context.l.tileOnlyOn(only);
      tip = context.l.tileWrongHostTip(target.label, host.label, only);
    } else if (!dirOk) {
      note = context.l.tileMissingDir(target.platformDir);
      tip = context.l.tileMissingDirTip(target.platformDir);
    } else {
      note = targetSubtitle(context.l, target.id);
      tip = '${target.label} · flutter ${target.command.join(' ')}';
    }

    final bg = bad
        ? scheme.errorContainer
        : selected
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest.withValues(alpha: 0.45);
    final fg = bad
        ? scheme.onErrorContainer
        : selected
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final border = bad
        ? scheme.error
        : selected
        ? scheme.primary
        : scheme.outlineVariant.withValues(alpha: 0.6);

    return Tooltip(
      message: tip,
      waitDuration: const Duration(milliseconds: 500),
      child: Opacity(
        opacity: !hostOk && !selected ? 0.55 : 1,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: border, width: selected ? 1.6 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  Icon(targetIcon(target.id), size: 22, color: fg),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          target.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w600, color: fg),
                        ),
                        Text(
                          note,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: problem ? (bad ? fg : scheme.error) : fg.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? (bad ? Icons.error : Icons.check_circle)
                        : (!hostOk ? Icons.lock_outline : Icons.circle_outlined),
                    size: 18,
                    color: selected ? (bad ? scheme.error : scheme.primary) : scheme.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
