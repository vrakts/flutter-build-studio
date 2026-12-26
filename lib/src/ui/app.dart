import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../version.dart';
import 'build_actions.dart';
import 'pages/build_page.dart';
import 'pages/doctor_page.dart';
import 'pages/history_page.dart';
import 'pages/settings_page.dart';
import 'widgets/common.dart';
import 'widgets/cpu_bar.dart';
import 'widgets/drop_zone.dart';
import 'l10n_ext.dart';
import 'widgets/spinner.dart';

ThemeData _theme(Color seed, Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b);
  return ThemeData(
    colorScheme: scheme,
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: b == Brightness.dark ? scheme.surface : scheme.surfaceContainerLow,
    cardTheme: CardThemeData(
      elevation: 0,
      color: b == Brightness.dark ? scheme.surfaceContainerLow : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      isDense: true,
    ),
    tooltipTheme: const TooltipThemeData(waitDuration: Duration(milliseconds: 400)),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: b == Brightness.dark ? scheme.surfaceContainerLowest : scheme.surfaceContainer,
    ),
  );
}

class BuildStudioApp extends StatelessWidget {
  const BuildStudioApp({super.key, required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final seed = Color(c.settings.accent);
        return MaterialApp(
          title: 'Flutter Build Studio',
          debugShowCheckedModeBanner: false,
          locale: c.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          themeMode: c.settings.themeMode,
          theme: _theme(seed, Brightness.light),
          darkTheme: _theme(seed, Brightness.dark),
          home: Shell(c: c),
        );
      },
    );
  }
}

