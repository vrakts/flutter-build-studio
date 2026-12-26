import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../models/app_settings.dart';
import '../../services/system_shell.dart';
import '../../services/notifier.dart';
import '../../state/app_controller.dart';
import '../../version.dart';
import '../widgets/common.dart';
import '../l10n_ext.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final s = c.settings;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  title: context.l.appearance,
                  icon: Icons.palette_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l.language, style: TextStyle(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'system',
                            label: Text(context.l.langSystem),
                            icon: const Icon(Icons.language),
                          ),
                          const ButtonSegment(value: 'el', label: Text('Ελληνικά')),
                          const ButtonSegment(value: 'en', label: Text('English')),
                        ],
                        selected: {s.language},
                        onSelectionChanged: (v) => c.updateSettings((s) => s.language = v.first),
                      ),
                      const SizedBox(height: 16),
                      Text(context.l.theme, style: TextStyle(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(context.l.themeSystem),
                            icon: const Icon(Icons.brightness_auto),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(context.l.themeLight),
                            icon: const Icon(Icons.light_mode),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(context.l.themeDark),
                            icon: const Icon(Icons.dark_mode),
                          ),
                        ],
                        selected: {s.themeMode},
                        onSelectionChanged: (v) => c.updateSettings((s) => s.themeMode = v.first),
                      ),
                      const SizedBox(height: 16),
                      Text(context.l.color, style: TextStyle(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (final a in accentColors)
                            InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => c.updateSettings((s) => s.accent = a),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(a),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: s.accent == a ? scheme.onSurface : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: s.accent == a
                                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                                    : null,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l.compactConsole),
                        value: s.compactConsole,
                        onChanged: (v) => c.updateSettings((s) => s.compactConsole = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: context.l.execution,
                  icon: Icons.play_circle_outline,
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l.stopOnError),
                        subtitle: Text(context.l.stopOnErrorSub),
                        value: s.stopOnError,
                        onChanged: (v) => c.updateSettings((s) => s.stopOnError = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l.soundOnFinish),
                        value: s.soundOnFinish,
                        onChanged: (v) => c.updateSettings((s) => s.soundOnFinish = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l.notifySetting),
                        subtitle: Text(context.l.notifySettingSub),
                        value: s.notifyOnFinish,
                        onChanged: (v) async {
                          c.updateSettings((s) => s.notifyOnFinish = v);
                          if (v && await Notifier.blocked() && context.mounted) {
                            toast(context, context.l.notifyBlocked, error: true);
                          }
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l.checkUpdatesSetting),
                        subtitle: Text(context.l.checkUpdatesSettingSub),
                        value: s.checkUpdates,
                        onChanged: (v) => c.updateSettings((s) => s.checkUpdates = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: context.l.data,
                  subtitle: context.l.dataSub,
                  icon: Icons.save_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FutureBuilder<String>(
                        future: c.store.path,
                        builder: (context, snap) => SelectableText(
                          snap.data ?? '…',
                          style: monoStyle(context, size: 12, color: scheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async => SystemShell.reveal(p.dirname(await c.store.path)),
                            icon: const Icon(Icons.folder_open, size: 18),
                            label: Text(context.l.openFolder),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _export(context),
                            icon: const Icon(Icons.upload_file, size: 18),
                            label: Text(context.l.exportSettings),
                          ),
                          OutlinedButton.icon(
                            onPressed: c.isBusy ? null : () => _import(context),
                            icon: const Icon(Icons.download, size: 18),
                            label: Text(context.l.importSettings),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: scheme.error),
                            onPressed: c.isBusy ? null : () => _reset(context),
                            icon: const Icon(Icons.restart_alt, size: 18),
                            label: Text(context.l.resetAll),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: context.l.shortcuts,
                  icon: Icons.keyboard_outlined,
                  child: Column(
                    children: [
                      _Key(context.l.keysBuild.replaceFirst('Ctrl+', commandKey), 'Build'),
                      _Key('Shift+F5', context.l.stop),
                      _Key('${commandKey}1 … ${commandKey}4', context.l.switchPage),
                      _Key('${commandKey}O', context.l.fixAddProject),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Flutter Build Studio $appVersion · ${c.host.label}',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Flutter Build Studio',
                      applicationVersion: appVersion,
                      applicationLegalese: context.l.licensesNote,
                    ),
                    child: Text(context.l.licenses),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context) async {
    final loc = await getSaveLocation(
      suggestedName: 'build-studio-settings.json',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'JSON', extensions: ['json']),
      ],
    );
    if (loc == null) return;
    await File(loc.path).writeAsString(const JsonEncoder.withIndent('  ').convert(c.settings.toJson()));
    if (context.mounted) toast(context, context.l.exportedTo(loc.path));
  }

  Future<void> _import(BuildContext context) async {
    final f = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'JSON', extensions: ['json']),
      ],
    );
    if (f == null) return;
    try {
      final json = jsonDecode(await File(f.path).readAsString()) as Map<String, dynamic>;
      final imported = AppSettings.fromJson(json);
      if (!context.mounted) return;
      final ok = await confirm(
        context,
        title: context.l.importSettings,
        message: context.l.importMsg(imported.projects.length, imported.history.length),
        ok: context.l.import,
      );
      if (!ok) return;
      await c.replaceSettings(imported);
      if (context.mounted) toast(context, context.l.settingsLoaded);
    } catch (e) {
      if (context.mounted) await showError(context, context.l.invalidFile, '$e');
    }
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await confirm(
      context,
      title: context.l.resetAll,
      message: context.l.resetMsg,
      ok: context.l.reset,
      destructive: true,
      icon: Icons.restart_alt,
    );
    if (!ok) return;
    await c.replaceSettings(AppSettings());
  }
}

/// The key for shortcuts, as each system writes it.
final commandKey = Platform.isMacOS ? '⌘' : 'Ctrl+';

class _Key extends StatelessWidget {
  const _Key(this.keys, this.action);
  final String keys;
  final String action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(width: 180, child: Text(keys, style: monoStyle(context, size: 12.5))),
        Text(action),
      ],
    ),
  );
}
