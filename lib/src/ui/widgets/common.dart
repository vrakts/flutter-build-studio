import 'dart:io';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n_ext.dart';

/// Monospace fonts available on each desktop.
const monoFonts = [
  'Cascadia Mono',
  'Consolas',
  'Menlo',
  'SF Mono',
  'DejaVu Sans Mono',
  'Liberation Mono',
  'monospace',
];

TextStyle monoStyle(BuildContext context, {double size = 12.5, Color? color}) => TextStyle(
  fontFamily: monoFonts.first,
  fontFamilyFallback: monoFonts.sublist(1),
  fontSize: size,
  height: 1.45,
  color: color,
);

/// A titled, rounded panel.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.trailing,
    this.subtitle,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

/// A text field whose text follows [value] when it changes from outside
/// (e.g. switching project), without fighting the user while typing.
class SyncedTextField extends StatefulWidget {
  const SyncedTextField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.helper,
    this.maxLines = 1,
    this.minLines,
    this.mono = false,
    this.suffix,
    this.prefixIcon,
    this.keyboardType,
    this.errorText,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? hint;
  final String? helper;
  final int? maxLines;
  final int? minLines;
  final bool mono;
  final Widget? suffix;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final String? errorText;

  @override
  State<SyncedTextField> createState() => _SyncedTextFieldState();
}

class _SyncedTextFieldState extends State<SyncedTextField> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(SyncedTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != controller.text) {
      controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: widget.onChanged,
    maxLines: widget.maxLines,
    minLines: widget.minLines,
    keyboardType: widget.keyboardType,
    style: widget.mono ? monoStyle(context, size: 13) : null,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      helperText: widget.helper,
      helperMaxLines: 3,
      errorText: widget.errorText,
      suffixIcon: widget.suffix,
      prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon, size: 18),
    ),
  );
}

/// Small rounded label.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.color, this.tooltip});
  final String text;
  final IconData? icon;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.onSurfaceVariant;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: c), const SizedBox(width: 4)],
          Text(
            text,
            style: TextStyle(fontSize: 12, color: c, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip!, child: pill);
  }
}

// ------------------------------------------------------------ Dialogs

Future<String?> pickDirectory({String? initial, String? title}) =>
    getDirectoryPath(initialDirectory: initial != null && Directory(initial).existsSync() ? initial : null);

Future<String?> pickFile({String? initial, List<String>? extensions, String label = '*'}) async {
  final f = await openFile(
    initialDirectory: initial != null && Directory(initial).existsSync() ? initial : null,
    acceptedTypeGroups: [XTypeGroup(label: label, extensions: extensions)],
  );
  return f?.path;
}

Future<String?> pickFlutterExe() =>
    pickFile(label: 'flutter', extensions: Platform.isWindows ? const ['bat', 'exe'] : null);

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String? ok,
  bool destructive = false,
  IconData icon = Icons.help_outline,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(icon),
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(child: Text(message)),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l.cancel)),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: scheme.error) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ok ?? ctx.l.continueLabel),
        ),
      ],
    ),
  );
  return r ?? false;
}

Future<void> showError(BuildContext context, String title, String message) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    icon: Icon(Icons.error_outline, color: Theme.of(ctx).colorScheme.error),
    title: Text(title),
    content: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SingleChildScrollView(child: Text(message)),
    ),
    actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l.ok))],
  ),
);

void toast(BuildContext context, String message, {bool error = false}) {
  final scheme = Theme.of(context).colorScheme;
  final side = math.max(16.0, (MediaQuery.sizeOf(context).width - 520) / 2);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        // Above the status bar: the CPU load must always show.
        margin: EdgeInsets.fromLTRB(side, 0, side, 44),
        backgroundColor: error ? scheme.error : null,
      ),
    );
}
