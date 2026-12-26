import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../logic/log_classifier.dart';
import '../logic/signing.dart';
import '../services/android_device.dart';
import '../state/app_controller.dart';
import 'l10n_ext.dart';
import 'widgets/common.dart';
import 'widgets/spinner.dart';

/// The APKs of the last run that still exist. A copy in the output folder
/// stands in for one that `flutter clean` deleted.
List<String> apksOf(AppController c) {
  final copies = {for (final e in c.exported) e.source.path: e.path};
  return [
    for (final a in c.artifacts)
      if (a.targetId == 'apk' && !a.symbols)
        if (File(a.path).existsSync())
          a.path
        else if (File(copies[a.path] ?? '').existsSync())
          copies[a.path]!,
  ];
}

/// Installs the last APK on a connected phone and opens it.
Future<void> installFlow(BuildContext context, AppController c, {AndroidInstaller? installer}) async {
  final l = context.l;
  final apks = apksOf(c);
  if (apks.isEmpty) return showError(context, l.installFailed, l.apkGone);
  if (installer == null) {
    final sdk = findAndroidSdk(c.run?.projectPath);
    if (sdk == null) return showError(context, l.noAndroidSdkTitle, l.noAndroidSdkMsg);
    installer = AndroidInstaller(sdk);
  }
  final adb = installer;
  try {
    final device = await _chooseDevice(context, adb);
    if (device == null || !context.mounted) return;

    final abis = await adb.abis(device.serial);
    if (!context.mounted) return;
    final apk = pickApk(apks, abis);
    if (apk == null) return await showError(context, l.installFailed, l.noApkForDevice(abis.join(', ')));

    final package = await adb.packageOf(apk);
    final installed = package != null && await adb.isInstalled(device.serial, package);
    if (!context.mounted) return;

    final debugKey = installed && await signingKeyOf(apk) == SigningKey.debug;
    if (!context.mounted) return;
    if (debugKey) {
      final choice = await _askDebugKey(context, device.model);
      if (choice == null || !context.mounted) return;
      if (choice == _DebugChoice.remove && !await _uninstall(context, c, adb, device, package)) return;
      if (!context.mounted) return;
    }

    c.log.add('📱 ${l.installing(device.model)} ${p.basename(apk)}', level: LogLevel.command);
    var result = await _busy(context, l.installing(device.model), adb.install(device.serial, apk));
    c.log.add(result.output);
    if (!context.mounted) return;
    if (result.needsUninstall && package != null) {
      final ok = await confirm(
        context,
        title: l.mustUninstallTitle,
        message: result.error == InstallError.otherKey
            ? l.mustUninstallKey(device.model)
            : l.mustUninstallDowngrade(device.model),
        ok: l.deleteAndInstall,
        destructive: true,
        icon: Icons.warning_amber_rounded,
      );
      if (!ok || !context.mounted) return;
      if (!await _uninstall(context, c, adb, device, package) || !context.mounted) return;
      result = await _busy(context, l.installing(device.model), adb.install(device.serial, apk));
      c.log.add(result.output);
      if (!context.mounted) return;
    }
    if (!result.ok) {
      final reason = switch (result.error!) {
        InstallError.wrongAbi => l.instWrongAbi,
        InstallError.storage => l.instStorage,
        InstallError.refused => l.instRefused,
        InstallError.unsigned => l.instUnsigned,
        InstallError.otherKey => l.mustUninstallKey(device.model),
        InstallError.downgrade => l.mustUninstallDowngrade(device.model),
        InstallError.other => '',
      };
      return await showError(context, l.installFailed, '$reason\n\n${result.output}'.trim());
    }
    final opened = package != null && await adb.launch(device.serial, package);
    if (!context.mounted) return;
    toast(context, opened ? l.installedAndRunning(device.model) : l.installedNotRunning(device.model));
  } catch (e) {
    if (context.mounted) await showError(context, l.installFailed, '$e');
  }
}

