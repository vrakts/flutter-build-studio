/// Why `flutter upgrade` stopped. The texts are those of flutter_tools
/// (commands/upgrade.dart), git and flutter.bat.
enum UpgradeProblem {
  /// Files of the SDK were changed.
  localChanges(canForce: true),

  /// The SDK is at a commit that is no release.
  unknownVersion(canForce: true),

  /// `git status` itself failed.
  statusFailed(canForce: true),
  locked(fix: UpgradeFix.removeLock),
  longPaths(fix: UpgradeFix.allowLongPaths),
  notTrusted(fix: UpgradeFix.trustFolder),
  noChannel(fix: UpgradeFix.stableChannel),
  noGit,
  notOfficial,
  network,
  inUse,
  diskFull,
  stopped,
  unknown;

  const UpgradeProblem({this.canForce = false, this.fix});

  /// `--force` skips the check that stopped the upgrade. For every other
  /// problem it would only fail again, or lose files for nothing.
  final bool canForce;

  /// What this app can do about it.
  final UpgradeFix? fix;
}

enum UpgradeFix { removeLock, allowLongPaths, trustFolder, stableChannel }

UpgradeProblem findUpgradeProblem(Iterable<String> lines) {
  // The tool may wrap its messages.
  final text = lines.join(' ').replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  bool has(String pattern) => RegExp(pattern).hasMatch(text);
  // The specific causes first: they also appear inside the general ones.
  if (has('unable to find git in your path|git.{0,40}is not recognized')) return UpgradeProblem.noGit;
  if (has('dubious ownership')) return UpgradeProblem.notTrusted;
  if (has(r'\.lock.{0,4}: file exists|another git process seems')) return UpgradeProblem.locked;
  if (has('filename too long')) return UpgradeProblem.longPaths;
  if (has('checkout has local changes')) return UpgradeProblem.localChanges;
  if (has('unknown flutter tag')) return UpgradeProblem.unknownVersion;
  if (has('not on a release branch')) return UpgradeProblem.noChannel;
  if (has('not tracking any remote|reinstalling flutter may fix')) return UpgradeProblem.notOfficial;
  if (has('no space left|not enough space|disk full')) return UpgradeProblem.diskFull;
  if (has(
    'could not resolve host|unable to access|failed to connect|connection (was )?(timed out|reset|refused|closed)|'
    'socketexception|failed host lookup|rpc failed|early eof|operation timed out',
  )) {
    return UpgradeProblem.network;
  }
  if (has('used by another process|access is denied|permission denied|unable to unlink|unlink of file')) {
    return UpgradeProblem.inUse;
  }
  if (has('could not verify the status of the current flutter checkout')) return UpgradeProblem.statusFailed;
  return UpgradeProblem.unknown;
}
