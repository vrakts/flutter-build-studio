import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../logic/log_classifier.dart';
import '../../state/app_controller.dart';
import '../../state/log_store.dart';
import 'common.dart';
import '../l10n_ext.dart';

enum _Filter { all, problems, errors }

/// Live, filterable output of the runs.
class Console extends StatefulWidget {
  const Console({super.key, required this.c, required this.stepFilter, required this.onClearStep});
  final AppController c;

  /// Show only the lines of this step (index), or null for all.
  final int? stepFilter;
  final VoidCallback onClearStep;

  @override
  State<Console> createState() => _ConsoleState();
}

class _ConsoleState extends State<Console> {
  _Filter filter = _Filter.all;
  String query = '';
  bool wrap = true;
  final scroll = ScrollController();

  // Filtered lines, cached until something changes.
  List<LogLine> _cache = const [];
  Object? _cacheKey;

  List<LogLine> _visible(LogStore log) {
    final key = (log.revision, filter, query, widget.stepFilter);
    if (key == _cacheKey) return _cache;
    final q = query.toLowerCase();
    _cache = [
      for (final l in log.lines)
        if ((widget.stepFilter == null || (l.step == widget.stepFilter && l.run == log.run)) &&
            switch (filter) {
              _Filter.all => true,
              _Filter.problems => l.level == LogLevel.error || l.level == LogLevel.warning,
              _Filter.errors => l.level == LogLevel.error,
            } &&
            (q.isEmpty || l.text.toLowerCase().contains(q)))
          l,
    ];
    _cacheKey = key;
    return _cache;
  }

  Color _color(LogLevel level, ColorScheme s, bool dark) => switch (level) {
    LogLevel.error => dark ? const Color(0xFFFF7B72) : const Color(0xFFC62828),
    LogLevel.warning => dark ? const Color(0xFFE3B341) : const Color(0xFFB26A00),
    LogLevel.success => dark ? const Color(0xFF56D364) : const Color(0xFF2E7D32),
    LogLevel.command => dark ? const Color(0xFF79C0FF) : const Color(0xFF0B5CAD),
    LogLevel.dim => s.onSurfaceVariant.withValues(alpha: 0.7),
    LogLevel.normal => s.onSurface,
  };

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final log = widget.c.log;
    final compact = widget.c.settings.compactConsole;
    final stepName = widget.stepFilter != null && widget.stepFilter! < widget.c.steps.length
        ? widget.c.steps[widget.stepFilter!].title
        : null;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            child: LayoutBuilder(
              builder: (context, box) {
                final roomy = box.maxWidth > 700;
                return Row(
                  children: [
                    Icon(Icons.terminal, size: 18, color: scheme.primary),
                    if (roomy) ...[
                      const SizedBox(width: 8),
                      Text(
                        context.l.console,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(width: 10),
                    SegmentedButton<_Filter>(
                      style: const ButtonStyle(
                        visualDensity: VisualDensity(horizontal: -3, vertical: -3),
                        textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12.5)),
                      ),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: _Filter.all, label: Text(context.l.filterAll)),
                        ButtonSegment(
                          value: _Filter.problems,
                          label: roomy ? Text(context.l.filterProblems) : null,
                          icon: roomy ? null : const Icon(Icons.warning_amber_rounded, size: 16),
                          tooltip: context.l.filterProblemsTip,
                        ),
                        ButtonSegment(
                          value: _Filter.errors,
                          label: roomy ? Text(context.l.filterErrors) : null,
                          icon: roomy ? null : const Icon(Icons.error_outline, size: 16),
                          tooltip: context.l.filterErrorsTip,
                        ),
                      ],
                      selected: {filter},
                      onSelectionChanged: (s) => setState(() => filter = s.first),
                    ),
                    if (stepName != null) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: InputChip(
                          label: Text(stepName, overflow: TextOverflow.ellipsis),
                          avatar: const Icon(Icons.filter_alt, size: 16),
                          onDeleted: widget.onClearStep,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: TextField(
                          onChanged: (v) => setState(() => query = v),
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: context.l.search,
                            prefixIcon: const Icon(Icons.search, size: 18),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: wrap ? context.l.noWrap : context.l.wrapLines,
                      isSelected: wrap,
                      icon: const Icon(Icons.wrap_text, size: 20),
                      onPressed: () => setState(() => wrap = !wrap),
                    ),
                    PopupMenuButton<String>(
                      tooltip: context.l.actions,
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (v) {
                        switch (v) {
                          case 'copy':
                            final lines = _visible(log);
                            Clipboard.setData(ClipboardData(text: lines.map((l) => l.text).join('\n')));
                            toast(context, context.l.linesCopied(lines.length));
                          case 'save':
                            _saveLog(context);
                          case 'clear':
                            log.clear();
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'copy',
                          child: ListTile(
                            dense: true,
                            leading: Icon(Icons.copy_all_outlined),
                            title: Text(context.l.copyVisible),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'save',
                          child: ListTile(
                            dense: true,
                            leading: Icon(Icons.save_alt),
                            title: Text(context.l.saveToFile),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'clear',
                          enabled: !widget.c.isBusy,
                          child: ListTile(
                            dense: true,
                            leading: Icon(Icons.delete_sweep_outlined),
                            title: Text(context.l.clear),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
          Expanded(
            child: Container(
              color: dark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB),
              child: ListenableBuilder(
                listenable: log,
                builder: (context, _) {
                  final lines = _visible(log);
                  if (lines.isEmpty) {
                    return Center(
                      child: Text(
                        log.lines.isEmpty ? context.l.outputAppearsHere : context.l.noLineMatches,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    );
                  }
                  final style = monoStyle(context, size: compact ? 11.5 : 12.5);
                  // Reversed: newest at the bottom, and the view sticks to it.
                  final list = ListView.builder(
                    controller: scroll,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: lines.length,
                    itemBuilder: (context, i) {
                      final l = lines[lines.length - 1 - i];
                      return Text(
                        l.text.isEmpty ? ' ' : l.text,
                        softWrap: wrap,
                        overflow: wrap ? null : TextOverflow.fade,
                        maxLines: wrap ? null : 1,
                        style: style.copyWith(
                          color: _color(l.level, scheme, dark),
                          fontWeight: l.level == LogLevel.command ? FontWeight.w700 : null,
                        ),
                      );
                    },
                  );
                  return SelectionArea(
                    child: Scrollbar(controller: scroll, child: list),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLog(BuildContext context) async {
    final stamp = DateTime.now().toIso8601String().substring(0, 19).replaceAll(':', '-');
    final loc = await getSaveLocation(
      suggestedName: 'build-log-$stamp.txt',
      acceptedTypeGroups: [
        XTypeGroup(label: context.l.textFiles, extensions: const ['txt', 'log']),
      ],
      confirmButtonText: context.l.save,
    );
    if (loc == null) return;
    await File(loc.path).writeAsString(widget.c.log.asText());
    if (context.mounted) toast(context, context.l.savedTo(loc.path));
  }
}