Future<bool> _uninstall(
  BuildContext context,
  AppController c,
  AndroidInstaller adb,
  AndroidDevice device,
  String package,
) async {
  final done = await adb.uninstall(device.serial, package);
  c.log.add('🗑 $package: ${done ? 'OK' : '✗'}', level: done ? LogLevel.normal : LogLevel.error);
  if (!done && context.mounted) await showError(context, context.l.installFailed, context.l.uninstallFailed);
  return done;
}

Future<AndroidDevice?> _chooseDevice(BuildContext context, AndroidInstaller adb) async {
  while (true) {
    final all = await adb.devices();
    if (!context.mounted) return null;
    final l = context.l;
    final ready = all.where((d) => d.ready).toList();
    if (ready.length == 1) return ready.single;
    if (ready.isEmpty) {
      final waiting = all.where((d) => d.state == 'unauthorized').firstOrNull;
      final again = await confirm(
        context,
        title: l.noDeviceTitle,
        message: waiting == null ? l.noDeviceMsg : l.deviceUnauthorized(waiting.model),
        ok: l.retry,
        icon: Icons.phonelink_off,
      );
      if (!again || !context.mounted) return null;
      continue;
    }
    return showDialog<AndroidDevice>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.chooseDevice),
        children: [
          for (final d in ready)
            ListTile(
              leading: Icon(d.isEmulator ? Icons.computer : Icons.phone_android),
              title: Text(d.model),
              subtitle: Text(d.serial),
              onTap: () => Navigator.pop(ctx, d),
            ),
        ],
      ),
    );
  }
}

enum _DebugChoice { remove, keep }

Future<_DebugChoice?> _askDebugKey(BuildContext context, String device) => showDialog<_DebugChoice>(
  context: context,
  builder: (ctx) {
    final l = ctx.l;
    return AlertDialog(
      icon: Icon(Icons.key_off_outlined, color: Colors.orange.shade700),
      title: Text(l.debugKeyTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(child: Text(l.debugKeyMsg(device))),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        OutlinedButton(onPressed: () => Navigator.pop(ctx, _DebugChoice.keep), child: Text(l.tryKeepData)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
          onPressed: () => Navigator.pop(ctx, _DebugChoice.remove),
          child: Text(l.deleteAndInstall),
        ),
      ],
    );
  },
);

/// Shows a small progress dialog while [work] runs.
Future<T> _busy<T>(BuildContext context, String text, Future<T> work) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Spinner(size: 32),
            const SizedBox(width: 20),
            Flexible(child: Text(text)),
          ],
        ),
      ),
    ),
  );
  navigator.push(route);
  try {
    return await work;
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

/// The program inside a Windows build folder.
String? findExe(String folder, [String? projectPath]) {
  try {
    final wanted = projectPath == null
        ? null
        : RegExp(
            r'set\(BINARY_NAME\s+"([^"]+)"\)',
          ).firstMatch(File(p.join(projectPath, 'windows', 'CMakeLists.txt')).readAsStringSync())?.group(1);
    if (wanted != null && File(p.join(folder, '$wanted.exe')).existsSync()) {
      return p.join(folder, '$wanted.exe');
    }
  } catch (_) {}
  try {
    for (final f in Directory(folder).listSync()) {
      if (f is File && f.path.toLowerCase().endsWith('.exe')) return f.path;
    }
  } catch (_) {}
  return null;
}

/// Starts the program that was just built for Windows.
Future<void> runWindowsBuild(BuildContext context, AppController c) async {
  final folder = c.artifacts.where((a) => a.targetId == 'windows' && !a.symbols).firstOrNull;
  final exe = folder == null ? null : findExe(folder.path, c.run?.projectPath);
  if (exe == null) return showError(context, context.l.runApp, context.l.noExe);
  try {
    // Detached: it stays open when this app closes.
    await Process.start(exe, const [], workingDirectory: p.dirname(exe), mode: ProcessStartMode.detached);
  } catch (e) {
    if (context.mounted) await showError(context, context.l.runApp, '$e');
  }
}