class _Page {
  const _Page(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _pages = [
  _Page('Build', Icons.construction_outlined, Icons.construction),
  _Page('doctor', Icons.medical_services_outlined, Icons.medical_services),
  _Page('history', Icons.history, Icons.history),
  _Page('settings', Icons.settings_outlined, Icons.settings),
];

class Shell extends StatefulWidget {
  const Shell({super.key, required this.c});
  final AppController c;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  AppController get c => widget.c;

  void go(int i) => c.page.value = i;

  // Global handler: shortcuts work wherever the focus is (or isn't).
  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    final k = HardwareKeyboard.instance;
    final key = e.logicalKey;
    if (ModalRoute.of(context)?.isCurrent == false) return false; // a dialog is open
    if (key == LogicalKeyboardKey.f5 && k.isShiftPressed) {
      c.cancel();
      return true;
    }
    // Cmd on a Mac, where Ctrl means something else.
    final command = Platform.isMacOS ? k.isMetaPressed : k.isControlPressed;
    if (key == LogicalKeyboardKey.f5 || (command && key == LogicalKeyboardKey.enter)) {
      requestBuild(context, c);
      return true;
    }
    if (command) {
      const digits = [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
      ];
      final i = digits.indexOf(key);
      if (i >= 0) {
        go(i);
        return true;
      }
      if (key == LogicalKeyboardKey.keyO && !c.isLocked) {
        addProjectFlow(context, c);
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _lifecycle = AppLifecycleListener(
      onExitRequested: _onExit,
      // Back from the editor: pubspec.yaml may have changed.
      onResume: () {
        if (c.ready && !c.isLocked) c.refreshProject(save: false);
      },
    );
  }

  late final AppLifecycleListener _lifecycle;
  bool _closing = false;

  Future<AppExitResponse> _onExit() async {
    if (_closing) return AppExitResponse.cancel;
    _closing = true;
    if (c.isLocked && mounted) {
      final ok = await confirm(
        context,
        title: context.l.exitTitle,
        message: context.l.exitMessage,
        ok: context.l.exitOk,
        destructive: true,
        icon: Icons.warning_amber_rounded,
      );
      if (!ok) {
        _closing = false;
        return AppExitResponse.cancel;
      }
    }
    await c.shutdown();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        body: DropZone(
          c: c,
          child: ValueListenableBuilder<int>(
            valueListenable: c.page,
            builder: (context, page, _) => Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      LayoutBuilder(
                        builder: (context, box) {
                          final extended = MediaQuery.sizeOf(context).width >= 1500;
                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: box.maxHeight),
                              child: IntrinsicHeight(
                                child: NavigationRail(
                                  extended: extended,
                                  minExtendedWidth: 200,
                                  labelType: extended
                                      ? NavigationRailLabelType.none
                                      : NavigationRailLabelType.all,
                                  selectedIndex: page,
                                  onDestinationSelected: go,
                                  leading: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: _Logo(extended: extended),
                                  ),
                                  destinations: [
                                    for (final p in _pages)
                                      NavigationRailDestination(
                                        icon: Icon(p.icon),
                                        selectedIcon: Icon(p.selectedIcon),
                                        label: Text(switch (p.label) {
                                          'doctor' => context.l.navDoctor,
                                          'history' => context.l.navHistory,
                                          'settings' => context.l.navSettings,
                                          _ => context.l.navBuild,
                                        }),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: KeyedSubtree(
                            key: ValueKey(page),
                            child: ListenableBuilder(
                              listenable: c,
                              builder: (context, _) => switch (page) {
                                _ when !c.ready => const Center(child: Spinner(size: 32)),
                                0 => BuildPage(c: c),
                                1 => DoctorPage(c: c),
                                2 => HistoryPage(c: c),
                                _ => SettingsPage(c: c),
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBar(c: c),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.extended});
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mark = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.bolt, color: Colors.white),
    );
    if (!extended) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Build Studio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text('for Flutter', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.c});
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final sdk = c.sdk;
        final saved = c.lastSaved;
        final wide = MediaQuery.sizeOf(context).width >= 1200;
        final style = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
        return Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
            border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
          ),
          child: Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: () => c.page.value = 1,
                  child: Row(
                    children: [
                      Icon(
                        c.sdkProbing
                            ? Icons.hourglass_top
                            : sdk?.ok == true
                            ? Icons.check_circle
                            : Icons.error,
                        size: 14,
                        color: sdk?.ok == true ? Colors.green.shade600 : scheme.error,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          c.sdkProbing
                              ? context.l.checkingFlutter
                              : sdk?.ok == true
                              ? 'Flutter ${sdk!.version} · ${sdk.channel} · Dart ${sdk.dartVersion}'
                              : context.l.noSdk,
                          style: style,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (c.newFlutter != null)
                wide
                    ? TextButton.icon(
                        onPressed: () => c.page.value = 1,
                        icon: const Icon(Icons.new_releases_outlined, size: 14),
                        label: Text(
                          context.l.flutterUpdate(c.newFlutter!),
                          style: const TextStyle(fontSize: 12),
                        ),
                      )
                    : IconButton(
                        tooltip: context.l.flutterUpdate(c.newFlutter!),
                        onPressed: () => c.page.value = 1,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        icon: Icon(Icons.new_releases_outlined, size: 16, color: scheme.primary),
                      ),
              const SizedBox(width: 16),
              if (c.isRunning) ...[
                const Spinner(size: 12),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.l.runningStep(c.currentStep >= 0 ? c.steps[c.currentStep].title : '…'),
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const Spacer(),
              CpuBar(c: c),
              const SizedBox(width: 12),
              if (saved != null && wide)
                Tooltip(
                  message: context.l.autosaveTip,
                  child: Row(
                    children: [
                      Icon(Icons.cloud_done_outlined, size: 14, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(context.l.savedAt(hhmm(saved)), style: style),
                    ],
                  ),
                ),
              const SizedBox(width: 16),
              Tooltip(
                message: 'Flutter Build Studio $appVersion · ${c.host.label}',
                child: Text(
                  wide ? 'Build Studio $appVersion · ${c.host.label}' : 'v$appVersion',
                  style: style.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
