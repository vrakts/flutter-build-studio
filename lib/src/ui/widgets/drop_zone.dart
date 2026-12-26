import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/app_controller.dart';
import '../l10n_ext.dart';
import 'common.dart';

/// Adds the project folders that are dropped on the window.
class DropZone extends StatefulWidget {
  const DropZone({super.key, required this.c, required this.child});
  final AppController c;
  final Widget child;

  @override
  State<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<DropZone> {
  bool over = false;

  Future<void> _drop(List<String> paths) async {
    setState(() => over = false);
    final errors = <String>[];
    for (final path in paths) {
      final e = await widget.c.addProject(path);
      if (e != null) errors.add(e);
    }
    if (!mounted) return;
    if (errors.length < paths.length) widget.c.page.value = 0;
    if (errors.isNotEmpty) await showError(context, context.l.invalidProject, errors.toSet().join('\n\n'));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (_) => setState(() => over = true),
      onDragExited: (_) => setState(() => over = false),
      onDragDone: (d) => _drop([for (final f in d.files) f.path]),
      child: Stack(
        children: [
          widget.child,
          if (over)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: scheme.primary, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.create_new_folder_outlined, size: 72, color: scheme.primary),
                      const SizedBox(height: 12),
                      Text(context.l.dropHere, style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
