// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get errNoSdk =>
      'Flutter SDK not found. Put flutter on your PATH or pick the executable in Diagnostics.';

  @override
  String get fixPickSdk => 'Choose SDK';

  @override
  String get errNoProject => 'No project selected.';

  @override
  String get fixAddProject => 'Add project';

  @override
  String get errNoPubspec => 'The folder is not a Flutter project: pubspec.yaml is missing.';

  @override
  String errBadPubspec(String detail) {
    return 'Error in pubspec.yaml: $detail';
  }

  @override
  String get errNotFlutter => 'This is a Dart project, not a Flutter one (no flutter sdk in dependencies).';

  @override
  String get errNothingSelected => 'Nothing selected: choose a preparation step or a platform to build.';

  @override
  String get fixRemove => 'Remove';

  @override
  String errWrongHost(String target, String host, String hosts) {
    return '$target: cannot be built on $host. Only supported on $hosts.';
  }

  @override
  String errMissingDir(String target, String dir) {
    return '$target: the project has no \"$dir/\" folder.';
  }

  @override
  String fixAddPlatform(String dir) {
    return 'Add $dir';
  }

  @override
  String errModeUnsupported(String target, String mode, String modes) {
    return '$target: $mode builds are not supported (only $modes).';
  }

  @override
  String errBuildNumber(String value) {
    return 'The build number must be a whole number (now: \"$value\").';
  }

  @override
  String warnBuildName(String value) {
    return 'Version \"$value\" is not in the form 1.2.3. Some platforms may reject it.';
  }

  @override
  String get warnObfuscateDebug => 'Obfuscation does not apply to Debug builds; it will be ignored.';

  @override
  String get infoObfuscateWeb => 'Obfuscation is not supported on the Web; it will be ignored.';

  @override
  String errDefine(String value) {
    return 'Invalid dart-define \"$value\": use KEY=value.';
  }

  @override
  String errDefineFile(String path) {
    return 'dart-define file not found: $path';
  }

  @override
  String errEntryFile(String path) {
    return 'Entry point not found: $path';
  }

  @override
  String get infoFlavor => 'Flavors only apply to Android, iOS and macOS; it will be ignored.';

  @override
  String get infoSplitPerAbi => '\"APK per architecture\" only applies to Android APK.';

  @override
  String get infoWebOptions => 'Web options (WASM, base href) only apply to the Web.';

  @override
  String get errBaseHref => 'The base href must start and end with \"/\" (e.g. /app/).';

  @override
  String get infoCleanOnly => 'flutter clean without a build just deletes the build folder.';

  @override
  String durSeconds(int s) {
    return '$s s';
  }

  @override
  String durMinutes(int m, String ss) {
    return '$m:$ss min';
  }

  @override
  String durHours(int h, int m) {
    return '$h h $m min';
  }

  @override
  String logSaveFailed(String error) {
    return 'Could not save settings: $error';
  }

  @override
  String errAddProject(String path) {
    return 'The folder has no pubspec.yaml, so it is not a Flutter project:\n$path';
  }

  @override
  String errCannotStart(String reason) {
    return 'Cannot start: $reason';
  }

  @override
  String logStepCancelled(String step) {
    return '$step: stopped';
  }

  @override
  String logStepFailed(String step, int code, String time) {
    return '$step: failed with exit code $code ($time)';
  }

  @override
  String logRunDone(String time) {
    return 'Finished in $time';
  }

  @override
  String logRunCancelled(String time) {
    return 'Stopped after $time';
  }

  @override
  String logRunFailed(String time) {
    return 'Finished with errors in $time';
  }

  @override
  String get logStopping => 'Stopping…';

  @override
  String exportProgress(String name) {
    return 'Copying $name…';
  }

  @override
  String exportDone(int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files copied to $path',
      one: '1 file copied to $path',
    );
    return '$_temp0';
  }

  @override
  String exportFailed(String error) {
    return 'Copy failed: $error';
  }

  @override
  String doctorExitCode(int code) {
    return 'flutter doctor exited with code $code.';
  }

  @override
  String toolAddPlatform(String dir) {
    return 'Add platform $dir';
  }

  @override
  String get subWindows => 'Windows .exe app';

  @override
  String get subLinux => 'Executable bundle';

  @override
  String get subMacos => 'macOS .app';

  @override
  String get subApk => 'For direct install';

  @override
  String get subAab => 'For Google Play';

  @override
  String get subIos => 'Unsigned .app';

  @override
  String get subIpa => 'For the App Store';

  @override
  String get subWeb => 'Static website';

  @override
  String get prepDoctor => 'Check the SDK setup';

  @override
  String get prepClean => 'Delete old builds';

  @override
  String get prepPubGet => 'Fetch packages';

  @override
  String get prepPubUpgrade => 'Upgrade packages';

  @override
  String get prepAnalyze => 'Static code analysis';

  @override
  String get prepTest => 'Run the tests';

  @override
  String get sdkNotFound => 'flutter was not found.';

  @override
  String sdkMissingFile(String path) {
    return 'File does not exist: $path';
  }

  @override
  String sdkBadResponse(String detail) {
    return 'flutter did not answer correctly ($detail).';
  }

  @override
  String sdkFailed(String detail) {
    return 'Could not run flutter: $detail';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get ok => 'OK';

  @override
  String tileOnlyOn(String hosts) {
    return 'Only on $hosts';
  }

  @override
  String tileWrongHostTip(String target, String host, String hosts) {
    return '$target: cannot be built on $host. Needs $hosts.';
  }

  @override
  String tileMissingDir(String dir) {
    return 'No $dir/ folder';
  }

  @override
  String tileMissingDirTip(String dir) {
    return 'The project has no $dir/ folder. Select it and press \"Add\" in the messages below.';
  }

  @override
  String get busyAlready => 'A task is already running.';

  @override
  String get cannotStart => 'Cannot start';

  @override
  String get noTargetBuildable => 'None of the platforms can be built';

  @override
  String get unavailableTargets => 'Unavailable platforms';

  @override
  String get onlyPrepWillRun => 'Only the preparation steps will run.';

  @override
  String continueOnlyWith(String names) {
    return 'Continue with only: $names?';
  }

  @override
  String get continueWithout => 'Continue without them';

  @override
  String get commandsTitle => 'Commands that will run';

  @override
  String get nothing => '(nothing)';

  @override
  String get copy => 'Copy';

  @override
  String get commandsCopied => 'Commands copied.';

  @override
  String get close => 'Close';

  @override
  String get invalidProject => 'Invalid project';

  @override
  String get addPlatformTitle => 'Add platform';

  @override
  String addPlatformMessage(String dir) {
    return 'This will run:\n\nflutter create --platforms=$dir .\n\nIt adds the $dir/ folder to the project without touching your code (it may update files such as .metadata).';
  }

  @override
  String get add => 'Add';

  @override
  String get navBuild => 'Build';

  @override
  String get navDoctor => 'Diagnostics';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get checkingFlutter => 'Checking Flutter…';

  @override
  String get noSdk => 'No Flutter SDK';

  @override
  String runningStep(String step) {
    return 'Running: $step';
  }

  @override
  String get autosaveTip => 'Settings are saved automatically';

  @override
  String savedAt(String time) {
    return 'Saved $time';
  }

  @override
  String get console => 'Console';

  @override
  String get filterAll => 'All';

  @override
  String get filterProblems => 'Problems';

  @override
  String get filterProblemsTip => 'Warnings and errors';

  @override
  String get filterErrors => 'Errors';

  @override
  String get filterErrorsTip => 'Errors only';

  @override
  String get search => 'Search…';

  @override
  String get noWrap => 'Don\'t wrap lines';

  @override
  String get wrapLines => 'Wrap lines';

  @override
  String get actions => 'Actions';

  @override
  String linesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count lines.',
      one: 'Copied 1 line.',
    );
    return '$_temp0';
  }

  @override
  String get copyVisible => 'Copy visible lines';

  @override
  String get saveToFile => 'Save to file…';

  @override
  String get clear => 'Clear';

  @override
  String get outputAppearsHere => 'Output will appear here.';

  @override
  String get noLineMatches => 'No lines match.';

  @override
  String get textFiles => 'Text';

  @override
  String get save => 'Save';

  @override
  String savedTo(String path) {
    return 'Saved: $path';
  }

  @override
  String get stateIdle => 'Waiting';

  @override
  String get stateRunning => 'Running';

  @override
  String get stateSucceeded => 'Succeeded';

  @override
  String get stateFailed => 'Failed';

  @override
  String get stateCancelled => 'Stopped';

  @override
  String get nothingRunYet => 'Nothing has run yet';

  @override
  String get pickAndPressBuild => 'Pick platforms and press Build (F5).';

  @override
  String stepOf(int n, int total, String step) {
    return 'Step $n/$total: $step';
  }

  @override
  String get stepFilterTip => 'Click to show only this step\'s output';

  @override
  String exitCode(int code) {
    return 'Exit code: $code';
  }

  @override
  String get results => 'Results';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file');
    return '$_temp0';
  }

  @override
  String get collectNow => 'Collect to output folder';

  @override
  String get collectAgain => 'Collect again';

  @override
  String get outputFolderLabel => 'Output folder';

  @override
  String get notCollectedYet =>
      'The files are still in the project\'s build folder. Press \"Collect\" to copy them to the output folder with clean names.';

  @override
  String get openFolder => 'Open folder';

  @override
  String get inBuildFolder => 'in build/';

  @override
  String get showInFolder => 'Show in folder';

  @override
  String get copyPath => 'Copy path';

  @override
  String get pathCopied => 'Path copied.';

  @override
  String get open => 'Open';

  @override
  String get outputSectionTitle => 'Output folder';

  @override
  String get outputSectionSubtitle => 'All builds are gathered here, with clear names per platform';

  @override
  String get outputFolderDefault => 'Default: the dist folder inside the project';

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get autoCollect => 'Collect automatically after every build';

  @override
  String get autoCollectSub => 'Otherwise with the \"Collect\" button in the results';

  @override
  String get versionFolder => 'Sub-folder per version';

  @override
  String get versionFolderSub => 'e.g. dist/my_app-1.2.0/: older versions stay as they are';

  @override
  String get zipFolders => 'Zip folders';

  @override
  String get zipFoldersSub =>
      'Windows, Linux, Web and .app builds are folders and become one .zip. APK, AAB and IPA are already files and are copied as they are.';

  @override
  String get exampleResult => 'Example result:';

  @override
  String get platforms => 'Platforms';

  @override
  String platformsSub(String host) {
    return 'What to build on this computer ($host)';
  }

  @override
  String get preparation => 'Preparation';

  @override
  String get preparationSub => 'Runs before the builds, in this order';

  @override
  String get quickSelect => 'Quick select';

  @override
  String get selAvailable => 'All available';

  @override
  String get selDesktop => 'This computer\'s desktop';

  @override
  String get selStores => 'For stores (AAB/IPA)';

  @override
  String get selNone => 'None';

  @override
  String get onlyInteger => 'Whole numbers only';

  @override
  String get modeAndVersion => 'Mode & version';

  @override
  String get buildNameLabel => 'Version (build name)';

  @override
  String get emptyFromPubspec => 'Empty = from pubspec';

  @override
  String get buildNumberLabel => 'Build number';

  @override
  String get increment => 'Increase by 1';

  @override
  String get advanced => 'Advanced options';

  @override
  String get advancedNone => 'Obfuscation, dart-define, flavors, web…';

  @override
  String advancedActive(int count) {
    return '$count active';
  }

  @override
  String get obfuscate => 'Obfuscate Dart code';

  @override
  String get obfuscateSub => '--obfuscate, keeping the symbols (not on the Web)';

  @override
  String get symbolsFolder => 'Debug symbols folder';

  @override
  String get definesLabel => 'dart-define (one KEY=value per line)';

  @override
  String get defineFileLabel => 'dart-define file (.json / .env)';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get flavorHint => 'e.g. production';

  @override
  String get entryFile => 'Entry point';

  @override
  String get splitPerAbi => 'APK per architecture';

  @override
  String get splitPerAbiSub => '--split-per-abi: smaller APK files';

  @override
  String get wasm => 'Web in WebAssembly';

  @override
  String get extraArgs => 'Extra arguments for every build';

  @override
  String get verbose => 'Verbose output (-v)';

  @override
  String get allReady => 'Ready to build.';

  @override
  String get stopButton => 'Stop  (Shift+F5)';

  @override
  String buildButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count steps', one: '1 step');
    return 'Build  ·  $_temp0';
  }

  @override
  String get previewCommands => 'Preview commands';

  @override
  String get openBuildFolder => 'Open build folder';

  @override
  String lastTime(String time) {
    return 'The same build last time: $time';
  }

  @override
  String errorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count errors', one: '1 error');
    return '$_temp0';
  }

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count notes', one: '1 note');
    return '$_temp0';
  }

  @override
  String get less => 'Less';

  @override
  String get tabSettings => 'Settings';

  @override
  String get tabRun => 'Run';

  @override
  String get changeProject => 'Switch project';

  @override
  String get addProjectEllipsis => 'Add project…';

  @override
  String folderExists(String dir) {
    return 'The $dir/ folder exists';
  }

  @override
  String get refreshProject => 'Reload project details';

  @override
  String get terminalHere => 'Terminal here';

  @override
  String get more => 'More';

  @override
  String get removeFromList => 'Remove from list';

  @override
  String get removeFromListMsg =>
      'The project and its settings will be removed from Build Studio. Its files on disk are not touched.';

  @override
  String get welcomeTitle => 'Welcome to Build Studio';

  @override
  String get welcomeText =>
      'Add the folder of a Flutter project (where pubspec.yaml is) to build it for Windows, Android, Web and other platforms in one click.';

  @override
  String get noSdkSeeDoctor => 'No Flutter SDK found: see Diagnostics';

  @override
  String get sdkOk => 'OK';

  @override
  String get sdkMissing => 'Not found';

  @override
  String get executable => 'Executable';

  @override
  String get version => 'Version';

  @override
  String get channel => 'Channel';

  @override
  String get autoDetect => 'Detect automatically';

  @override
  String get chooseExe => 'Choose executable…';

  @override
  String get recheck => 'Check again';

  @override
  String get sdkFolder => 'SDK folder';

  @override
  String get doctorIntro => 'Checks that everything each platform needs is installed';

  @override
  String lastCheck(String time) {
    return 'Last check: $time';
  }

  @override
  String get copyReport => 'Copy report';

  @override
  String get reportCopied => 'Report copied.';

  @override
  String get stop => 'Stop';

  @override
  String get run => 'Run';

  @override
  String get again => 'Again';

  @override
  String get doctorWait => 'The check can take up to a minute…';

  @override
  String get doctorPress => 'Press \"Run\" to check your setup.';

  @override
  String get hideFullOutput => 'Hide full output';

  @override
  String get fullOutput => 'Full output';

  @override
  String get doctorAllGood => 'No issues found.';

  @override
  String doctorIssues(int issues, int total) {
    return 'Issues in $issues of $total categories. The related platforms may not build.';
  }

  @override
  String get runs => 'Runs';

  @override
  String get successRate => 'Success';

  @override
  String get avgDuration => 'Average time';

  @override
  String get onlyCurrent => 'Current project only';

  @override
  String get clearHistory => 'Clear history';

  @override
  String clearHistoryMsg(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete all $count entries?',
      one: 'Delete the 1 entry?',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Delete';

  @override
  String get noRunsYet => 'No runs yet.';

  @override
  String failedSteps(String steps) {
    return 'Failed: $steps';
  }

  @override
  String get showResult => 'Show result';

  @override
  String get restoreSettings => 'Load these settings into the project';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get color => 'Color';

  @override
  String get compactConsole => 'Smaller console font';

  @override
  String get language => 'Language / Γλώσσα';

  @override
  String get langSystem => 'System';

  @override
  String get execution => 'Running';

  @override
  String get stopOnError => 'Stop at the first error';

  @override
  String get stopOnErrorSub => 'Otherwise it goes on with the other platforms';

  @override
  String get soundOnFinish => 'Sound when finished';

  @override
  String get data => 'Data';

  @override
  String get dataSub => 'Settings are saved automatically on every change';

  @override
  String get exportSettings => 'Export settings';

  @override
  String get importSettings => 'Import settings';

  @override
  String get resetAll => 'Reset everything';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get keysBuild => 'F5  or  Ctrl+Enter';

  @override
  String get switchPage => 'Switch page';

  @override
  String exportedTo(String path) {
    return 'Exported to $path';
  }

  @override
  String importMsg(int projects, int history) {
    return 'Your current settings will be replaced with $projects projects and $history history entries.';
  }

  @override
  String get import => 'Import';

  @override
  String get settingsLoaded => 'Settings loaded.';

  @override
  String get invalidFile => 'Invalid file';

  @override
  String get resetMsg =>
      'All projects in the list, their settings and the history will be deleted. The projects themselves on disk are not touched.';

  @override
  String get reset => 'Reset';

  @override
  String get theme => 'Theme';

  @override
  String logSettingsDamaged(String path) {
    return 'The settings file was damaged. A copy was kept: $path';
  }

  @override
  String get logSettingsFromBackup => 'The settings were loaded from the last good backup.';

  @override
  String logUnexpected(String error) {
    return 'Unexpected error: $error';
  }

  @override
  String get exitTitle => 'Close while work is running?';

  @override
  String get exitMessage => 'The work will be stopped, along with all its processes.';

  @override
  String get exitOk => 'Stop and close';

  @override
  String get presets => 'What do you want to build?';

  @override
  String get presetsSub => 'Pick a ready-made profile and press Build.';

  @override
  String get presetQuickApk => 'Quick APK';

  @override
  String get presetQuickApkSub => 'To install on a phone';

  @override
  String get presetPlayStore => 'Play Store';

  @override
  String get presetPlayStoreSub => 'AAB to upload';

  @override
  String get presetWindowsZip => 'Windows zip';

  @override
  String get presetWindowsZipSub => 'Ready to hand out';

  @override
  String get presetWeb => 'Web';

  @override
  String get presetWebSub => 'Static website';

  @override
  String get presetAll => 'Everything';

  @override
  String get presetAllSub => 'All that builds here';

  @override
  String get presetUnavailable => 'Not possible for this project on this computer.';

  @override
  String get moreOptions => 'More options';

  @override
  String get fewerOptions => 'Fewer options';

  @override
  String get versionTitle => 'Version';

  @override
  String get versionSub => 'One click writes the new version to pubspec.yaml.';

  @override
  String get versionNone => 'pubspec.yaml has no version like 1.2.3+4.';

  @override
  String versionSet(String version) {
    return 'New version: $version';
  }

  @override
  String versionFailed(String error) {
    return 'The version was not changed: $error';
  }

  @override
  String versionOverride(String version) {
    return 'Builds always get $version instead of the version in pubspec.yaml.';
  }

  @override
  String get useProjectVersion => 'Use pubspec.yaml';

  @override
  String get modeAndOverride => 'Mode & temporary version';

  @override
  String willBuild(String what, String mode) {
    return '$what · $mode';
  }

  @override
  String get dropHere => 'Drop the project folder here';

  @override
  String cpuUse(int n) {
    return 'CPU $n%';
  }

  @override
  String cpuTip(int app, int builds) {
    return 'CPU use, of the whole computer\nApp: $app%\nBuild processes: $builds%';
  }

  @override
  String cpuLimit(int n) {
    return 'Limit $n%';
  }

  @override
  String get cpuNoLimit => 'No limit';

  @override
  String get cpuLimitTip =>
      'Most CPU for the build processes. Applies at once, also while they run. A low limit makes builds slower.';

  @override
  String flutterUpdate(String version) {
    return 'Flutter $version available';
  }

  @override
  String flutterUpdateSub(String current, String version) {
    return 'You have $current. Available: $version.';
  }

  @override
  String flutterUpToDate(String channel) {
    return 'You have the latest version of the $channel channel.';
  }

  @override
  String flutterCheckFailed(String error) {
    return 'Could not check for a new version: $error';
  }

  @override
  String flutterCheckChannel(String channel) {
    return 'The $channel channel has no release list. Use flutter upgrade.';
  }

  @override
  String get checkUpdate => 'Check for update';

  @override
  String get updateNow => 'Update now';

  @override
  String get checkUpdatesSetting => 'Look for a newer Flutter at startup';

  @override
  String get checkUpdatesSettingSub => 'Downloads Flutter\'s public release list.';

  @override
  String get notifySetting => 'Notification when done';

  @override
  String get notifySettingSub => 'Shows a system notification when a build ends.';

  @override
  String get toolsTitle => 'Tools and libraries';

  @override
  String get toolsSub => 'What is installed and what the project uses.';

  @override
  String get toolsComputer => 'On this computer';

  @override
  String get toolsProject => 'In the project';

  @override
  String toolsPackages(int n) {
    return 'Packages ($n)';
  }

  @override
  String get toolMissing => 'Not found';

  @override
  String get toolNeeded => 'Missing, and this project needs it';

  @override
  String get installOnPhone => 'Install on phone';

  @override
  String get runApp => 'Run';

  @override
  String get noExe => 'The build\'s .exe was not found.';

  @override
  String get apkGone => 'The APK no longer exists. Build again.';

  @override
  String get noAndroidSdkTitle => 'Android SDK not found';

  @override
  String get noAndroidSdkMsg => 'It is needed to talk to the phone. Install it from Android Studio.';

  @override
  String get noDeviceTitle => 'No phone found';

  @override
  String get noDeviceMsg =>
      'Connect the phone by USB, turn on \"USB debugging\" in the developer options and try again.';

  @override
  String deviceUnauthorized(String model) {
    return '$model is waiting for approval. Unlock it and accept the USB debugging message.';
  }

  @override
  String get retry => 'Try again';

  @override
  String get chooseDevice => 'Which device?';

  @override
  String noApkForDevice(String abi) {
    return 'None of the APKs fits the device\'s architecture ($abi).';
  }

  @override
  String get debugKeyTitle => 'Careful: debug key';

  @override
  String debugKeyMsg(String device) {
    return 'The APK is signed with a debug key and the app is already on $device.\n\nIf the installed one has another key, it must be removed first. Removing it also deletes all its data on the device.';
  }

  @override
  String get deleteAndInstall => 'Remove & install';

  @override
  String get tryKeepData => 'Try without removing';

  @override
  String get mustUninstallTitle => 'The old app must be removed';

  @override
  String mustUninstallKey(String device) {
    return 'The app on $device was signed with another key, so it cannot be updated.\n\nRemoving it also deletes all its data on the device.';
  }

  @override
  String mustUninstallDowngrade(String device) {
    return 'The app on $device is a newer version.\n\nRemoving it also deletes all its data on the device.';
  }

  @override
  String installing(String device) {
    return 'Installing on $device…';
  }

  @override
  String installedAndRunning(String device) {
    return 'The app was installed and opened on $device.';
  }

  @override
  String installedNotRunning(String device) {
    return 'The app was installed on $device. Open it from there.';
  }

  @override
  String get installFailed => 'Installation failed';

  @override
  String get uninstallFailed => 'The old app was not removed. Remove it on the phone and try again.';

  @override
  String get instWrongAbi => 'The APK is not for this device\'s architecture.';

  @override
  String get instStorage => 'The device does not have enough free space.';

  @override
  String get instRefused =>
      'The device refused. Some phones (e.g. Xiaomi) also need the \"Install via USB\" option.';

  @override
  String get instUnsigned => 'The APK is not signed.';

  @override
  String get debugKeyPill => 'debug key';

  @override
  String get debugKeyPillTip =>
      'Signed with a debug key: the Play Store refuses it and it cannot update an app that has another key.';

  @override
  String get warnDebugKeyAab =>
      'The AAB seems set to be signed with the debug key (android/app/build.gradle). The Play Store will refuse it.';

  @override
  String get warnDebugKeyApk =>
      'The APK seems set to be signed with the debug key. To install it over an app with another key, the old one must be removed first.';

  @override
  String errorTitle(String step) {
    return 'What went wrong: $step';
  }

  @override
  String get showLog => 'Show the step';

  @override
  String get cleanRetry => 'Clean & try again';

  @override
  String get openDevSettings => 'Open settings';

  @override
  String get acceptLicenses => 'Accept licenses';

  @override
  String get openDiagnostics => 'Diagnostics';

  @override
  String get ekFileLocked =>
      'A file is in use by another program. Close your app if it is running and try again.';

  @override
  String get ekDeveloperMode => 'Windows needs \"Developer Mode\" for this build.';

  @override
  String get ekAndroidLicenses => 'The Android SDK licenses have not been accepted.';

  @override
  String get ekNoAndroidSdk => 'The Android SDK was not found. Install it from Android Studio.';

  @override
  String get ekNoVisualStudio => 'Visual Studio with \"Desktop development with C++\" is missing.';

  @override
  String get ekJavaVersion => 'The Java version does not match the project\'s Gradle.';

  @override
  String get ekKeystore => 'A problem with the signing key. Check android/key.properties and its passwords.';

  @override
  String get ekMinSdk => 'A package needs a higher minSdk in android/app/build.gradle.';

  @override
  String get ekCompileSdk => 'A package needs a newer compileSdk in android/app/build.gradle.';

  @override
  String get ekOutOfMemory => 'Not enough memory. Close other programs and try again.';

  @override
  String get ekDiskFull => 'The disk is full. Free some space and try again.';

  @override
  String get ekMovedProject =>
      'The project folder was moved and the old build no longer matches. It needs a clean.';

  @override
  String get ekLocalChanges => 'The Flutter SDK has local changes, so it does not update by itself.';

  @override
  String get ekDartCode => 'There is a mistake in the Dart code.';

  @override
  String get ekPackages => 'Some packages in pubspec.yaml do not fit together or do not exist.';

  @override
  String get ekNetwork => 'A problem with the internet connection.';

  @override
  String get ekTests => 'Some tests failed.';

  @override
  String get ekAnalyzer => 'The analyzer found problems in the code.';

  @override
  String get ekUnknown => 'The step failed. The output says:';

  @override
  String get notifyOk => 'Build finished';

  @override
  String get notifyFailed => 'Build failed';

  @override
  String get notifyCancelled => 'Build stopped';

  @override
  String get notifyBlocked =>
      'Notifications are off in Windows. Turn them on in Settings > System > Notifications & actions.';

  @override
  String get presetNoAab => 'Everything -AAB';

  @override
  String get presetNoAabSub => 'Without the Play Store';

  @override
  String get upTitle => 'Update Flutter';

  @override
  String upIntro(String from) {
    return 'You have version $from. This runs \"flutter upgrade\", which downloads the new version and its tools.\n\nIt needs the internet and a few minutes. Your projects do not change.';
  }

  @override
  String get upStart => 'Start';

  @override
  String upRunning(String command) {
    return 'Running: $command';
  }

  @override
  String get upRunningSub => 'Do not turn off the computer. It can look stuck while it downloads.';

  @override
  String get upDone => 'Flutter was updated';

  @override
  String upDoneSub(String from, String to) {
    return 'From $from to $to.';
  }

  @override
  String upSame(String version) {
    return 'You already have the latest version, $version.';
  }

  @override
  String get upFailed => 'The update did not work';

  @override
  String upStill(String version) {
    return 'You still have version $version and it keeps working.';
  }

  @override
  String get upOutput => 'What flutter wrote';

  @override
  String get upSeeChanges => 'See what changed';

  @override
  String get upRepair => 'Repair and try again';

  @override
  String get upRetry => 'Try again';

  @override
  String upRepairFailed(String error) {
    return 'The repair did not work: $error';
  }

  @override
  String get upGitRunning => 'A git program is running right now. Wait for it to end, or close it.';

  @override
  String get upLocalChanges => 'Some files of Flutter were changed';

  @override
  String get upLocalChangesMsg =>
      'Flutter stopped so that these changes are not lost. This is about the Flutter folder, not your projects.\n\nFirst see what changed, then decide whether to go on.';

  @override
  String get upUnknownVersion => 'Flutter does not recognise its own version';

  @override
  String get upUnknownVersionMsg =>
      'The Flutter folder is not at an official release, so it stopped. First see whether there are changes you want to keep.';

  @override
  String get upStatusFailed => 'It could not check the files of Flutter';

  @override
  String get upStatusFailedMsg => 'Git did not answer properly. See what the file check says.';

  @override
  String get upLocked => 'The Flutter folder is locked';

  @override
  String get upLockedMsg =>
      'A git lock was left behind, usually by an update that was interrupted. If no other git is running, I can remove it.';

  @override
  String get upLongPaths => 'Some file names are too long';

  @override
  String get upLongPathsMsg =>
      'Windows limits the length of a path. I can allow it in git, only for the Flutter folder.';

  @override
  String get upNotTrusted => 'Git does not trust the Flutter folder';

  @override
  String get upNotTrustedMsg =>
      'The folder belongs to another user of this computer. If you installed it, I can add it to the folders git trusts.';

  @override
  String get upNoChannel => 'Flutter is not on an update channel';

  @override
  String get upNoChannelMsg =>
      'Without a channel it does not know which version to get. I can switch it to stable, the normal channel.';

  @override
  String get upNoGit => 'Git was not found';

  @override
  String get upNoGitMsg =>
      'Flutter updates itself through git. Install it from git-scm.com, then close and open Build Studio again.';

  @override
  String get upNotOfficial => 'This Flutter is not from the official source';

  @override
  String get upNotOfficialMsg =>
      'It cannot be updated from here, not even with force. It needs a new installation from flutter.dev.';

  @override
  String get upNetwork => 'No connection to the server';

  @override
  String get upNetworkMsg => 'Check the internet, the VPN or the antivirus and try again.';

  @override
  String get upInUse => 'A file of Flutter is in use';

  @override
  String get upInUseMsg =>
      'Close Android Studio, VS Code and any Flutter app that is running, then try again.';

  @override
  String get upDiskFull => 'The disk is full';

  @override
  String get upDiskFullMsg => 'Free a few GB and try again.';

  @override
  String get upStopped => 'You stopped it';

  @override
  String get upStoppedMsg => 'If it had begun to download, run it again so that it completes.';

  @override
  String get upUnknown => 'Unknown error';

  @override
  String get upUnknownMsg =>
      'Read below what flutter wrote. You can also check whether its files were changed.';

  @override
  String get upReview => 'What changed in Flutter';

  @override
  String upReviewCmd(String path) {
    return 'Result of \"git status\" in $path';
  }

  @override
  String upReviewFailed(String error) {
    return 'git status did not run: $error';
  }

  @override
  String get upNothing => 'No file was changed.';

  @override
  String get upModified => 'Changed';

  @override
  String get upAdded => 'Added';

  @override
  String get upDeleted => 'Deleted';

  @override
  String get upRenamed => 'Renamed';

  @override
  String get upConflict => 'Conflict';

  @override
  String get upUntracked => 'Your own file, it stays';

  @override
  String get upGenerated => 'Flutter changes this by itself';

  @override
  String upCommits(int count) {
    return 'Commits that exist only here: $count';
  }

  @override
  String upMore(int count) {
    return '…and $count more';
  }

  @override
  String get upForceTitle => 'If you go on with force';

  @override
  String upForceLoses(int count) {
    return 'The changes in $count files of Flutter are lost.';
  }

  @override
  String get upForceLosesCommits => 'The commits that exist only here are dropped too.';

  @override
  String get upForceKeeps => 'Your projects and your own new files are not touched.';

  @override
  String get upForceSafe => 'This is safe: the only thing that changed is written by Flutter itself.';

  @override
  String get upForceNothing => 'Nothing is lost.';

  @override
  String get upKeepBackup => 'First keep a copy of the changes';

  @override
  String get upForce => 'Update with force';

  @override
  String get upForceUseless => 'Force does not solve this problem, so it is not offered.';

  @override
  String upBackupFailed(String error) {
    return 'No copy could be kept, so nothing was changed: $error';
  }

  @override
  String upBackupAt(String path) {
    return 'Copy of the changes: $path';
  }

  @override
  String get upBack => 'Back';

  @override
  String get upClose => 'Close';

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesNote =>
      'MIT license © 2026 vrakts. Below are the licenses of the libraries it contains.';
}
