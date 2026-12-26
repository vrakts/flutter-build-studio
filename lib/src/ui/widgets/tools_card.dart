import 'package:material_ui/material_ui.dart';

import '../../services/toolchain.dart';
import '../../state/app_controller.dart';
import '../l10n_ext.dart';
import 'common.dart';

/// Installed tools and what the project uses, with versions.
class ToolsCard extends StatelessWidget {
  const ToolsCard({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = c.tools;
    return SectionCard(
      title: l.toolsTitle,
      subtitle: l.toolsSub,
      icon: Icons.handyman_outlined,
      trailing: c.toolsRunning
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : IconButton(
              tooltip: l.recheck,
              onPressed: c.refreshTools,
              icon: const Icon(Icons.refresh, size: 20),
            ),
      child: t == null
          ? const SizedBox(height: 40)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Heading(l.toolsComputer),
                for (final x in t.computer) _ToolRow(x),
                if (t.project.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _Heading(l.toolsProject),
                  for (final x in t.project) _ToolRow(x),
                ],
                if (t.packages.isNotEmpty)
                  ExpansionTile(
                    title: Text(l.toolsPackages(t.packages.length), style: const TextStyle(fontSize: 14)),
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    children: [for (final x in t.packages) _ToolRow(x)],
                  ),
              ],
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

class _ToolRow extends StatelessWidget {
  const _ToolRow(this.t);
  final ToolInfo t;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = t.found
        ? (Icons.check_circle, Colors.green.shade600)
        : t.needed
        ? (Icons.cancel, scheme.error)
        : (Icons.remove_circle_outline, scheme.outline);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: Text(t.name)),
          Expanded(
            flex: 3,
            child: t.found
                ? SelectableText(t.version!, style: monoStyle(context, size: 13))
                : Text(
                    t.needed ? l.toolNeeded : l.toolMissing,
                    style: TextStyle(fontSize: 12.5, color: color),
                  ),
          ),
          Expanded(
            flex: 4,
            child: Tooltip(
              message: t.detail,
              child: Text(
                t.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
