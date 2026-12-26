// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get errNoSdk =>
      'Δεν βρέθηκε το Flutter SDK. Βάλε το flutter στο PATH ή διάλεξε το εκτελέσιμο στο Διαγνωστικό.';

  @override
  String get fixPickSdk => 'Επιλογή SDK';

  @override
  String get errNoProject => 'Δεν έχεις επιλέξει project.';

  @override
  String get fixAddProject => 'Προσθήκη project';

  @override
  String get errNoPubspec => 'Ο φάκελος δεν είναι Flutter project: λείπει το pubspec.yaml.';

  @override
  String errBadPubspec(String detail) {
    return 'Σφάλμα στο pubspec.yaml: $detail';
  }

  @override
  String get errNotFlutter =>
      'Το project είναι Dart αλλά όχι Flutter (λείπει το flutter sdk στα dependencies).';

  @override
  String get errNothingSelected => 'Δεν επέλεξες ούτε προετοιμασία ούτε πλατφόρμα για build.';

  @override
  String get fixRemove => 'Αφαίρεση';

  @override
  String errWrongHost(String target, String host, String hosts) {
    return '$target: δεν μπορεί να γίνει build σε $host. Υποστηρίζεται μόνο σε $hosts.';
  }

  @override
  String errMissingDir(String target, String dir) {
    return '$target: το project δεν έχει φάκελο \"$dir/\".';
  }

  @override
  String fixAddPlatform(String dir) {
    return 'Προσθήκη $dir';
  }

  @override
  String errModeUnsupported(String target, String mode, String modes) {
    return '$target: δεν υποστηρίζει $mode build (μόνο $modes).';
  }

  @override
  String errBuildNumber(String value) {
    return 'Ο αριθμός build πρέπει να είναι ακέραιος (τώρα: \"$value\").';
  }

  @override
  String warnBuildName(String value) {
    return 'Η έκδοση \"$value\" δεν είναι της μορφής 1.2.3. Κάποιες πλατφόρμες ίσως την απορρίψουν.';
  }

  @override
  String get warnObfuscateDebug => 'Το obfuscation δεν εφαρμόζεται σε Debug build· θα αγνοηθεί.';

  @override
  String get infoObfuscateWeb => 'Το obfuscation δεν υποστηρίζεται στο Web· θα αγνοηθεί.';

  @override
  String errDefine(String value) {
    return 'Λάθος dart-define \"$value\": χρειάζεται μορφή ΚΛΕΙΔΙ=τιμή.';
  }

  @override
  String errDefineFile(String path) {
    return 'Δεν βρέθηκε το αρχείο dart-define: $path';
  }

  @override
  String errEntryFile(String path) {
    return 'Δεν βρέθηκε το αρχείο εκκίνησης: $path';
  }

  @override
  String get infoFlavor => 'Τα flavors ισχύουν μόνο για Android, iOS και macOS· θα αγνοηθεί.';

  @override
  String get infoSplitPerAbi => 'Το \"APK ανά αρχιτεκτονική\" ισχύει μόνο για Android APK.';

  @override
  String get infoWebOptions => 'Οι επιλογές Web (WASM, base href) ισχύουν μόνο για το Web.';

  @override
  String get errBaseHref => 'Το base href πρέπει να αρχίζει και να τελειώνει με \"/\" (π.χ. /app/).';

  @override
  String get infoCleanOnly => 'Το flutter clean χωρίς build σβήνει τον φάκελο build.';

  @override
  String durSeconds(int s) {
    return '$s δευτ.';
  }

  @override
  String durMinutes(int m, String ss) {
    return '$m:$ss λεπτά';
  }

  @override
  String durHours(int h, int m) {
    return '$h ώ. $m λ.';
  }

  @override
  String logSaveFailed(String error) {
    return 'Αποτυχία αποθήκευσης ρυθμίσεων: $error';
  }

  @override
  String errAddProject(String path) {
    return 'Ο φάκελος δεν περιέχει pubspec.yaml, άρα δεν είναι Flutter project:\n$path';
  }

  @override
  String errCannotStart(String reason) {
    return 'Αδυναμία εκτέλεσης: $reason';
  }

  @override
  String logStepCancelled(String step) {
    return '$step: διακόπηκε';
  }

  @override
  String logStepFailed(String step, int code, String time) {
    return '$step: απέτυχε με κωδικό $code ($time)';
  }

  @override
  String logRunDone(String time) {
    return 'Ολοκληρώθηκε σε $time';
  }

  @override
  String logRunCancelled(String time) {
    return 'Διακόπηκε μετά από $time';
  }

  @override
  String logRunFailed(String time) {
    return 'Τελείωσε με σφάλματα σε $time';
  }

  @override
  String get logStopping => 'Διακοπή…';

  @override
  String exportProgress(String name) {
    return 'Αντιγραφή $name…';
  }

  @override
  String exportDone(int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count αρχεία αντιγράφηκαν στο $path',
      one: '1 αρχείο αντιγράφηκε στο $path',
    );
    return '$_temp0';
  }

  @override
  String exportFailed(String error) {
    return 'Αποτυχία αντιγραφής: $error';
  }

  @override
  String doctorExitCode(int code) {
    return 'Το flutter doctor τερμάτισε με κωδικό $code.';
  }

  @override
  String toolAddPlatform(String dir) {
    return 'Προσθήκη πλατφόρμας $dir';
  }

  @override
  String get subWindows => 'Εφαρμογή .exe';

  @override
  String get subLinux => 'Εκτελέσιμο bundle';

  @override
  String get subMacos => 'Εφαρμογή .app';

  @override
  String get subApk => 'Για απευθείας εγκατάσταση';

  @override
  String get subAab => 'Για το Google Play';

  @override
  String get subIos => 'Χωρίς υπογραφή';

  @override
  String get subIpa => 'Για το App Store';

  @override
  String get subWeb => 'Στατικός ιστότοπος';

  @override
  String get prepDoctor => 'Διαγνωστικός έλεγχος του SDK';

  @override
  String get prepClean => 'Διαγραφή παλιών build';

  @override
  String get prepPubGet => 'Λήψη πακέτων';

  @override
  String get prepPubUpgrade => 'Αναβάθμιση πακέτων';

  @override
  String get prepAnalyze => 'Στατικός έλεγχος κώδικα';

  @override
  String get prepTest => 'Εκτέλεση των tests';

  @override
  String get sdkNotFound => 'Δεν βρέθηκε το flutter.';

  @override
  String sdkMissingFile(String path) {
    return 'Το αρχείο δεν υπάρχει: $path';
  }

  @override
  String sdkBadResponse(String detail) {
    return 'Το flutter δεν απάντησε σωστά ($detail).';
  }

  @override
  String sdkFailed(String detail) {
    return 'Αποτυχία εκτέλεσης του flutter: $detail';
  }

  @override
  String get cancel => 'Άκυρο';

  @override
  String get continueLabel => 'Συνέχεια';

  @override
  String get ok => 'Εντάξει';

  @override
  String tileOnlyOn(String hosts) {
    return 'Μόνο σε $hosts';
  }

  @override
  String tileWrongHostTip(String target, String host, String hosts) {
    return '$target: δεν γίνεται build σε $host. Χρειάζεται $hosts.';
  }

  @override
  String tileMissingDir(String dir) {
    return 'Λείπει $dir/';
  }

  @override
  String tileMissingDirTip(String dir) {
    return 'Το project δεν έχει φάκελο $dir/. Επίλεξέ το και πάτα «Προσθήκη» στα μηνύματα από κάτω.';
  }

  @override
  String get busyAlready => 'Τρέχει ήδη μια εργασία.';

  @override
  String get cannotStart => 'Δεν μπορεί να ξεκινήσει';

  @override
  String get noTargetBuildable => 'Καμία πλατφόρμα δεν μπορεί να χτιστεί';

  @override
  String get unavailableTargets => 'Μη διαθέσιμες πλατφόρμες';

  @override
  String get onlyPrepWillRun => 'Θα τρέξει μόνο η προετοιμασία.';

  @override
  String continueOnlyWith(String names) {
    return 'Να συνεχίσω μόνο με: $names;';
  }

  @override
  String get continueWithout => 'Συνέχεια χωρίς αυτές';

  @override
  String get commandsTitle => 'Εντολές που θα εκτελεστούν';

  @override
  String get nothing => '(τίποτα)';

  @override
  String get copy => 'Αντιγραφή';

  @override
  String get commandsCopied => 'Οι εντολές αντιγράφηκαν.';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get invalidProject => 'Μη έγκυρο project';

  @override
  String get addPlatformTitle => 'Προσθήκη πλατφόρμας';

  @override
  String addPlatformMessage(String dir) {
    return 'Θα τρέξει:\n\nflutter create --platforms=$dir .\n\nΠροσθέτει τον φάκελο $dir/ στο project χωρίς να αλλάξει τον κώδικά σου (μπορεί να ενημερώσει αρχεία όπως .metadata).';
  }

  @override
  String get add => 'Προσθήκη';

  @override
  String get navBuild => 'Build';

  @override
  String get navDoctor => 'Διαγνωστικό';

  @override
  String get navHistory => 'Ιστορικό';

  @override
  String get navSettings => 'Ρυθμίσεις';

  @override
  String get checkingFlutter => 'Έλεγχος Flutter…';

  @override
  String get noSdk => 'Χωρίς Flutter SDK';

  @override
  String runningStep(String step) {
    return 'Εκτελείται: $step';
  }

  @override
  String get autosaveTip => 'Οι ρυθμίσεις αποθηκεύονται αυτόματα';

  @override
  String savedAt(String time) {
    return 'Αποθηκεύτηκε $time';
  }

  @override
  String get console => 'Κονσόλα';

  @override
  String get filterAll => 'Όλα';

  @override
  String get filterProblems => 'Προβλήματα';

  @override
  String get filterProblemsTip => 'Προειδοποιήσεις και σφάλματα';

  @override
  String get filterErrors => 'Σφάλματα';

  @override
  String get filterErrorsTip => 'Μόνο σφάλματα';

  @override
  String get search => 'Αναζήτηση…';

  @override
  String get noWrap => 'Χωρίς αναδίπλωση';

  @override
  String get wrapLines => 'Αναδίπλωση γραμμών';

  @override
  String get actions => 'Ενέργειες';

  @override
  String linesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Αντιγράφηκαν $count γραμμές.',
      one: 'Αντιγράφηκε 1 γραμμή.',
    );
    return '$_temp0';
  }

  @override
  String get copyVisible => 'Αντιγραφή ορατών';

  @override
  String get saveToFile => 'Αποθήκευση σε αρχείο…';

  @override
  String get clear => 'Καθαρισμός';

  @override
  String get outputAppearsHere => 'Η έξοδος θα εμφανιστεί εδώ.';

  @override
  String get noLineMatches => 'Καμία γραμμή δεν ταιριάζει.';

  @override
  String get textFiles => 'Κείμενο';

  @override
  String get save => 'Αποθήκευση';

  @override
  String savedTo(String path) {
    return 'Αποθηκεύτηκε: $path';
  }

  @override
  String get stateIdle => 'Σε αναμονή';

  @override
  String get stateRunning => 'Εκτελείται';

  @override
  String get stateSucceeded => 'Επιτυχία';

  @override
  String get stateFailed => 'Απέτυχε';

  @override
  String get stateCancelled => 'Διακόπηκε';

  @override
  String get nothingRunYet => 'Δεν έχει τρέξει τίποτα ακόμα';

  @override
  String get pickAndPressBuild => 'Διάλεξε πλατφόρμες και πάτα Build (F5).';

  @override
  String stepOf(int n, int total, String step) {
    return 'Βήμα $n/$total: $step';
  }

  @override
  String get stepFilterTip => 'Πάτα για να δεις μόνο την έξοδο αυτού του βήματος';

  @override
  String exitCode(int code) {
    return 'Κωδικός εξόδου: $code';
  }

  @override
  String get results => 'Αποτελέσματα';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count αρχεία', one: '1 αρχείο');
    return '$_temp0';
  }

  @override
  String get collectNow => 'Συλλογή στον φάκελο εξόδου';

  @override
  String get collectAgain => 'Ξανά συλλογή';

  @override
  String get outputFolderLabel => 'Φάκελος εξόδου';

  @override
  String get notCollectedYet =>
      'Τα αρχεία είναι ακόμα μέσα στον φάκελο build του project. Πάτα «Συλλογή» για να αντιγραφούν στον φάκελο εξόδου με καθαρά ονόματα.';

  @override
  String get openFolder => 'Άνοιγμα φακέλου';

  @override
  String get inBuildFolder => 'στο build/';

  @override
  String get showInFolder => 'Εμφάνιση στον φάκελο';

  @override
  String get copyPath => 'Αντιγραφή διαδρομής';

  @override
  String get pathCopied => 'Η διαδρομή αντιγράφηκε.';

  @override
  String get open => 'Άνοιγμα';

  @override
  String get outputSectionTitle => 'Φάκελος εξόδου';

  @override
  String get outputSectionSubtitle => 'Εδώ μαζεύονται όλα τα builds, με καθαρά ονόματα ανά πλατφόρμα';

  @override
  String get outputFolderDefault => 'Προεπιλογή: ο φάκελος dist μέσα στο project';

  @override
  String get chooseFolder => 'Επιλογή φακέλου';

  @override
  String get autoCollect => 'Συλλογή αυτόματα μετά από κάθε build';

  @override
  String get autoCollectSub => 'Αλλιώς με το κουμπί «Συλλογή» στα αποτελέσματα';

  @override
  String get versionFolder => 'Υποφάκελος ανά έκδοση';

  @override
  String get versionFolderSub => 'π.χ. dist/my_app-1.2.0/: οι παλιές εκδόσεις μένουν ως έχουν';

  @override
  String get zipFolders => 'Συμπίεση φακέλων σε .zip';

  @override
  String get zipFoldersSub =>
      'Τα Windows, Linux, Web και .app είναι φάκελοι και γίνονται ένα .zip. Τα APK, AAB και IPA είναι ήδη αρχεία και αντιγράφονται ως έχουν.';

  @override
  String get exampleResult => 'Παράδειγμα αποτελέσματος:';

  @override
  String get platforms => 'Πλατφόρμες';

  @override
  String platformsSub(String host) {
    return 'Τι θα χτιστεί σε αυτόν τον υπολογιστή ($host)';
  }

  @override
  String get preparation => 'Προετοιμασία';

  @override
  String get preparationSub => 'Τρέχουν πριν από τα builds, με αυτή τη σειρά';

  @override
  String get quickSelect => 'Γρήγορη επιλογή';

  @override
  String get selAvailable => 'Όλες οι διαθέσιμες';

  @override
  String get selDesktop => 'Desktop αυτού του υπολογιστή';

  @override
  String get selStores => 'Για καταστήματα (AAB/IPA)';

  @override
  String get selNone => 'Καμία';

  @override
  String get onlyInteger => 'Μόνο ακέραιος';

  @override
  String get modeAndVersion => 'Λειτουργία & έκδοση';

  @override
  String get buildNameLabel => 'Έκδοση (build name)';

  @override
  String get emptyFromPubspec => 'Κενό = από το pubspec';

  @override
  String get buildNumberLabel => 'Αριθμός build';

  @override
  String get increment => 'Αύξηση κατά 1';

  @override
  String get advanced => 'Προχωρημένες επιλογές';

  @override
  String get advancedNone => 'Obfuscation, dart-define, flavors, web…';

  @override
  String advancedActive(int count) {
    return '$count ενεργές';
  }

  @override
  String get obfuscate => 'Obfuscation κώδικα Dart';

  @override
  String get obfuscateSub => '--obfuscate με αποθήκευση των symbols (όχι στο Web)';

  @override
  String get symbolsFolder => 'Φάκελος debug symbols';

  @override
  String get definesLabel => 'dart-define (ένα ΚΛΕΙΔΙ=τιμή ανά γραμμή)';

  @override
  String get defineFileLabel => 'Αρχείο dart-define (.json / .env)';

  @override
  String get chooseFile => 'Επιλογή αρχείου';

  @override
  String get flavorHint => 'π.χ. production';

  @override
  String get entryFile => 'Αρχείο εκκίνησης';

  @override
  String get splitPerAbi => 'APK ανά αρχιτεκτονική';

  @override
  String get splitPerAbiSub => '--split-per-abi: μικρότερα αρχεία APK';

  @override
  String get wasm => 'Web σε WebAssembly';

  @override
  String get extraArgs => 'Επιπλέον ορίσματα για κάθε build';

  @override
  String get verbose => 'Αναλυτική έξοδος (-v)';

  @override
  String get allReady => 'Όλα έτοιμα για build.';

  @override
  String get stopButton => 'Διακοπή  (Shift+F5)';

  @override
  String buildButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count βήματα', one: '1 βήμα');
    return 'Build  ·  $_temp0';
  }

  @override
  String get previewCommands => 'Προεπισκόπηση εντολών';

  @override
  String get openBuildFolder => 'Άνοιγμα φακέλου build';

  @override
  String lastTime(String time) {
    return 'Το ίδιο build την προηγούμενη φορά: $time';
  }

  @override
  String errorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count σφάλματα',
      one: '1 σφάλμα',
    );
    return '$_temp0';
  }

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count προειδοποιήσεις',
      one: '1 προειδοποίηση',
    );
    return '$_temp0';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count σημειώσεις',
      one: '1 σημείωση',
    );
    return '$_temp0';
  }

  @override
  String get less => 'Λιγότερα';

  @override
  String get tabSettings => 'Ρυθμίσεις';

  @override
  String get tabRun => 'Εκτέλεση';

  @override
  String get changeProject => 'Αλλαγή project';

  @override
  String get addProjectEllipsis => 'Προσθήκη project…';

  @override
  String folderExists(String dir) {
    return 'Υπάρχει ο φάκελος $dir/';
  }

  @override
  String get refreshProject => 'Ανανέωση στοιχείων project';

  @override
  String get terminalHere => 'Τερματικό εδώ';

  @override
  String get more => 'Περισσότερα';

  @override
  String get removeFromList => 'Αφαίρεση από τη λίστα';

  @override
  String get removeFromListMsg =>
      'Το project θα αφαιρεθεί από το Build Studio μαζί με τις ρυθμίσεις του. Τα αρχεία του στον δίσκο δεν αγγίζονται.';

  @override
  String get welcomeTitle => 'Καλώς ήρθες στο Build Studio';

  @override
  String get welcomeText =>
      'Πρόσθεσε τον φάκελο ενός Flutter project (εκεί που βρίσκεται το pubspec.yaml) για να το χτίσεις για Windows, Android, Web και άλλες πλατφόρμες με ένα κλικ.';

  @override
  String get noSdkSeeDoctor => 'Δεν βρέθηκε Flutter SDK: δες το Διαγνωστικό';

  @override
  String get sdkOk => 'Εντάξει';

  @override
  String get sdkMissing => 'Δεν βρέθηκε';

  @override
  String get executable => 'Εκτελέσιμο';

  @override
  String get version => 'Έκδοση';

  @override
  String get channel => 'Κανάλι';

  @override
  String get autoDetect => 'Αυτόματος εντοπισμός';

  @override
  String get chooseExe => 'Επιλογή εκτελέσιμου…';

  @override
  String get recheck => 'Επανέλεγχος';

  @override
  String get sdkFolder => 'Φάκελος SDK';

  @override
  String get doctorIntro => 'Ελέγχει αν είναι εγκατεστημένα όσα χρειάζονται για κάθε πλατφόρμα';

  @override
  String lastCheck(String time) {
    return 'Τελευταίος έλεγχος: $time';
  }

  @override
  String get copyReport => 'Αντιγραφή αναφοράς';

  @override
  String get reportCopied => 'Η αναφορά αντιγράφηκε.';

  @override
  String get stop => 'Διακοπή';

  @override
  String get run => 'Εκτέλεση';

  @override
  String get again => 'Ξανά';

  @override
  String get doctorWait => 'Ο έλεγχος μπορεί να πάρει έως ένα λεπτό…';

  @override
  String get doctorPress => 'Πάτα «Εκτέλεση» για διαγνωστικό έλεγχο.';

  @override
  String get hideFullOutput => 'Απόκρυψη πλήρους εξόδου';

  @override
  String get fullOutput => 'Πλήρης έξοδος';

  @override
  String get doctorAllGood => 'Δεν βρέθηκαν προβλήματα.';

  @override
  String doctorIssues(int issues, int total) {
    return 'Θέματα σε $issues από $total κατηγορίες. Οι πλατφόρμες που σχετίζονται ίσως δεν χτίζονται.';
  }

  @override
  String get runs => 'Εκτελέσεις';

  @override
  String get successRate => 'Επιτυχία';

  @override
  String get avgDuration => 'Μέση διάρκεια';

  @override
  String get onlyCurrent => 'Μόνο το τρέχον project';

  @override
  String get clearHistory => 'Καθαρισμός ιστορικού';

  @override
  String clearHistoryMsg(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Να διαγραφούν όλες οι $count εγγραφές;',
      one: 'Να διαγραφεί η 1 εγγραφή;',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Διαγραφή';

  @override
  String get noRunsYet => 'Δεν υπάρχουν ακόμα εκτελέσεις.';

  @override
  String failedSteps(String steps) {
    return 'Απέτυχε: $steps';
  }

  @override
  String get showResult => 'Εμφάνιση αποτελέσματος';

  @override
  String get restoreSettings => 'Φόρτωση αυτών των ρυθμίσεων στο project';

  @override
  String get appearance => 'Εμφάνιση';

  @override
  String get themeSystem => 'Σύστημα';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get themeDark => 'Σκοτεινό';

  @override
  String get color => 'Χρώμα';

  @override
  String get compactConsole => 'Μικρότερη γραμματοσειρά κονσόλας';

  @override
  String get language => 'Γλώσσα / Language';

  @override
  String get langSystem => 'Σύστημα';

  @override
  String get execution => 'Εκτέλεση';

  @override
  String get stopOnError => 'Διακοπή στο πρώτο σφάλμα';

  @override
  String get stopOnErrorSub => 'Αλλιώς συνεχίζει με τις υπόλοιπες πλατφόρμες';

  @override
  String get soundOnFinish => 'Ήχος στο τέλος';

  @override
  String get data => 'Δεδομένα';

  @override
  String get dataSub => 'Οι ρυθμίσεις αποθηκεύονται αυτόματα σε κάθε αλλαγή';

  @override
  String get exportSettings => 'Εξαγωγή ρυθμίσεων';

  @override
  String get importSettings => 'Εισαγωγή ρυθμίσεων';

  @override
  String get resetAll => 'Επαναφορά όλων';

  @override
  String get shortcuts => 'Συντομεύσεις';

  @override
  String get keysBuild => 'F5  ή  Ctrl+Enter';

  @override
  String get switchPage => 'Αλλαγή σελίδας';

  @override
  String exportedTo(String path) {
    return 'Εξήχθησαν στο $path';
  }

  @override
  String importMsg(int projects, int history) {
    return 'Θα αντικατασταθούν οι τρέχουσες ρυθμίσεις με $projects projects και $history εγγραφές ιστορικού.';
  }

  @override
  String get import => 'Εισαγωγή';

  @override
  String get settingsLoaded => 'Οι ρυθμίσεις φορτώθηκαν.';

  @override
  String get invalidFile => 'Μη έγκυρο αρχείο';

  @override
  String get resetMsg =>
      'Θα διαγραφούν όλα τα projects της λίστας, οι ρυθμίσεις τους και το ιστορικό. Τα ίδια τα projects στον δίσκο δεν αγγίζονται.';

  @override
  String get reset => 'Επαναφορά';

  @override
  String get theme => 'Θέμα';

  @override
  String logSettingsDamaged(String path) {
    return 'Το αρχείο ρυθμίσεων ήταν κατεστραμμένο. Κρατήθηκε αντίγραφο: $path';
  }

  @override
  String get logSettingsFromBackup => 'Φορτώθηκαν οι ρυθμίσεις από το τελευταίο καλό αντίγραφο.';

  @override
  String logUnexpected(String error) {
    return 'Απρόσμενο σφάλμα: $error';
  }

  @override
  String get exitTitle => 'Κλείσιμο ενώ τρέχει εργασία;';

  @override
  String get exitMessage => 'Η εργασία θα διακοπεί, μαζί με όλες τις διεργασίες της.';

  @override
  String get exitOk => 'Διακοπή και κλείσιμο';

  @override
  String get presets => 'Τι θέλεις να φτιάξεις;';

  @override
  String get presetsSub => 'Διάλεξε ένα έτοιμο προφίλ και πάτα Build.';

  @override
  String get presetQuickApk => 'Γρήγορο APK';

  @override
  String get presetQuickApkSub => 'Για εγκατάσταση σε κινητό';

  @override
  String get presetPlayStore => 'Play Store';

  @override
  String get presetPlayStoreSub => 'AAB για ανέβασμα';

  @override
  String get presetWindowsZip => 'Windows zip';

  @override
  String get presetWindowsZipSub => 'Έτοιμο για διανομή';

  @override
  String get presetWeb => 'Web';

  @override
  String get presetWebSub => 'Στατικός ιστότοπος';

  @override
  String get presetAll => 'Όλα';

  @override
  String get presetAllSub => 'Ό,τι χτίζεται εδώ';

  @override
  String get presetUnavailable => 'Δεν γίνεται για αυτό το project σε αυτόν τον υπολογιστή.';

  @override
  String get moreOptions => 'Περισσότερες επιλογές';

  @override
  String get fewerOptions => 'Λιγότερες επιλογές';

  @override
  String get versionTitle => 'Έκδοση';

  @override
  String get versionSub => 'Ένα κλικ γράφει τη νέα έκδοση στο pubspec.yaml.';

  @override
  String get versionNone => 'Το pubspec.yaml δεν έχει έκδοση της μορφής 1.2.3+4.';

  @override
  String versionSet(String version) {
    return 'Νέα έκδοση: $version';
  }

  @override
  String versionFailed(String error) {
    return 'Δεν άλλαξε η έκδοση: $error';
  }

  @override
  String versionOverride(String version) {
    return 'Τα builds παίρνουν σταθερά $version αντί για την έκδοση του pubspec.yaml.';
  }

  @override
  String get useProjectVersion => 'Χρήση του pubspec.yaml';

  @override
  String get modeAndOverride => 'Λειτουργία & προσωρινή έκδοση';

  @override
  String willBuild(String what, String mode) {
    return '$what · $mode';
  }

  @override
  String get dropHere => 'Άφησε εδώ τον φάκελο του project';

  @override
  String cpuUse(int n) {
    return 'CPU $n%';
  }

  @override
  String cpuTip(int app, int builds) {
    return 'Χρήση CPU σε όλο τον υπολογιστή\nΕφαρμογή: $app%\nΔιεργασίες build: $builds%';
  }

  @override
  String cpuLimit(int n) {
    return 'Όριο $n%';
  }

  @override
  String get cpuNoLimit => 'Χωρίς όριο';

  @override
  String get cpuLimitTip =>
      'Μέγιστη CPU για τις διεργασίες build. Αλλάζει αμέσως, και ενώ τρέχουν. Χαμηλό όριο = πιο αργό build.';

  @override
  String flutterUpdate(String version) {
    return 'Νέο Flutter $version';
  }

  @override
  String flutterUpdateSub(String current, String version) {
    return 'Έχεις $current. Διαθέσιμη έκδοση: $version.';
  }

  @override
  String flutterUpToDate(String channel) {
    return 'Έχεις την τελευταία έκδοση του καναλιού $channel.';
  }

  @override
  String flutterCheckFailed(String error) {
    return 'Δεν έγινε έλεγχος για νέα έκδοση: $error';
  }

  @override
  String flutterCheckChannel(String channel) {
    return 'Το κανάλι $channel δεν έχει λίστα εκδόσεων. Χρησιμοποίησε το flutter upgrade.';
  }

  @override
  String get checkUpdate => 'Έλεγχος για ενημέρωση';

  @override
  String get updateNow => 'Ενημέρωση τώρα';

  @override
  String get checkUpdatesSetting => 'Έλεγχος για νέο Flutter στην εκκίνηση';

  @override
  String get checkUpdatesSettingSub => 'Κατεβάζει τη δημόσια λίστα εκδόσεων του Flutter.';

  @override
  String get notifySetting => 'Ειδοποίηση στο τέλος';

  @override
  String get notifySettingSub => 'Εμφανίζει ειδοποίηση του συστήματος όταν τελειώνει ένα build.';

  @override
  String get toolsTitle => 'Εργαλεία και βιβλιοθήκες';

  @override
  String get toolsSub => 'Τι είναι εγκατεστημένο και τι χρησιμοποιεί το project.';

  @override
  String get toolsComputer => 'Στον υπολογιστή';

  @override
  String get toolsProject => 'Στο project';

  @override
  String toolsPackages(int n) {
    return 'Πακέτα ($n)';
  }

  @override
  String get toolMissing => 'Δεν βρέθηκε';

  @override
  String get toolNeeded => 'Λείπει και χρειάζεται για αυτό το project';

  @override
  String get installOnPhone => 'Εγκατάσταση σε κινητό';

  @override
  String get runApp => 'Εκτέλεση';

  @override
  String get noExe => 'Δεν βρέθηκε το .exe του build.';

  @override
  String get apkGone => 'Το APK δεν υπάρχει πια. Κάνε ξανά build.';

  @override
  String get noAndroidSdkTitle => 'Δεν βρέθηκε το Android SDK';

  @override
  String get noAndroidSdkMsg =>
      'Χρειάζεται για την επικοινωνία με το κινητό. Εγκατάστησέ το από το Android Studio.';

  @override
  String get noDeviceTitle => 'Δεν βρέθηκε κινητό';

  @override
  String get noDeviceMsg =>
      'Σύνδεσε το κινητό με USB, άνοιξε τον «Εντοπισμό σφαλμάτων USB» στις επιλογές προγραμματιστή και δοκίμασε ξανά.';

  @override
  String deviceUnauthorized(String model) {
    return 'Το κινητό $model περιμένει έγκριση. Ξεκλείδωσέ το και αποδέξου το μήνυμα για τον εντοπισμό σφαλμάτων USB.';
  }

  @override
  String get retry => 'Ξανά';

  @override
  String get chooseDevice => 'Σε ποια συσκευή;';

  @override
  String noApkForDevice(String abi) {
    return 'Κανένα από τα APK δεν ταιριάζει στην αρχιτεκτονική της συσκευής ($abi).';
  }

  @override
  String get debugKeyTitle => 'Προσοχή: debug κλειδί';

  @override
  String debugKeyMsg(String device) {
    return 'Το APK είναι υπογεγραμμένο με debug κλειδί και η εφαρμογή υπάρχει ήδη στη συσκευή $device.\n\nΑν η εγκατεστημένη έχει άλλο κλειδί, πρέπει πρώτα να διαγραφεί. Η διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.';
  }

  @override
  String get deleteAndInstall => 'Διαγραφή & εγκατάσταση';

  @override
  String get tryKeepData => 'Δοκιμή χωρίς διαγραφή';

  @override
  String get mustUninstallTitle => 'Πρέπει να διαγραφεί η παλιά εφαρμογή';

  @override
  String mustUninstallKey(String device) {
    return 'Η εφαρμογή στη συσκευή $device έχει υπογραφεί με άλλο κλειδί, οπότε δεν γίνεται ενημέρωση.\n\nΗ διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.';
  }

  @override
  String mustUninstallDowngrade(String device) {
    return 'Η εφαρμογή στη συσκευή $device είναι νεότερης έκδοσης.\n\nΗ διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.';
  }

  @override
  String installing(String device) {
    return 'Εγκατάσταση στη συσκευή $device…';
  }

  @override
  String installedAndRunning(String device) {
    return 'Η εφαρμογή εγκαταστάθηκε και άνοιξε στη συσκευή $device.';
  }

  @override
  String installedNotRunning(String device) {
    return 'Η εφαρμογή εγκαταστάθηκε στη συσκευή $device. Άνοιξέ την από εκεί.';
  }

  @override
  String get installFailed => 'Η εγκατάσταση απέτυχε';

  @override
  String get uninstallFailed =>
      'Η παλιά εφαρμογή δεν διαγράφηκε. Διάγραψέ την από το κινητό και δοκίμασε ξανά.';

  @override
  String get instWrongAbi => 'Το APK δεν είναι για την αρχιτεκτονική αυτής της συσκευής.';

  @override
  String get instStorage => 'Η συσκευή δεν έχει αρκετό ελεύθερο χώρο.';

  @override
  String get instRefused =>
      'Η συσκευή αρνήθηκε την εγκατάσταση. Σε κάποια κινητά (π.χ. Xiaomi) χρειάζεται και η επιλογή «Εγκατάσταση μέσω USB».';

  @override
  String get instUnsigned => 'Το APK δεν είναι υπογεγραμμένο.';

  @override
  String get debugKeyPill => 'debug κλειδί';

  @override
  String get debugKeyPillTip =>
      'Υπογεγραμμένο με debug κλειδί: δεν γίνεται δεκτό στο Play Store και δεν ενημερώνει εφαρμογή με άλλο κλειδί.';

  @override
  String get warnDebugKeyAab =>
      'Το AAB φαίνεται ότι θα υπογραφεί με debug κλειδί (android/app/build.gradle). Το Play Store θα το απορρίψει.';

  @override
  String get warnDebugKeyApk =>
      'Το APK φαίνεται ότι θα υπογραφεί με debug κλειδί. Για να μπει πάνω από εφαρμογή με άλλο κλειδί, η παλιά πρέπει πρώτα να διαγραφεί.';

  @override
  String errorTitle(String step) {
    return 'Τι πήγε στραβά: $step';
  }

  @override
  String get showLog => 'Δες το βήμα';

  @override
  String get cleanRetry => 'Καθαρισμός & ξανά';

  @override
  String get openDevSettings => 'Άνοιγμα ρυθμίσεων';

  @override
  String get acceptLicenses => 'Αποδοχή αδειών';

  @override
  String get openDiagnostics => 'Διαγνωστικό';

  @override
  String get ekFileLocked =>
      'Ένα αρχείο χρησιμοποιείται από άλλο πρόγραμμα. Κλείσε την εφαρμογή σου αν τρέχει και δοκίμασε ξανά.';

  @override
  String get ekDeveloperMode => 'Τα Windows χρειάζονται τη «Λειτουργία προγραμματιστή» για αυτό το build.';

  @override
  String get ekAndroidLicenses => 'Δεν έχεις αποδεχτεί τις άδειες του Android SDK.';

  @override
  String get ekNoAndroidSdk => 'Δεν βρέθηκε το Android SDK. Εγκατάστησέ το από το Android Studio.';

  @override
  String get ekNoVisualStudio => 'Λείπει το Visual Studio με το «Desktop development with C++».';

  @override
  String get ekJavaVersion => 'Η έκδοση της Java δεν ταιριάζει με το Gradle του project.';

  @override
  String get ekKeystore =>
      'Πρόβλημα με το κλειδί υπογραφής. Έλεγξε το android/key.properties και τους κωδικούς.';

  @override
  String get ekMinSdk => 'Ένα πακέτο χρειάζεται μεγαλύτερο minSdk στο android/app/build.gradle.';

  @override
  String get ekCompileSdk => 'Ένα πακέτο χρειάζεται νεότερο compileSdk στο android/app/build.gradle.';

  @override
  String get ekOutOfMemory => 'Δεν έφτασε η μνήμη. Κλείσε άλλα προγράμματα και δοκίμασε ξανά.';

  @override
  String get ekDiskFull => 'Γέμισε ο δίσκος. Ελευθέρωσε χώρο και δοκίμασε ξανά.';

  @override
  String get ekMovedProject =>
      'Ο φάκελος του project μετακινήθηκε και το παλιό build δεν ταιριάζει. Χρειάζεται καθαρισμός.';

  @override
  String get ekLocalChanges => 'Το Flutter SDK έχει δικές σου αλλαγές, οπότε δεν ενημερώνεται αυτόματα.';

  @override
  String get ekDartCode => 'Υπάρχει λάθος στον κώδικα Dart.';

  @override
  String get ekPackages => 'Κάποια πακέτα στο pubspec.yaml δεν ταιριάζουν μεταξύ τους ή δεν υπάρχουν.';

  @override
  String get ekNetwork => 'Πρόβλημα σύνδεσης στο διαδίκτυο.';

  @override
  String get ekTests => 'Κάποια tests απέτυχαν.';

  @override
  String get ekAnalyzer => 'Το analyze βρήκε προβλήματα στον κώδικα.';

  @override
  String get ekUnknown => 'Το βήμα απέτυχε. Αυτά λέει η έξοδος:';

  @override
  String get notifyOk => 'Το build ολοκληρώθηκε';

  @override
  String get notifyFailed => 'Το build απέτυχε';

  @override
  String get notifyCancelled => 'Το build διακόπηκε';

  @override
  String get notifyBlocked =>
      'Οι ειδοποιήσεις είναι κλειστές στα Windows. Άνοιξέ τες από Ρυθμίσεις > Σύστημα > Ειδοποιήσεις και ενέργειες.';

  @override
  String get presetNoAab => 'Όλα -AAB';

  @override
  String get presetNoAabSub => 'Χωρίς Play Store';

  @override
  String get upTitle => 'Ενημέρωση του Flutter';

  @override
  String upIntro(String from) {
    return 'Έχεις την έκδοση $from. Θα τρέξει «flutter upgrade»: κατεβάζει τη νέα έκδοση και τα εργαλεία της.\n\nΧρειάζεται internet και μερικά λεπτά. Τα project σου δεν αλλάζουν.';
  }

  @override
  String get upStart => 'Ξεκίνα';

  @override
  String upRunning(String command) {
    return 'Τρέχει: $command';
  }

  @override
  String get upRunningSub => 'Μη κλείσεις τον υπολογιστή. Μπορεί να φαίνεται σταματημένο όσο κατεβάζει.';

  @override
  String get upDone => 'Το Flutter ενημερώθηκε';

  @override
  String upDoneSub(String from, String to) {
    return 'Από $from σε $to.';
  }

  @override
  String upSame(String version) {
    return 'Έχεις ήδη τη νεότερη έκδοση, $version.';
  }

  @override
  String get upFailed => 'Η ενημέρωση δεν έγινε';

  @override
  String upStill(String version) {
    return 'Έχεις ακόμα την έκδοση $version και συνεχίζει να δουλεύει.';
  }

  @override
  String get upOutput => 'Τι έγραψε το flutter';

  @override
  String get upSeeChanges => 'Δες τι έχει αλλάξει';

  @override
  String get upRepair => 'Διόρθωσέ το και ξαναδοκίμασε';

  @override
  String get upRetry => 'Δοκίμασε ξανά';

  @override
  String upRepairFailed(String error) {
    return 'Η διόρθωση δεν έγινε: $error';
  }

  @override
  String get upGitRunning => 'Ένα πρόγραμμα git τρέχει αυτή τη στιγμή. Περίμενε να τελειώσει ή κλείσε το.';

  @override
  String get upLocalChanges => 'Κάποια αρχεία του Flutter έχουν αλλάξει';

  @override
  String get upLocalChangesMsg =>
      'Το Flutter σταμάτησε για να μη χαθούν αυτές οι αλλαγές. Αφορά τον φάκελο του Flutter, όχι τα project σου.\n\nΔες πρώτα τι έχει αλλάξει, και μετά αποφασίζεις αν θα συνεχίσεις.';

  @override
  String get upUnknownVersion => 'Το Flutter δεν αναγνωρίζει την έκδοσή του';

  @override
  String get upUnknownVersionMsg =>
      'Ο φάκελος του Flutter δεν είναι σε κάποια επίσημη έκδοση, γι\' αυτό σταμάτησε. Δες πρώτα αν υπάρχουν αλλαγές που θέλεις να κρατήσεις.';

  @override
  String get upStatusFailed => 'Δεν μπόρεσε να ελέγξει τα αρχεία του Flutter';

  @override
  String get upStatusFailedMsg => 'Το git δεν απάντησε σωστά. Δες τι λέει ο έλεγχος αρχείων.';

  @override
  String get upLocked => 'Ο φάκελος του Flutter είναι κλειδωμένος';

  @override
  String get upLockedMsg =>
      'Έμεινε ένα κλείδωμα του git, συνήθως από ενημέρωση που διακόπηκε. Αν δεν τρέχει άλλο git, μπορώ να το αφαιρέσω.';

  @override
  String get upLongPaths => 'Κάποια ονόματα αρχείων είναι πολύ μεγάλα';

  @override
  String get upLongPathsMsg =>
      'Τα Windows περιορίζουν το μήκος της διαδρομής. Μπορώ να το επιτρέψω στο git, μόνο για τον φάκελο του Flutter.';

  @override
  String get upNotTrusted => 'Το git δεν εμπιστεύεται τον φάκελο του Flutter';

  @override
  String get upNotTrustedMsg =>
      'Ο φάκελος ανήκει σε άλλον χρήστη των Windows. Αν τον εγκατέστησες εσύ, μπορώ να τον προσθέσω στους έμπιστους φακέλους του git.';

  @override
  String get upNoChannel => 'Το Flutter δεν είναι σε κανάλι ενημερώσεων';

  @override
  String get upNoChannelMsg =>
      'Χωρίς κανάλι δεν ξέρει ποια έκδοση να πάρει. Μπορώ να το γυρίσω στο stable, το κανονικό κανάλι.';

  @override
  String get upNoGit => 'Δεν βρέθηκε το git';

  @override
  String get upNoGitMsg =>
      'Το Flutter ενημερώνεται μέσω git. Εγκατάστησέ το από το git-scm.com, κλείσε και άνοιξε ξανά το Build Studio.';

  @override
  String get upNotOfficial => 'Αυτό το Flutter δεν ήρθε από την επίσημη πηγή';

  @override
  String get upNotOfficialMsg =>
      'Δεν μπορεί να ενημερωθεί από εδώ, ούτε με force. Χρειάζεται νέα εγκατάσταση από το flutter.dev.';

  @override
  String get upNetwork => 'Δεν υπάρχει σύνδεση με τον διακομιστή';

  @override
  String get upNetworkMsg => 'Έλεγξε το internet, το VPN ή το antivirus και δοκίμασε ξανά.';

  @override
  String get upInUse => 'Ένα αρχείο του Flutter χρησιμοποιείται';

  @override
  String get upInUseMsg =>
      'Κλείσε το Android Studio, το VS Code και όποια εφαρμογή Flutter τρέχει, και δοκίμασε ξανά.';

  @override
  String get upDiskFull => 'Γέμισε ο δίσκος';

  @override
  String get upDiskFullMsg => 'Ελευθέρωσε μερικά GB και δοκίμασε ξανά.';

  @override
  String get upStopped => 'Τη σταμάτησες εσύ';

  @override
  String get upStoppedMsg => 'Αν είχε αρχίσει να κατεβάζει, τρέξε την ξανά για να ολοκληρωθεί.';

  @override
  String get upUnknown => 'Άγνωστο σφάλμα';

  @override
  String get upUnknownMsg =>
      'Διάβασε παρακάτω τι έγραψε το flutter. Μπορείς επίσης να ελέγξεις αν έχουν αλλάξει αρχεία του.';

  @override
  String get upReview => 'Τι έχει αλλάξει στο Flutter';

  @override
  String upReviewCmd(String path) {
    return 'Αποτέλεσμα του «git status» στον φάκελο $path';
  }

  @override
  String upReviewFailed(String error) {
    return 'Το git status δεν έτρεξε: $error';
  }

  @override
  String get upNothing => 'Κανένα αρχείο δεν έχει αλλάξει.';

  @override
  String get upModified => 'Αλλαγμένο';

  @override
  String get upAdded => 'Προστέθηκε';

  @override
  String get upDeleted => 'Διαγράφηκε';

  @override
  String get upRenamed => 'Μετονομάστηκε';

  @override
  String get upConflict => 'Σύγκρουση';

  @override
  String get upUntracked => 'Δικό σου αρχείο, μένει';

  @override
  String get upGenerated => 'Το αλλάζει μόνο του το Flutter';

  @override
  String upCommits(int count) {
    return 'Commits που υπάρχουν μόνο εδώ: $count';
  }

  @override
  String upMore(int count) {
    return '…και άλλα $count';
  }

  @override
  String get upForceTitle => 'Αν συνεχίσεις με force';

  @override
  String upForceLoses(int count) {
    return 'Χάνονται οι αλλαγές σε $count αρχεία του Flutter.';
  }

  @override
  String get upForceLosesCommits => 'Φεύγουν και τα commits που υπάρχουν μόνο εδώ.';

  @override
  String get upForceKeeps => 'Τα project σου και τα δικά σου νέα αρχεία δεν πειράζονται.';

  @override
  String get upForceSafe => 'Είναι ασφαλές: το μόνο που άλλαξε το γράφει το ίδιο το Flutter.';

  @override
  String get upForceNothing => 'Δεν χάνεται τίποτα.';

  @override
  String get upKeepBackup => 'Κράτα πρώτα αντίγραφο των αλλαγών';

  @override
  String get upForce => 'Ενημέρωση με force';

  @override
  String get upForceUseless => 'Το force δεν λύνει αυτό το πρόβλημα, γι\' αυτό δεν προσφέρεται.';

  @override
  String upBackupFailed(String error) {
    return 'Δεν κρατήθηκε αντίγραφο, γι\' αυτό δεν άλλαξα τίποτα: $error';
  }

  @override
  String upBackupAt(String path) {
    return 'Αντίγραφο των αλλαγών: $path';
  }

  @override
  String get upBack => 'Πίσω';

  @override
  String get upClose => 'Κλείσιμο';

  @override
  String get licenses => 'Άδειες χρήσης';

  @override
  String get licensesNote => 'Άδεια MIT © 2026 vrakts. Παρακάτω οι άδειες των βιβλιοθηκών που περιέχει.';
}
