import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_el.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('el'), Locale('en')];

  /// No description provided for @errNoSdk.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το Flutter SDK. Βάλε το flutter στο PATH ή διάλεξε το εκτελέσιμο στο Διαγνωστικό.'**
  String get errNoSdk;

  /// No description provided for @fixPickSdk.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή SDK'**
  String get fixPickSdk;

  /// No description provided for @errNoProject.
  ///
  /// In el, this message translates to:
  /// **'Δεν έχεις επιλέξει project.'**
  String get errNoProject;

  /// No description provided for @fixAddProject.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη project'**
  String get fixAddProject;

  /// No description provided for @errNoPubspec.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος δεν είναι Flutter project: λείπει το pubspec.yaml.'**
  String get errNoPubspec;

  /// No description provided for @errBadPubspec.
  ///
  /// In el, this message translates to:
  /// **'Σφάλμα στο pubspec.yaml: {detail}'**
  String errBadPubspec(String detail);

  /// No description provided for @errNotFlutter.
  ///
  /// In el, this message translates to:
  /// **'Το project είναι Dart αλλά όχι Flutter (λείπει το flutter sdk στα dependencies).'**
  String get errNotFlutter;

  /// No description provided for @errNothingSelected.
  ///
  /// In el, this message translates to:
  /// **'Δεν επέλεξες ούτε προετοιμασία ούτε πλατφόρμα για build.'**
  String get errNothingSelected;

  /// No description provided for @fixRemove.
  ///
  /// In el, this message translates to:
  /// **'Αφαίρεση'**
  String get fixRemove;

  /// No description provided for @errWrongHost.
  ///
  /// In el, this message translates to:
  /// **'{target}: δεν μπορεί να γίνει build σε {host}. Υποστηρίζεται μόνο σε {hosts}.'**
  String errWrongHost(String target, String host, String hosts);

  /// No description provided for @errMissingDir.
  ///
  /// In el, this message translates to:
  /// **'{target}: το project δεν έχει φάκελο \"{dir}/\".'**
  String errMissingDir(String target, String dir);

  /// No description provided for @fixAddPlatform.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη {dir}'**
  String fixAddPlatform(String dir);

  /// No description provided for @errModeUnsupported.
  ///
  /// In el, this message translates to:
  /// **'{target}: δεν υποστηρίζει {mode} build (μόνο {modes}).'**
  String errModeUnsupported(String target, String mode, String modes);

  /// No description provided for @errBuildNumber.
  ///
  /// In el, this message translates to:
  /// **'Ο αριθμός build πρέπει να είναι ακέραιος (τώρα: \"{value}\").'**
  String errBuildNumber(String value);

  /// No description provided for @warnBuildName.
  ///
  /// In el, this message translates to:
  /// **'Η έκδοση \"{value}\" δεν είναι της μορφής 1.2.3. Κάποιες πλατφόρμες ίσως την απορρίψουν.'**
  String warnBuildName(String value);

  /// No description provided for @warnObfuscateDebug.
  ///
  /// In el, this message translates to:
  /// **'Το obfuscation δεν εφαρμόζεται σε Debug build· θα αγνοηθεί.'**
  String get warnObfuscateDebug;

  /// No description provided for @infoObfuscateWeb.
  ///
  /// In el, this message translates to:
  /// **'Το obfuscation δεν υποστηρίζεται στο Web· θα αγνοηθεί.'**
  String get infoObfuscateWeb;

  /// No description provided for @errDefine.
  ///
  /// In el, this message translates to:
  /// **'Λάθος dart-define \"{value}\": χρειάζεται μορφή ΚΛΕΙΔΙ=τιμή.'**
  String errDefine(String value);

  /// No description provided for @errDefineFile.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το αρχείο dart-define: {path}'**
  String errDefineFile(String path);

  /// No description provided for @errEntryFile.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το αρχείο εκκίνησης: {path}'**
  String errEntryFile(String path);

  /// No description provided for @infoFlavor.
  ///
  /// In el, this message translates to:
  /// **'Τα flavors ισχύουν μόνο για Android, iOS και macOS· θα αγνοηθεί.'**
  String get infoFlavor;

  /// No description provided for @infoSplitPerAbi.
  ///
  /// In el, this message translates to:
  /// **'Το \"APK ανά αρχιτεκτονική\" ισχύει μόνο για Android APK.'**
  String get infoSplitPerAbi;

  /// No description provided for @infoWebOptions.
  ///
  /// In el, this message translates to:
  /// **'Οι επιλογές Web (WASM, base href) ισχύουν μόνο για το Web.'**
  String get infoWebOptions;

  /// No description provided for @errBaseHref.
  ///
  /// In el, this message translates to:
  /// **'Το base href πρέπει να αρχίζει και να τελειώνει με \"/\" (π.χ. /app/).'**
  String get errBaseHref;

  /// No description provided for @infoCleanOnly.
  ///
  /// In el, this message translates to:
  /// **'Το flutter clean χωρίς build σβήνει τον φάκελο build.'**
  String get infoCleanOnly;

  /// No description provided for @durSeconds.
  ///
  /// In el, this message translates to:
  /// **'{s} δευτ.'**
  String durSeconds(int s);

  /// No description provided for @durMinutes.
  ///
  /// In el, this message translates to:
  /// **'{m}:{ss} λεπτά'**
  String durMinutes(int m, String ss);

  /// No description provided for @durHours.
  ///
  /// In el, this message translates to:
  /// **'{h} ώ. {m} λ.'**
  String durHours(int h, int m);

  /// No description provided for @logSaveFailed.
  ///
  /// In el, this message translates to:
  /// **'Αποτυχία αποθήκευσης ρυθμίσεων: {error}'**
  String logSaveFailed(String error);

  /// No description provided for @errAddProject.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος δεν περιέχει pubspec.yaml, άρα δεν είναι Flutter project:\n{path}'**
  String errAddProject(String path);

  /// No description provided for @errCannotStart.
  ///
  /// In el, this message translates to:
  /// **'Αδυναμία εκτέλεσης: {reason}'**
  String errCannotStart(String reason);

  /// No description provided for @logStepCancelled.
  ///
  /// In el, this message translates to:
  /// **'{step}: διακόπηκε'**
  String logStepCancelled(String step);

  /// No description provided for @logStepFailed.
  ///
  /// In el, this message translates to:
  /// **'{step}: απέτυχε με κωδικό {code} ({time})'**
  String logStepFailed(String step, int code, String time);

  /// No description provided for @logRunDone.
  ///
  /// In el, this message translates to:
  /// **'Ολοκληρώθηκε σε {time}'**
  String logRunDone(String time);

  /// No description provided for @logRunCancelled.
  ///
  /// In el, this message translates to:
  /// **'Διακόπηκε μετά από {time}'**
  String logRunCancelled(String time);

  /// No description provided for @logRunFailed.
  ///
  /// In el, this message translates to:
  /// **'Τελείωσε με σφάλματα σε {time}'**
  String logRunFailed(String time);

  /// No description provided for @logStopping.
  ///
  /// In el, this message translates to:
  /// **'Διακοπή…'**
  String get logStopping;

  /// No description provided for @exportProgress.
  ///
  /// In el, this message translates to:
  /// **'Αντιγραφή {name}…'**
  String exportProgress(String name);

  /// No description provided for @exportDone.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 αρχείο αντιγράφηκε στο {path}} other{{count} αρχεία αντιγράφηκαν στο {path}}}'**
  String exportDone(int count, String path);

  /// No description provided for @exportFailed.
  ///
  /// In el, this message translates to:
  /// **'Αποτυχία αντιγραφής: {error}'**
  String exportFailed(String error);

  /// No description provided for @doctorExitCode.
  ///
  /// In el, this message translates to:
  /// **'Το flutter doctor τερμάτισε με κωδικό {code}.'**
  String doctorExitCode(int code);

  /// No description provided for @toolAddPlatform.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη πλατφόρμας {dir}'**
  String toolAddPlatform(String dir);

  /// No description provided for @subWindows.
  ///
  /// In el, this message translates to:
  /// **'Εφαρμογή .exe'**
  String get subWindows;

  /// No description provided for @subLinux.
  ///
  /// In el, this message translates to:
  /// **'Εκτελέσιμο bundle'**
  String get subLinux;

  /// No description provided for @subMacos.
  ///
  /// In el, this message translates to:
  /// **'Εφαρμογή .app'**
  String get subMacos;

  /// No description provided for @subApk.
  ///
  /// In el, this message translates to:
  /// **'Για απευθείας εγκατάσταση'**
  String get subApk;

  /// No description provided for @subAab.
  ///
  /// In el, this message translates to:
  /// **'Για το Google Play'**
  String get subAab;

  /// No description provided for @subIos.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς υπογραφή'**
  String get subIos;

  /// No description provided for @subIpa.
  ///
  /// In el, this message translates to:
  /// **'Για το App Store'**
  String get subIpa;

  /// No description provided for @subWeb.
  ///
  /// In el, this message translates to:
  /// **'Στατικός ιστότοπος'**
  String get subWeb;

  /// No description provided for @prepDoctor.
  ///
  /// In el, this message translates to:
  /// **'Διαγνωστικός έλεγχος του SDK'**
  String get prepDoctor;

  /// No description provided for @prepClean.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή παλιών build'**
  String get prepClean;

  /// No description provided for @prepPubGet.
  ///
  /// In el, this message translates to:
  /// **'Λήψη πακέτων'**
  String get prepPubGet;

  /// No description provided for @prepPubUpgrade.
  ///
  /// In el, this message translates to:
  /// **'Αναβάθμιση πακέτων'**
  String get prepPubUpgrade;

  /// No description provided for @prepAnalyze.
  ///
  /// In el, this message translates to:
  /// **'Στατικός έλεγχος κώδικα'**
  String get prepAnalyze;

  /// No description provided for @prepTest.
  ///
  /// In el, this message translates to:
  /// **'Εκτέλεση των tests'**
  String get prepTest;

  /// No description provided for @sdkNotFound.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το flutter.'**
  String get sdkNotFound;

  /// No description provided for @sdkMissingFile.
  ///
  /// In el, this message translates to:
  /// **'Το αρχείο δεν υπάρχει: {path}'**
  String sdkMissingFile(String path);

  /// No description provided for @sdkBadResponse.
  ///
  /// In el, this message translates to:
  /// **'Το flutter δεν απάντησε σωστά ({detail}).'**
  String sdkBadResponse(String detail);

  /// No description provided for @sdkFailed.
  ///
  /// In el, this message translates to:
  /// **'Αποτυχία εκτέλεσης του flutter: {detail}'**
  String sdkFailed(String detail);

  /// No description provided for @cancel.
  ///
  /// In el, this message translates to:
  /// **'Άκυρο'**
  String get cancel;

  /// No description provided for @continueLabel.
  ///
  /// In el, this message translates to:
  /// **'Συνέχεια'**
  String get continueLabel;

  /// No description provided for @ok.
  ///
  /// In el, this message translates to:
  /// **'Εντάξει'**
  String get ok;

  /// No description provided for @tileOnlyOn.
  ///
  /// In el, this message translates to:
  /// **'Μόνο σε {hosts}'**
  String tileOnlyOn(String hosts);

  /// No description provided for @tileWrongHostTip.
  ///
  /// In el, this message translates to:
  /// **'{target}: δεν γίνεται build σε {host}. Χρειάζεται {hosts}.'**
  String tileWrongHostTip(String target, String host, String hosts);

  /// No description provided for @tileMissingDir.
  ///
  /// In el, this message translates to:
  /// **'Λείπει {dir}/'**
  String tileMissingDir(String dir);

  /// No description provided for @tileMissingDirTip.
  ///
  /// In el, this message translates to:
  /// **'Το project δεν έχει φάκελο {dir}/. Επίλεξέ το και πάτα «Προσθήκη» στα μηνύματα από κάτω.'**
  String tileMissingDirTip(String dir);

  /// No description provided for @busyAlready.
  ///
  /// In el, this message translates to:
  /// **'Τρέχει ήδη μια εργασία.'**
  String get busyAlready;

  /// No description provided for @cannotStart.
  ///
  /// In el, this message translates to:
  /// **'Δεν μπορεί να ξεκινήσει'**
  String get cannotStart;

  /// No description provided for @noTargetBuildable.
  ///
  /// In el, this message translates to:
  /// **'Καμία πλατφόρμα δεν μπορεί να χτιστεί'**
  String get noTargetBuildable;

  /// No description provided for @unavailableTargets.
  ///
  /// In el, this message translates to:
  /// **'Μη διαθέσιμες πλατφόρμες'**
  String get unavailableTargets;

  /// No description provided for @onlyPrepWillRun.
  ///
  /// In el, this message translates to:
  /// **'Θα τρέξει μόνο η προετοιμασία.'**
  String get onlyPrepWillRun;

  /// No description provided for @continueOnlyWith.
  ///
  /// In el, this message translates to:
  /// **'Να συνεχίσω μόνο με: {names};'**
  String continueOnlyWith(String names);

  /// No description provided for @continueWithout.
  ///
  /// In el, this message translates to:
  /// **'Συνέχεια χωρίς αυτές'**
  String get continueWithout;

  /// No description provided for @commandsTitle.
  ///
  /// In el, this message translates to:
  /// **'Εντολές που θα εκτελεστούν'**
  String get commandsTitle;

  /// No description provided for @nothing.
  ///
  /// In el, this message translates to:
  /// **'(τίποτα)'**
  String get nothing;

  /// No description provided for @copy.
  ///
  /// In el, this message translates to:
  /// **'Αντιγραφή'**
  String get copy;

  /// No description provided for @commandsCopied.
  ///
  /// In el, this message translates to:
  /// **'Οι εντολές αντιγράφηκαν.'**
  String get commandsCopied;

  /// No description provided for @close.
  ///
  /// In el, this message translates to:
  /// **'Κλείσιμο'**
  String get close;

  /// No description provided for @invalidProject.
  ///
  /// In el, this message translates to:
  /// **'Μη έγκυρο project'**
  String get invalidProject;

  /// No description provided for @addPlatformTitle.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη πλατφόρμας'**
  String get addPlatformTitle;

  /// No description provided for @addPlatformMessage.
  ///
  /// In el, this message translates to:
  /// **'Θα τρέξει:\n\nflutter create --platforms={dir} .\n\nΠροσθέτει τον φάκελο {dir}/ στο project χωρίς να αλλάξει τον κώδικά σου (μπορεί να ενημερώσει αρχεία όπως .metadata).'**
  String addPlatformMessage(String dir);

  /// No description provided for @add.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη'**
  String get add;

  /// No description provided for @navBuild.
  ///
  /// In el, this message translates to:
  /// **'Build'**
  String get navBuild;

  /// No description provided for @navDoctor.
  ///
  /// In el, this message translates to:
  /// **'Διαγνωστικό'**
  String get navDoctor;

  /// No description provided for @navHistory.
  ///
  /// In el, this message translates to:
  /// **'Ιστορικό'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In el, this message translates to:
  /// **'Ρυθμίσεις'**
  String get navSettings;

  /// No description provided for @checkingFlutter.
  ///
  /// In el, this message translates to:
  /// **'Έλεγχος Flutter…'**
  String get checkingFlutter;

  /// No description provided for @noSdk.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς Flutter SDK'**
  String get noSdk;

  /// No description provided for @runningStep.
  ///
  /// In el, this message translates to:
  /// **'Εκτελείται: {step}'**
  String runningStep(String step);

  /// No description provided for @autosaveTip.
  ///
  /// In el, this message translates to:
  /// **'Οι ρυθμίσεις αποθηκεύονται αυτόματα'**
  String get autosaveTip;

  /// No description provided for @savedAt.
  ///
  /// In el, this message translates to:
  /// **'Αποθηκεύτηκε {time}'**
  String savedAt(String time);

  /// No description provided for @console.
  ///
  /// In el, this message translates to:
  /// **'Κονσόλα'**
  String get console;

  /// No description provided for @filterAll.
  ///
  /// In el, this message translates to:
  /// **'Όλα'**
  String get filterAll;

  /// No description provided for @filterProblems.
  ///
  /// In el, this message translates to:
  /// **'Προβλήματα'**
  String get filterProblems;

  /// No description provided for @filterProblemsTip.
  ///
  /// In el, this message translates to:
  /// **'Προειδοποιήσεις και σφάλματα'**
  String get filterProblemsTip;

  /// No description provided for @filterErrors.
  ///
  /// In el, this message translates to:
  /// **'Σφάλματα'**
  String get filterErrors;

  /// No description provided for @filterErrorsTip.
  ///
  /// In el, this message translates to:
  /// **'Μόνο σφάλματα'**
  String get filterErrorsTip;

  /// No description provided for @search.
  ///
  /// In el, this message translates to:
  /// **'Αναζήτηση…'**
  String get search;

  /// No description provided for @noWrap.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς αναδίπλωση'**
  String get noWrap;

  /// No description provided for @wrapLines.
  ///
  /// In el, this message translates to:
  /// **'Αναδίπλωση γραμμών'**
  String get wrapLines;

  /// No description provided for @actions.
  ///
  /// In el, this message translates to:
  /// **'Ενέργειες'**
  String get actions;

  /// No description provided for @linesCopied.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{Αντιγράφηκε 1 γραμμή.} other{Αντιγράφηκαν {count} γραμμές.}}'**
  String linesCopied(int count);

  /// No description provided for @copyVisible.
  ///
  /// In el, this message translates to:
  /// **'Αντιγραφή ορατών'**
  String get copyVisible;

  /// No description provided for @saveToFile.
  ///
  /// In el, this message translates to:
  /// **'Αποθήκευση σε αρχείο…'**
  String get saveToFile;

  /// No description provided for @clear.
  ///
  /// In el, this message translates to:
  /// **'Καθαρισμός'**
  String get clear;

  /// No description provided for @outputAppearsHere.
  ///
  /// In el, this message translates to:
  /// **'Η έξοδος θα εμφανιστεί εδώ.'**
  String get outputAppearsHere;

  /// No description provided for @noLineMatches.
  ///
  /// In el, this message translates to:
  /// **'Καμία γραμμή δεν ταιριάζει.'**
  String get noLineMatches;

  /// No description provided for @textFiles.
  ///
  /// In el, this message translates to:
  /// **'Κείμενο'**
  String get textFiles;

  /// No description provided for @save.
  ///
  /// In el, this message translates to:
  /// **'Αποθήκευση'**
  String get save;

  /// No description provided for @savedTo.
  ///
  /// In el, this message translates to:
  /// **'Αποθηκεύτηκε: {path}'**
  String savedTo(String path);

  /// No description provided for @stateIdle.
  ///
  /// In el, this message translates to:
  /// **'Σε αναμονή'**
  String get stateIdle;

  /// No description provided for @stateRunning.
  ///
  /// In el, this message translates to:
  /// **'Εκτελείται'**
  String get stateRunning;

  /// No description provided for @stateSucceeded.
  ///
  /// In el, this message translates to:
  /// **'Επιτυχία'**
  String get stateSucceeded;

  /// No description provided for @stateFailed.
  ///
  /// In el, this message translates to:
  /// **'Απέτυχε'**
  String get stateFailed;

  /// No description provided for @stateCancelled.
  ///
  /// In el, this message translates to:
  /// **'Διακόπηκε'**
  String get stateCancelled;

  /// No description provided for @nothingRunYet.
  ///
  /// In el, this message translates to:
  /// **'Δεν έχει τρέξει τίποτα ακόμα'**
  String get nothingRunYet;

  /// No description provided for @pickAndPressBuild.
  ///
  /// In el, this message translates to:
  /// **'Διάλεξε πλατφόρμες και πάτα Build (F5).'**
  String get pickAndPressBuild;

  /// No description provided for @stepOf.
  ///
  /// In el, this message translates to:
  /// **'Βήμα {n}/{total}: {step}'**
  String stepOf(int n, int total, String step);

  /// No description provided for @stepFilterTip.
  ///
  /// In el, this message translates to:
  /// **'Πάτα για να δεις μόνο την έξοδο αυτού του βήματος'**
  String get stepFilterTip;

  /// No description provided for @exitCode.
  ///
  /// In el, this message translates to:
  /// **'Κωδικός εξόδου: {code}'**
  String exitCode(int code);

  /// No description provided for @results.
  ///
  /// In el, this message translates to:
  /// **'Αποτελέσματα'**
  String get results;

  /// No description provided for @filesCount.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 αρχείο} other{{count} αρχεία}}'**
  String filesCount(int count);

  /// No description provided for @collectNow.
  ///
  /// In el, this message translates to:
  /// **'Συλλογή στον φάκελο εξόδου'**
  String get collectNow;

  /// No description provided for @collectAgain.
  ///
  /// In el, this message translates to:
  /// **'Ξανά συλλογή'**
  String get collectAgain;

  /// No description provided for @outputFolderLabel.
  ///
  /// In el, this message translates to:
  /// **'Φάκελος εξόδου'**
  String get outputFolderLabel;

  /// No description provided for @notCollectedYet.
  ///
  /// In el, this message translates to:
  /// **'Τα αρχεία είναι ακόμα μέσα στον φάκελο build του project. Πάτα «Συλλογή» για να αντιγραφούν στον φάκελο εξόδου με καθαρά ονόματα.'**
  String get notCollectedYet;

  /// No description provided for @openFolder.
  ///
  /// In el, this message translates to:
  /// **'Άνοιγμα φακέλου'**
  String get openFolder;

  /// No description provided for @inBuildFolder.
  ///
  /// In el, this message translates to:
  /// **'στο build/'**
  String get inBuildFolder;

  /// No description provided for @showInFolder.
  ///
  /// In el, this message translates to:
  /// **'Εμφάνιση στον φάκελο'**
  String get showInFolder;

  /// No description provided for @copyPath.
  ///
  /// In el, this message translates to:
  /// **'Αντιγραφή διαδρομής'**
  String get copyPath;

  /// No description provided for @pathCopied.
  ///
  /// In el, this message translates to:
  /// **'Η διαδρομή αντιγράφηκε.'**
  String get pathCopied;

  /// No description provided for @open.
  ///
  /// In el, this message translates to:
  /// **'Άνοιγμα'**
  String get open;

  /// No description provided for @outputSectionTitle.
  ///
  /// In el, this message translates to:
  /// **'Φάκελος εξόδου'**
  String get outputSectionTitle;

  /// No description provided for @outputSectionSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Εδώ μαζεύονται όλα τα builds, με καθαρά ονόματα ανά πλατφόρμα'**
  String get outputSectionSubtitle;

  /// No description provided for @outputFolderDefault.
  ///
  /// In el, this message translates to:
  /// **'Προεπιλογή: ο φάκελος dist μέσα στο project'**
  String get outputFolderDefault;

  /// No description provided for @chooseFolder.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή φακέλου'**
  String get chooseFolder;

  /// No description provided for @autoCollect.
  ///
  /// In el, this message translates to:
  /// **'Συλλογή αυτόματα μετά από κάθε build'**
  String get autoCollect;

  /// No description provided for @autoCollectSub.
  ///
  /// In el, this message translates to:
  /// **'Αλλιώς με το κουμπί «Συλλογή» στα αποτελέσματα'**
  String get autoCollectSub;

  /// No description provided for @versionFolder.
  ///
  /// In el, this message translates to:
  /// **'Υποφάκελος ανά έκδοση'**
  String get versionFolder;

  /// No description provided for @versionFolderSub.
  ///
  /// In el, this message translates to:
  /// **'π.χ. dist/my_app-1.2.0/: οι παλιές εκδόσεις μένουν ως έχουν'**
  String get versionFolderSub;

  /// No description provided for @zipFolders.
  ///
  /// In el, this message translates to:
  /// **'Συμπίεση φακέλων σε .zip'**
  String get zipFolders;

  /// No description provided for @zipFoldersSub.
  ///
  /// In el, this message translates to:
  /// **'Τα Windows, Linux, Web και .app είναι φάκελοι και γίνονται ένα .zip. Τα APK, AAB και IPA είναι ήδη αρχεία και αντιγράφονται ως έχουν.'**
  String get zipFoldersSub;

  /// No description provided for @exampleResult.
  ///
  /// In el, this message translates to:
  /// **'Παράδειγμα αποτελέσματος:'**
  String get exampleResult;

  /// No description provided for @platforms.
  ///
  /// In el, this message translates to:
  /// **'Πλατφόρμες'**
  String get platforms;

  /// No description provided for @platformsSub.
  ///
  /// In el, this message translates to:
  /// **'Τι θα χτιστεί σε αυτόν τον υπολογιστή ({host})'**
  String platformsSub(String host);

  /// No description provided for @preparation.
  ///
  /// In el, this message translates to:
  /// **'Προετοιμασία'**
  String get preparation;

  /// No description provided for @preparationSub.
  ///
  /// In el, this message translates to:
  /// **'Τρέχουν πριν από τα builds, με αυτή τη σειρά'**
  String get preparationSub;

  /// No description provided for @quickSelect.
  ///
  /// In el, this message translates to:
  /// **'Γρήγορη επιλογή'**
  String get quickSelect;

  /// No description provided for @selAvailable.
  ///
  /// In el, this message translates to:
  /// **'Όλες οι διαθέσιμες'**
  String get selAvailable;

  /// No description provided for @selDesktop.
  ///
  /// In el, this message translates to:
  /// **'Desktop αυτού του υπολογιστή'**
  String get selDesktop;

  /// No description provided for @selStores.
  ///
  /// In el, this message translates to:
  /// **'Για καταστήματα (AAB/IPA)'**
  String get selStores;

  /// No description provided for @selNone.
  ///
  /// In el, this message translates to:
  /// **'Καμία'**
  String get selNone;

  /// No description provided for @onlyInteger.
  ///
  /// In el, this message translates to:
  /// **'Μόνο ακέραιος'**
  String get onlyInteger;

  /// No description provided for @modeAndVersion.
  ///
  /// In el, this message translates to:
  /// **'Λειτουργία & έκδοση'**
  String get modeAndVersion;

  /// No description provided for @buildNameLabel.
  ///
  /// In el, this message translates to:
  /// **'Έκδοση (build name)'**
  String get buildNameLabel;

  /// No description provided for @emptyFromPubspec.
  ///
  /// In el, this message translates to:
  /// **'Κενό = από το pubspec'**
  String get emptyFromPubspec;

  /// No description provided for @buildNumberLabel.
  ///
  /// In el, this message translates to:
  /// **'Αριθμός build'**
  String get buildNumberLabel;

  /// No description provided for @increment.
  ///
  /// In el, this message translates to:
  /// **'Αύξηση κατά 1'**
  String get increment;

  /// No description provided for @advanced.
  ///
  /// In el, this message translates to:
  /// **'Προχωρημένες επιλογές'**
  String get advanced;

  /// No description provided for @advancedNone.
  ///
  /// In el, this message translates to:
  /// **'Obfuscation, dart-define, flavors, web…'**
  String get advancedNone;

  /// No description provided for @advancedActive.
  ///
  /// In el, this message translates to:
  /// **'{count} ενεργές'**
  String advancedActive(int count);

  /// No description provided for @obfuscate.
  ///
  /// In el, this message translates to:
  /// **'Obfuscation κώδικα Dart'**
  String get obfuscate;

  /// No description provided for @obfuscateSub.
  ///
  /// In el, this message translates to:
  /// **'--obfuscate με αποθήκευση των symbols (όχι στο Web)'**
  String get obfuscateSub;

  /// No description provided for @symbolsFolder.
  ///
  /// In el, this message translates to:
  /// **'Φάκελος debug symbols'**
  String get symbolsFolder;

  /// No description provided for @definesLabel.
  ///
  /// In el, this message translates to:
  /// **'dart-define (ένα ΚΛΕΙΔΙ=τιμή ανά γραμμή)'**
  String get definesLabel;

  /// No description provided for @defineFileLabel.
  ///
  /// In el, this message translates to:
  /// **'Αρχείο dart-define (.json / .env)'**
  String get defineFileLabel;

  /// No description provided for @chooseFile.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή αρχείου'**
  String get chooseFile;

  /// No description provided for @flavorHint.
  ///
  /// In el, this message translates to:
  /// **'π.χ. production'**
  String get flavorHint;

  /// No description provided for @entryFile.
  ///
  /// In el, this message translates to:
  /// **'Αρχείο εκκίνησης'**
  String get entryFile;

  /// No description provided for @splitPerAbi.
  ///
  /// In el, this message translates to:
  /// **'APK ανά αρχιτεκτονική'**
  String get splitPerAbi;

  /// No description provided for @splitPerAbiSub.
  ///
  /// In el, this message translates to:
  /// **'--split-per-abi: μικρότερα αρχεία APK'**
  String get splitPerAbiSub;

  /// No description provided for @wasm.
  ///
  /// In el, this message translates to:
  /// **'Web σε WebAssembly'**
  String get wasm;

  /// No description provided for @extraArgs.
  ///
  /// In el, this message translates to:
  /// **'Επιπλέον ορίσματα για κάθε build'**
  String get extraArgs;

  /// No description provided for @verbose.
  ///
  /// In el, this message translates to:
  /// **'Αναλυτική έξοδος (-v)'**
  String get verbose;

  /// No description provided for @allReady.
  ///
  /// In el, this message translates to:
  /// **'Όλα έτοιμα για build.'**
  String get allReady;

  /// No description provided for @stopButton.
  ///
  /// In el, this message translates to:
  /// **'Διακοπή  (Shift+F5)'**
  String get stopButton;

  /// No description provided for @buildButton.
  ///
  /// In el, this message translates to:
  /// **'Build  ·  {count, plural, =1{1 βήμα} other{{count} βήματα}}'**
  String buildButton(int count);

  /// No description provided for @previewCommands.
  ///
  /// In el, this message translates to:
  /// **'Προεπισκόπηση εντολών'**
  String get previewCommands;

  /// No description provided for @openBuildFolder.
  ///
  /// In el, this message translates to:
  /// **'Άνοιγμα φακέλου build'**
  String get openBuildFolder;

  /// No description provided for @lastTime.
  ///
  /// In el, this message translates to:
  /// **'Το ίδιο build την προηγούμενη φορά: {time}'**
  String lastTime(String time);

  /// No description provided for @errorsCount.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 σφάλμα} other{{count} σφάλματα}}'**
  String errorsCount(int count);

  /// No description provided for @warningsCount.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 προειδοποίηση} other{{count} προειδοποιήσεις}}'**
  String warningsCount(int count);

  /// No description provided for @notesCount.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 σημείωση} other{{count} σημειώσεις}}'**
  String notesCount(int count);

  /// No description provided for @less.
  ///
  /// In el, this message translates to:
  /// **'Λιγότερα'**
  String get less;

  /// No description provided for @tabSettings.
  ///
  /// In el, this message translates to:
  /// **'Ρυθμίσεις'**
  String get tabSettings;

  /// No description provided for @tabRun.
  ///
  /// In el, this message translates to:
  /// **'Εκτέλεση'**
  String get tabRun;

  /// No description provided for @changeProject.
  ///
  /// In el, this message translates to:
  /// **'Αλλαγή project'**
  String get changeProject;

  /// No description provided for @addProjectEllipsis.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη project…'**
  String get addProjectEllipsis;

  /// No description provided for @folderExists.
  ///
  /// In el, this message translates to:
  /// **'Υπάρχει ο φάκελος {dir}/'**
  String folderExists(String dir);

  /// No description provided for @refreshProject.
  ///
  /// In el, this message translates to:
  /// **'Ανανέωση στοιχείων project'**
  String get refreshProject;

  /// No description provided for @terminalHere.
  ///
  /// In el, this message translates to:
  /// **'Τερματικό εδώ'**
  String get terminalHere;

  /// No description provided for @more.
  ///
  /// In el, this message translates to:
  /// **'Περισσότερα'**
  String get more;

  /// No description provided for @removeFromList.
  ///
  /// In el, this message translates to:
  /// **'Αφαίρεση από τη λίστα'**
  String get removeFromList;

  /// No description provided for @removeFromListMsg.
  ///
  /// In el, this message translates to:
  /// **'Το project θα αφαιρεθεί από το Build Studio μαζί με τις ρυθμίσεις του. Τα αρχεία του στον δίσκο δεν αγγίζονται.'**
  String get removeFromListMsg;

  /// No description provided for @welcomeTitle.
  ///
  /// In el, this message translates to:
  /// **'Καλώς ήρθες στο Build Studio'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In el, this message translates to:
  /// **'Πρόσθεσε τον φάκελο ενός Flutter project (εκεί που βρίσκεται το pubspec.yaml) για να το χτίσεις για Windows, Android, Web και άλλες πλατφόρμες με ένα κλικ.'**
  String get welcomeText;

  /// No description provided for @noSdkSeeDoctor.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε Flutter SDK: δες το Διαγνωστικό'**
  String get noSdkSeeDoctor;

  /// No description provided for @sdkOk.
  ///
  /// In el, this message translates to:
  /// **'Εντάξει'**
  String get sdkOk;

  /// No description provided for @sdkMissing.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε'**
  String get sdkMissing;

  /// No description provided for @executable.
  ///
  /// In el, this message translates to:
  /// **'Εκτελέσιμο'**
  String get executable;

  /// No description provided for @version.
  ///
  /// In el, this message translates to:
  /// **'Έκδοση'**
  String get version;

  /// No description provided for @channel.
  ///
  /// In el, this message translates to:
  /// **'Κανάλι'**
  String get channel;

  /// No description provided for @autoDetect.
  ///
  /// In el, this message translates to:
  /// **'Αυτόματος εντοπισμός'**
  String get autoDetect;

  /// No description provided for @chooseExe.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή εκτελέσιμου…'**
  String get chooseExe;

  /// No description provided for @recheck.
  ///
  /// In el, this message translates to:
  /// **'Επανέλεγχος'**
  String get recheck;

  /// No description provided for @sdkFolder.
  ///
  /// In el, this message translates to:
  /// **'Φάκελος SDK'**
  String get sdkFolder;

  /// No description provided for @doctorIntro.
  ///
  /// In el, this message translates to:
  /// **'Ελέγχει αν είναι εγκατεστημένα όσα χρειάζονται για κάθε πλατφόρμα'**
  String get doctorIntro;

  /// No description provided for @lastCheck.
  ///
  /// In el, this message translates to:
  /// **'Τελευταίος έλεγχος: {time}'**
  String lastCheck(String time);

  /// No description provided for @copyReport.
  ///
  /// In el, this message translates to:
  /// **'Αντιγραφή αναφοράς'**
  String get copyReport;

  /// No description provided for @reportCopied.
  ///
  /// In el, this message translates to:
  /// **'Η αναφορά αντιγράφηκε.'**
  String get reportCopied;

  /// No description provided for @stop.
  ///
  /// In el, this message translates to:
  /// **'Διακοπή'**
  String get stop;

  /// No description provided for @run.
  ///
  /// In el, this message translates to:
  /// **'Εκτέλεση'**
  String get run;

  /// No description provided for @again.
  ///
  /// In el, this message translates to:
  /// **'Ξανά'**
  String get again;

  /// No description provided for @doctorWait.
  ///
  /// In el, this message translates to:
  /// **'Ο έλεγχος μπορεί να πάρει έως ένα λεπτό…'**
  String get doctorWait;

  /// No description provided for @doctorPress.
  ///
  /// In el, this message translates to:
  /// **'Πάτα «Εκτέλεση» για διαγνωστικό έλεγχο.'**
  String get doctorPress;

  /// No description provided for @hideFullOutput.
  ///
  /// In el, this message translates to:
  /// **'Απόκρυψη πλήρους εξόδου'**
  String get hideFullOutput;

  /// No description provided for @fullOutput.
  ///
  /// In el, this message translates to:
  /// **'Πλήρης έξοδος'**
  String get fullOutput;

  /// No description provided for @doctorAllGood.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκαν προβλήματα.'**
  String get doctorAllGood;

  /// No description provided for @doctorIssues.
  ///
  /// In el, this message translates to:
  /// **'Θέματα σε {issues} από {total} κατηγορίες. Οι πλατφόρμες που σχετίζονται ίσως δεν χτίζονται.'**
  String doctorIssues(int issues, int total);

  /// No description provided for @runs.
  ///
  /// In el, this message translates to:
  /// **'Εκτελέσεις'**
  String get runs;

  /// No description provided for @successRate.
  ///
  /// In el, this message translates to:
  /// **'Επιτυχία'**
  String get successRate;

  /// No description provided for @avgDuration.
  ///
  /// In el, this message translates to:
  /// **'Μέση διάρκεια'**
  String get avgDuration;

  /// No description provided for @onlyCurrent.
  ///
  /// In el, this message translates to:
  /// **'Μόνο το τρέχον project'**
  String get onlyCurrent;

  /// No description provided for @clearHistory.
  ///
  /// In el, this message translates to:
  /// **'Καθαρισμός ιστορικού'**
  String get clearHistory;

  /// No description provided for @clearHistoryMsg.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{Να διαγραφεί η 1 εγγραφή;} other{Να διαγραφούν όλες οι {count} εγγραφές;}}'**
  String clearHistoryMsg(int count);

  /// No description provided for @delete.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή'**
  String get delete;

  /// No description provided for @noRunsYet.
  ///
  /// In el, this message translates to:
  /// **'Δεν υπάρχουν ακόμα εκτελέσεις.'**
  String get noRunsYet;

  /// No description provided for @failedSteps.
  ///
  /// In el, this message translates to:
  /// **'Απέτυχε: {steps}'**
  String failedSteps(String steps);

  /// No description provided for @showResult.
  ///
  /// In el, this message translates to:
  /// **'Εμφάνιση αποτελέσματος'**
  String get showResult;

  /// No description provided for @restoreSettings.
  ///
  /// In el, this message translates to:
  /// **'Φόρτωση αυτών των ρυθμίσεων στο project'**
  String get restoreSettings;

  /// No description provided for @appearance.
  ///
  /// In el, this message translates to:
  /// **'Εμφάνιση'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In el, this message translates to:
  /// **'Σύστημα'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In el, this message translates to:
  /// **'Φωτεινό'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In el, this message translates to:
  /// **'Σκοτεινό'**
  String get themeDark;

  /// No description provided for @color.
  ///
  /// In el, this message translates to:
  /// **'Χρώμα'**
  String get color;

  /// No description provided for @compactConsole.
  ///
  /// In el, this message translates to:
  /// **'Μικρότερη γραμματοσειρά κονσόλας'**
  String get compactConsole;

  /// No description provided for @language.
  ///
  /// In el, this message translates to:
  /// **'Γλώσσα / Language'**
  String get language;

  /// No description provided for @langSystem.
  ///
  /// In el, this message translates to:
  /// **'Σύστημα'**
  String get langSystem;

  /// No description provided for @execution.
  ///
  /// In el, this message translates to:
  /// **'Εκτέλεση'**
  String get execution;

  /// No description provided for @stopOnError.
  ///
  /// In el, this message translates to:
  /// **'Διακοπή στο πρώτο σφάλμα'**
  String get stopOnError;

  /// No description provided for @stopOnErrorSub.
  ///
  /// In el, this message translates to:
  /// **'Αλλιώς συνεχίζει με τις υπόλοιπες πλατφόρμες'**
  String get stopOnErrorSub;

  /// No description provided for @soundOnFinish.
  ///
  /// In el, this message translates to:
  /// **'Ήχος στο τέλος'**
  String get soundOnFinish;

  /// No description provided for @data.
  ///
  /// In el, this message translates to:
  /// **'Δεδομένα'**
  String get data;

  /// No description provided for @dataSub.
  ///
  /// In el, this message translates to:
  /// **'Οι ρυθμίσεις αποθηκεύονται αυτόματα σε κάθε αλλαγή'**
  String get dataSub;

  /// No description provided for @exportSettings.
  ///
  /// In el, this message translates to:
  /// **'Εξαγωγή ρυθμίσεων'**
  String get exportSettings;

  /// No description provided for @importSettings.
  ///
  /// In el, this message translates to:
  /// **'Εισαγωγή ρυθμίσεων'**
  String get importSettings;

  /// No description provided for @resetAll.
  ///
  /// In el, this message translates to:
  /// **'Επαναφορά όλων'**
  String get resetAll;

  /// No description provided for @shortcuts.
  ///
  /// In el, this message translates to:
  /// **'Συντομεύσεις'**
  String get shortcuts;

  /// No description provided for @keysBuild.
  ///
  /// In el, this message translates to:
  /// **'F5  ή  Ctrl+Enter'**
  String get keysBuild;

  /// No description provided for @switchPage.
  ///
  /// In el, this message translates to:
  /// **'Αλλαγή σελίδας'**
  String get switchPage;

  /// No description provided for @exportedTo.
  ///
  /// In el, this message translates to:
  /// **'Εξήχθησαν στο {path}'**
  String exportedTo(String path);

  /// No description provided for @importMsg.
  ///
  /// In el, this message translates to:
  /// **'Θα αντικατασταθούν οι τρέχουσες ρυθμίσεις με {projects} projects και {history} εγγραφές ιστορικού.'**
  String importMsg(int projects, int history);

  /// No description provided for @import.
  ///
  /// In el, this message translates to:
  /// **'Εισαγωγή'**
  String get import;

  /// No description provided for @settingsLoaded.
  ///
  /// In el, this message translates to:
  /// **'Οι ρυθμίσεις φορτώθηκαν.'**
  String get settingsLoaded;

  /// No description provided for @invalidFile.
  ///
  /// In el, this message translates to:
  /// **'Μη έγκυρο αρχείο'**
  String get invalidFile;

  /// No description provided for @resetMsg.
  ///
  /// In el, this message translates to:
  /// **'Θα διαγραφούν όλα τα projects της λίστας, οι ρυθμίσεις τους και το ιστορικό. Τα ίδια τα projects στον δίσκο δεν αγγίζονται.'**
  String get resetMsg;

  /// No description provided for @reset.
  ///
  /// In el, this message translates to:
  /// **'Επαναφορά'**
  String get reset;

  /// No description provided for @theme.
  ///
  /// In el, this message translates to:
  /// **'Θέμα'**
  String get theme;

  /// No description provided for @logSettingsDamaged.
  ///
  /// In el, this message translates to:
  /// **'Το αρχείο ρυθμίσεων ήταν κατεστραμμένο. Κρατήθηκε αντίγραφο: {path}'**
  String logSettingsDamaged(String path);

  /// No description provided for @logSettingsFromBackup.
  ///
  /// In el, this message translates to:
  /// **'Φορτώθηκαν οι ρυθμίσεις από το τελευταίο καλό αντίγραφο.'**
  String get logSettingsFromBackup;

  /// No description provided for @logUnexpected.
  ///
  /// In el, this message translates to:
  /// **'Απρόσμενο σφάλμα: {error}'**
  String logUnexpected(String error);

  /// No description provided for @exitTitle.
  ///
  /// In el, this message translates to:
  /// **'Κλείσιμο ενώ τρέχει εργασία;'**
  String get exitTitle;

  /// No description provided for @exitMessage.
  ///
  /// In el, this message translates to:
  /// **'Η εργασία θα διακοπεί, μαζί με όλες τις διεργασίες της.'**
  String get exitMessage;

  /// No description provided for @exitOk.
  ///
  /// In el, this message translates to:
  /// **'Διακοπή και κλείσιμο'**
  String get exitOk;

  /// No description provided for @presets.
  ///
  /// In el, this message translates to:
  /// **'Τι θέλεις να φτιάξεις;'**
  String get presets;

  /// No description provided for @presetsSub.
  ///
  /// In el, this message translates to:
  /// **'Διάλεξε ένα έτοιμο προφίλ και πάτα Build.'**
  String get presetsSub;

  /// No description provided for @presetQuickApk.
  ///
  /// In el, this message translates to:
  /// **'Γρήγορο APK'**
  String get presetQuickApk;

  /// No description provided for @presetQuickApkSub.
  ///
  /// In el, this message translates to:
  /// **'Για εγκατάσταση σε κινητό'**
  String get presetQuickApkSub;

  /// No description provided for @presetPlayStore.
  ///
  /// In el, this message translates to:
  /// **'Play Store'**
  String get presetPlayStore;

  /// No description provided for @presetPlayStoreSub.
  ///
  /// In el, this message translates to:
  /// **'AAB για ανέβασμα'**
  String get presetPlayStoreSub;

  /// No description provided for @presetWindowsZip.
  ///
  /// In el, this message translates to:
  /// **'Windows zip'**
  String get presetWindowsZip;

  /// No description provided for @presetWindowsZipSub.
  ///
  /// In el, this message translates to:
  /// **'Έτοιμο για διανομή'**
  String get presetWindowsZipSub;

  /// No description provided for @presetWeb.
  ///
  /// In el, this message translates to:
  /// **'Web'**
  String get presetWeb;

  /// No description provided for @presetWebSub.
  ///
  /// In el, this message translates to:
  /// **'Στατικός ιστότοπος'**
  String get presetWebSub;

  /// No description provided for @presetAll.
  ///
  /// In el, this message translates to:
  /// **'Όλα'**
  String get presetAll;

  /// No description provided for @presetAllSub.
  ///
  /// In el, this message translates to:
  /// **'Ό,τι χτίζεται εδώ'**
  String get presetAllSub;

  /// No description provided for @presetUnavailable.
  ///
  /// In el, this message translates to:
  /// **'Δεν γίνεται για αυτό το project σε αυτόν τον υπολογιστή.'**
  String get presetUnavailable;

  /// No description provided for @moreOptions.
  ///
  /// In el, this message translates to:
  /// **'Περισσότερες επιλογές'**
  String get moreOptions;

  /// No description provided for @fewerOptions.
  ///
  /// In el, this message translates to:
  /// **'Λιγότερες επιλογές'**
  String get fewerOptions;

  /// No description provided for @versionTitle.
  ///
  /// In el, this message translates to:
  /// **'Έκδοση'**
  String get versionTitle;

  /// No description provided for @versionSub.
  ///
  /// In el, this message translates to:
  /// **'Ένα κλικ γράφει τη νέα έκδοση στο pubspec.yaml.'**
  String get versionSub;

  /// No description provided for @versionNone.
  ///
  /// In el, this message translates to:
  /// **'Το pubspec.yaml δεν έχει έκδοση της μορφής 1.2.3+4.'**
  String get versionNone;

  /// No description provided for @versionSet.
  ///
  /// In el, this message translates to:
  /// **'Νέα έκδοση: {version}'**
  String versionSet(String version);

  /// No description provided for @versionFailed.
  ///
  /// In el, this message translates to:
  /// **'Δεν άλλαξε η έκδοση: {error}'**
  String versionFailed(String error);

  /// No description provided for @versionOverride.
  ///
  /// In el, this message translates to:
  /// **'Τα builds παίρνουν σταθερά {version} αντί για την έκδοση του pubspec.yaml.'**
  String versionOverride(String version);

  /// No description provided for @useProjectVersion.
  ///
  /// In el, this message translates to:
  /// **'Χρήση του pubspec.yaml'**
  String get useProjectVersion;

  /// No description provided for @modeAndOverride.
  ///
  /// In el, this message translates to:
  /// **'Λειτουργία & προσωρινή έκδοση'**
  String get modeAndOverride;

  /// No description provided for @willBuild.
  ///
  /// In el, this message translates to:
  /// **'{what} · {mode}'**
  String willBuild(String what, String mode);

  /// No description provided for @dropHere.
  ///
  /// In el, this message translates to:
  /// **'Άφησε εδώ τον φάκελο του project'**
  String get dropHere;

  /// No description provided for @cpuUse.
  ///
  /// In el, this message translates to:
  /// **'CPU {n}%'**
  String cpuUse(int n);

  /// No description provided for @cpuTip.
  ///
  /// In el, this message translates to:
  /// **'Χρήση CPU σε όλο τον υπολογιστή\nΕφαρμογή: {app}%\nΔιεργασίες build: {builds}%'**
  String cpuTip(int app, int builds);

  /// No description provided for @cpuLimit.
  ///
  /// In el, this message translates to:
  /// **'Όριο {n}%'**
  String cpuLimit(int n);

  /// No description provided for @cpuNoLimit.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς όριο'**
  String get cpuNoLimit;

  /// No description provided for @cpuLimitTip.
  ///
  /// In el, this message translates to:
  /// **'Μέγιστη CPU για τις διεργασίες build. Αλλάζει αμέσως, και ενώ τρέχουν. Χαμηλό όριο = πιο αργό build.'**
  String get cpuLimitTip;

  /// No description provided for @flutterUpdate.
  ///
  /// In el, this message translates to:
  /// **'Νέο Flutter {version}'**
  String flutterUpdate(String version);

  /// No description provided for @flutterUpdateSub.
  ///
  /// In el, this message translates to:
  /// **'Έχεις {current}. Διαθέσιμη έκδοση: {version}.'**
  String flutterUpdateSub(String current, String version);

  /// No description provided for @flutterUpToDate.
  ///
  /// In el, this message translates to:
  /// **'Έχεις την τελευταία έκδοση του καναλιού {channel}.'**
  String flutterUpToDate(String channel);

  /// No description provided for @flutterCheckFailed.
  ///
  /// In el, this message translates to:
  /// **'Δεν έγινε έλεγχος για νέα έκδοση: {error}'**
  String flutterCheckFailed(String error);

  /// No description provided for @flutterCheckChannel.
  ///
  /// In el, this message translates to:
  /// **'Το κανάλι {channel} δεν έχει λίστα εκδόσεων. Χρησιμοποίησε το flutter upgrade.'**
  String flutterCheckChannel(String channel);

  /// No description provided for @checkUpdate.
  ///
  /// In el, this message translates to:
  /// **'Έλεγχος για ενημέρωση'**
  String get checkUpdate;

  /// No description provided for @updateNow.
  ///
  /// In el, this message translates to:
  /// **'Ενημέρωση τώρα'**
  String get updateNow;

  /// No description provided for @checkUpdatesSetting.
  ///
  /// In el, this message translates to:
  /// **'Έλεγχος για νέο Flutter στην εκκίνηση'**
  String get checkUpdatesSetting;

  /// No description provided for @checkUpdatesSettingSub.
  ///
  /// In el, this message translates to:
  /// **'Κατεβάζει τη δημόσια λίστα εκδόσεων του Flutter.'**
  String get checkUpdatesSettingSub;

  /// No description provided for @notifySetting.
  ///
  /// In el, this message translates to:
  /// **'Ειδοποίηση στο τέλος'**
  String get notifySetting;

  /// No description provided for @notifySettingSub.
  ///
  /// In el, this message translates to:
  /// **'Εμφανίζει ειδοποίηση του συστήματος όταν τελειώνει ένα build.'**
  String get notifySettingSub;

  /// No description provided for @toolsTitle.
  ///
  /// In el, this message translates to:
  /// **'Εργαλεία και βιβλιοθήκες'**
  String get toolsTitle;

  /// No description provided for @toolsSub.
  ///
  /// In el, this message translates to:
  /// **'Τι είναι εγκατεστημένο και τι χρησιμοποιεί το project.'**
  String get toolsSub;

  /// No description provided for @toolsComputer.
  ///
  /// In el, this message translates to:
  /// **'Στον υπολογιστή'**
  String get toolsComputer;

  /// No description provided for @toolsProject.
  ///
  /// In el, this message translates to:
  /// **'Στο project'**
  String get toolsProject;

  /// No description provided for @toolsPackages.
  ///
  /// In el, this message translates to:
  /// **'Πακέτα ({n})'**
  String toolsPackages(int n);

  /// No description provided for @toolMissing.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε'**
  String get toolMissing;

  /// No description provided for @toolNeeded.
  ///
  /// In el, this message translates to:
  /// **'Λείπει και χρειάζεται για αυτό το project'**
  String get toolNeeded;

  /// No description provided for @installOnPhone.
  ///
  /// In el, this message translates to:
  /// **'Εγκατάσταση σε κινητό'**
  String get installOnPhone;

  /// No description provided for @runApp.
  ///
  /// In el, this message translates to:
  /// **'Εκτέλεση'**
  String get runApp;

  /// No description provided for @noExe.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το .exe του build.'**
  String get noExe;

  /// No description provided for @apkGone.
  ///
  /// In el, this message translates to:
  /// **'Το APK δεν υπάρχει πια. Κάνε ξανά build.'**
  String get apkGone;

  /// No description provided for @noAndroidSdkTitle.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το Android SDK'**
  String get noAndroidSdkTitle;

  /// No description provided for @noAndroidSdkMsg.
  ///
  /// In el, this message translates to:
  /// **'Χρειάζεται για την επικοινωνία με το κινητό. Εγκατάστησέ το από το Android Studio.'**
  String get noAndroidSdkMsg;

  /// No description provided for @noDeviceTitle.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε κινητό'**
  String get noDeviceTitle;

  /// No description provided for @noDeviceMsg.
  ///
  /// In el, this message translates to:
  /// **'Σύνδεσε το κινητό με USB, άνοιξε τον «Εντοπισμό σφαλμάτων USB» στις επιλογές προγραμματιστή και δοκίμασε ξανά.'**
  String get noDeviceMsg;

  /// No description provided for @deviceUnauthorized.
  ///
  /// In el, this message translates to:
  /// **'Το κινητό {model} περιμένει έγκριση. Ξεκλείδωσέ το και αποδέξου το μήνυμα για τον εντοπισμό σφαλμάτων USB.'**
  String deviceUnauthorized(String model);

  /// No description provided for @retry.
  ///
  /// In el, this message translates to:
  /// **'Ξανά'**
  String get retry;

  /// No description provided for @chooseDevice.
  ///
  /// In el, this message translates to:
  /// **'Σε ποια συσκευή;'**
  String get chooseDevice;

  /// No description provided for @noApkForDevice.
  ///
  /// In el, this message translates to:
  /// **'Κανένα από τα APK δεν ταιριάζει στην αρχιτεκτονική της συσκευής ({abi}).'**
  String noApkForDevice(String abi);

  /// No description provided for @debugKeyTitle.
  ///
  /// In el, this message translates to:
  /// **'Προσοχή: debug κλειδί'**
  String get debugKeyTitle;

  /// No description provided for @debugKeyMsg.
  ///
  /// In el, this message translates to:
  /// **'Το APK είναι υπογεγραμμένο με debug κλειδί και η εφαρμογή υπάρχει ήδη στη συσκευή {device}.\n\nΑν η εγκατεστημένη έχει άλλο κλειδί, πρέπει πρώτα να διαγραφεί. Η διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.'**
  String debugKeyMsg(String device);

  /// No description provided for @deleteAndInstall.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή & εγκατάσταση'**
  String get deleteAndInstall;

  /// No description provided for @tryKeepData.
  ///
  /// In el, this message translates to:
  /// **'Δοκιμή χωρίς διαγραφή'**
  String get tryKeepData;

  /// No description provided for @mustUninstallTitle.
  ///
  /// In el, this message translates to:
  /// **'Πρέπει να διαγραφεί η παλιά εφαρμογή'**
  String get mustUninstallTitle;

  /// No description provided for @mustUninstallKey.
  ///
  /// In el, this message translates to:
  /// **'Η εφαρμογή στη συσκευή {device} έχει υπογραφεί με άλλο κλειδί, οπότε δεν γίνεται ενημέρωση.\n\nΗ διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.'**
  String mustUninstallKey(String device);

  /// No description provided for @mustUninstallDowngrade.
  ///
  /// In el, this message translates to:
  /// **'Η εφαρμογή στη συσκευή {device} είναι νεότερης έκδοσης.\n\nΗ διαγραφή σβήνει και όλα τα δεδομένα της στη συσκευή.'**
  String mustUninstallDowngrade(String device);

  /// No description provided for @installing.
  ///
  /// In el, this message translates to:
  /// **'Εγκατάσταση στη συσκευή {device}…'**
  String installing(String device);

  /// No description provided for @installedAndRunning.
  ///
  /// In el, this message translates to:
  /// **'Η εφαρμογή εγκαταστάθηκε και άνοιξε στη συσκευή {device}.'**
  String installedAndRunning(String device);

  /// No description provided for @installedNotRunning.
  ///
  /// In el, this message translates to:
  /// **'Η εφαρμογή εγκαταστάθηκε στη συσκευή {device}. Άνοιξέ την από εκεί.'**
  String installedNotRunning(String device);

  /// No description provided for @installFailed.
  ///
  /// In el, this message translates to:
  /// **'Η εγκατάσταση απέτυχε'**
  String get installFailed;

  /// No description provided for @uninstallFailed.
  ///
  /// In el, this message translates to:
  /// **'Η παλιά εφαρμογή δεν διαγράφηκε. Διάγραψέ την από το κινητό και δοκίμασε ξανά.'**
  String get uninstallFailed;

  /// No description provided for @instWrongAbi.
  ///
  /// In el, this message translates to:
  /// **'Το APK δεν είναι για την αρχιτεκτονική αυτής της συσκευής.'**
  String get instWrongAbi;

  /// No description provided for @instStorage.
  ///
  /// In el, this message translates to:
  /// **'Η συσκευή δεν έχει αρκετό ελεύθερο χώρο.'**
  String get instStorage;

  /// No description provided for @instRefused.
  ///
  /// In el, this message translates to:
  /// **'Η συσκευή αρνήθηκε την εγκατάσταση. Σε κάποια κινητά (π.χ. Xiaomi) χρειάζεται και η επιλογή «Εγκατάσταση μέσω USB».'**
  String get instRefused;

  /// No description provided for @instUnsigned.
  ///
  /// In el, this message translates to:
  /// **'Το APK δεν είναι υπογεγραμμένο.'**
  String get instUnsigned;

  /// No description provided for @debugKeyPill.
  ///
  /// In el, this message translates to:
  /// **'debug κλειδί'**
  String get debugKeyPill;

  /// No description provided for @debugKeyPillTip.
  ///
  /// In el, this message translates to:
  /// **'Υπογεγραμμένο με debug κλειδί: δεν γίνεται δεκτό στο Play Store και δεν ενημερώνει εφαρμογή με άλλο κλειδί.'**
  String get debugKeyPillTip;

  /// No description provided for @warnDebugKeyAab.
  ///
  /// In el, this message translates to:
  /// **'Το AAB φαίνεται ότι θα υπογραφεί με debug κλειδί (android/app/build.gradle). Το Play Store θα το απορρίψει.'**
  String get warnDebugKeyAab;

  /// No description provided for @warnDebugKeyApk.
  ///
  /// In el, this message translates to:
  /// **'Το APK φαίνεται ότι θα υπογραφεί με debug κλειδί. Για να μπει πάνω από εφαρμογή με άλλο κλειδί, η παλιά πρέπει πρώτα να διαγραφεί.'**
  String get warnDebugKeyApk;

  /// No description provided for @errorTitle.
  ///
  /// In el, this message translates to:
  /// **'Τι πήγε στραβά: {step}'**
  String errorTitle(String step);

  /// No description provided for @showLog.
  ///
  /// In el, this message translates to:
  /// **'Δες το βήμα'**
  String get showLog;

  /// No description provided for @cleanRetry.
  ///
  /// In el, this message translates to:
  /// **'Καθαρισμός & ξανά'**
  String get cleanRetry;

  /// No description provided for @openDevSettings.
  ///
  /// In el, this message translates to:
  /// **'Άνοιγμα ρυθμίσεων'**
  String get openDevSettings;

  /// No description provided for @acceptLicenses.
  ///
  /// In el, this message translates to:
  /// **'Αποδοχή αδειών'**
  String get acceptLicenses;

  /// No description provided for @openDiagnostics.
  ///
  /// In el, this message translates to:
  /// **'Διαγνωστικό'**
  String get openDiagnostics;

  /// No description provided for @ekFileLocked.
  ///
  /// In el, this message translates to:
  /// **'Ένα αρχείο χρησιμοποιείται από άλλο πρόγραμμα. Κλείσε την εφαρμογή σου αν τρέχει και δοκίμασε ξανά.'**
  String get ekFileLocked;

  /// No description provided for @ekDeveloperMode.
  ///
  /// In el, this message translates to:
  /// **'Τα Windows χρειάζονται τη «Λειτουργία προγραμματιστή» για αυτό το build.'**
  String get ekDeveloperMode;

  /// No description provided for @ekAndroidLicenses.
  ///
  /// In el, this message translates to:
  /// **'Δεν έχεις αποδεχτεί τις άδειες του Android SDK.'**
  String get ekAndroidLicenses;

  /// No description provided for @ekNoAndroidSdk.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το Android SDK. Εγκατάστησέ το από το Android Studio.'**
  String get ekNoAndroidSdk;

  /// No description provided for @ekNoVisualStudio.
  ///
  /// In el, this message translates to:
  /// **'Λείπει το Visual Studio με το «Desktop development with C++».'**
  String get ekNoVisualStudio;

  /// No description provided for @ekJavaVersion.
  ///
  /// In el, this message translates to:
  /// **'Η έκδοση της Java δεν ταιριάζει με το Gradle του project.'**
  String get ekJavaVersion;

  /// No description provided for @ekKeystore.
  ///
  /// In el, this message translates to:
  /// **'Πρόβλημα με το κλειδί υπογραφής. Έλεγξε το android/key.properties και τους κωδικούς.'**
  String get ekKeystore;

  /// No description provided for @ekMinSdk.
  ///
  /// In el, this message translates to:
  /// **'Ένα πακέτο χρειάζεται μεγαλύτερο minSdk στο android/app/build.gradle.'**
  String get ekMinSdk;

  /// No description provided for @ekCompileSdk.
  ///
  /// In el, this message translates to:
  /// **'Ένα πακέτο χρειάζεται νεότερο compileSdk στο android/app/build.gradle.'**
  String get ekCompileSdk;

  /// No description provided for @ekOutOfMemory.
  ///
  /// In el, this message translates to:
  /// **'Δεν έφτασε η μνήμη. Κλείσε άλλα προγράμματα και δοκίμασε ξανά.'**
  String get ekOutOfMemory;

  /// No description provided for @ekDiskFull.
  ///
  /// In el, this message translates to:
  /// **'Γέμισε ο δίσκος. Ελευθέρωσε χώρο και δοκίμασε ξανά.'**
  String get ekDiskFull;

  /// No description provided for @ekMovedProject.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος του project μετακινήθηκε και το παλιό build δεν ταιριάζει. Χρειάζεται καθαρισμός.'**
  String get ekMovedProject;

  /// No description provided for @ekLocalChanges.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter SDK έχει δικές σου αλλαγές, οπότε δεν ενημερώνεται αυτόματα.'**
  String get ekLocalChanges;

  /// No description provided for @ekDartCode.
  ///
  /// In el, this message translates to:
  /// **'Υπάρχει λάθος στον κώδικα Dart.'**
  String get ekDartCode;

  /// No description provided for @ekPackages.
  ///
  /// In el, this message translates to:
  /// **'Κάποια πακέτα στο pubspec.yaml δεν ταιριάζουν μεταξύ τους ή δεν υπάρχουν.'**
  String get ekPackages;

  /// No description provided for @ekNetwork.
  ///
  /// In el, this message translates to:
  /// **'Πρόβλημα σύνδεσης στο διαδίκτυο.'**
  String get ekNetwork;

  /// No description provided for @ekTests.
  ///
  /// In el, this message translates to:
  /// **'Κάποια tests απέτυχαν.'**
  String get ekTests;

  /// No description provided for @ekAnalyzer.
  ///
  /// In el, this message translates to:
  /// **'Το analyze βρήκε προβλήματα στον κώδικα.'**
  String get ekAnalyzer;

  /// No description provided for @ekUnknown.
  ///
  /// In el, this message translates to:
  /// **'Το βήμα απέτυχε. Αυτά λέει η έξοδος:'**
  String get ekUnknown;

  /// No description provided for @notifyOk.
  ///
  /// In el, this message translates to:
  /// **'Το build ολοκληρώθηκε'**
  String get notifyOk;

  /// No description provided for @notifyFailed.
  ///
  /// In el, this message translates to:
  /// **'Το build απέτυχε'**
  String get notifyFailed;

  /// No description provided for @notifyCancelled.
  ///
  /// In el, this message translates to:
  /// **'Το build διακόπηκε'**
  String get notifyCancelled;

  /// No description provided for @notifyBlocked.
  ///
  /// In el, this message translates to:
  /// **'Οι ειδοποιήσεις είναι κλειστές στα Windows. Άνοιξέ τες από Ρυθμίσεις > Σύστημα > Ειδοποιήσεις και ενέργειες.'**
  String get notifyBlocked;

  /// No description provided for @presetNoAab.
  ///
  /// In el, this message translates to:
  /// **'Όλα -AAB'**
  String get presetNoAab;

  /// No description provided for @presetNoAabSub.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς Play Store'**
  String get presetNoAabSub;

  /// No description provided for @upTitle.
  ///
  /// In el, this message translates to:
  /// **'Ενημέρωση του Flutter'**
  String get upTitle;

  /// No description provided for @upIntro.
  ///
  /// In el, this message translates to:
  /// **'Έχεις την έκδοση {from}. Θα τρέξει «flutter upgrade»: κατεβάζει τη νέα έκδοση και τα εργαλεία της.\n\nΧρειάζεται internet και μερικά λεπτά. Τα project σου δεν αλλάζουν.'**
  String upIntro(String from);

  /// No description provided for @upStart.
  ///
  /// In el, this message translates to:
  /// **'Ξεκίνα'**
  String get upStart;

  /// No description provided for @upRunning.
  ///
  /// In el, this message translates to:
  /// **'Τρέχει: {command}'**
  String upRunning(String command);

  /// No description provided for @upRunningSub.
  ///
  /// In el, this message translates to:
  /// **'Μη κλείσεις τον υπολογιστή. Μπορεί να φαίνεται σταματημένο όσο κατεβάζει.'**
  String get upRunningSub;

  /// No description provided for @upDone.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter ενημερώθηκε'**
  String get upDone;

  /// No description provided for @upDoneSub.
  ///
  /// In el, this message translates to:
  /// **'Από {from} σε {to}.'**
  String upDoneSub(String from, String to);

  /// No description provided for @upSame.
  ///
  /// In el, this message translates to:
  /// **'Έχεις ήδη τη νεότερη έκδοση, {version}.'**
  String upSame(String version);

  /// No description provided for @upFailed.
  ///
  /// In el, this message translates to:
  /// **'Η ενημέρωση δεν έγινε'**
  String get upFailed;

  /// No description provided for @upStill.
  ///
  /// In el, this message translates to:
  /// **'Έχεις ακόμα την έκδοση {version} και συνεχίζει να δουλεύει.'**
  String upStill(String version);

  /// No description provided for @upOutput.
  ///
  /// In el, this message translates to:
  /// **'Τι έγραψε το flutter'**
  String get upOutput;

  /// No description provided for @upSeeChanges.
  ///
  /// In el, this message translates to:
  /// **'Δες τι έχει αλλάξει'**
  String get upSeeChanges;

  /// No description provided for @upRepair.
  ///
  /// In el, this message translates to:
  /// **'Διόρθωσέ το και ξαναδοκίμασε'**
  String get upRepair;

  /// No description provided for @upRetry.
  ///
  /// In el, this message translates to:
  /// **'Δοκίμασε ξανά'**
  String get upRetry;

  /// No description provided for @upRepairFailed.
  ///
  /// In el, this message translates to:
  /// **'Η διόρθωση δεν έγινε: {error}'**
  String upRepairFailed(String error);

  /// No description provided for @upGitRunning.
  ///
  /// In el, this message translates to:
  /// **'Ένα πρόγραμμα git τρέχει αυτή τη στιγμή. Περίμενε να τελειώσει ή κλείσε το.'**
  String get upGitRunning;

  /// No description provided for @upLocalChanges.
  ///
  /// In el, this message translates to:
  /// **'Κάποια αρχεία του Flutter έχουν αλλάξει'**
  String get upLocalChanges;

  /// No description provided for @upLocalChangesMsg.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter σταμάτησε για να μη χαθούν αυτές οι αλλαγές. Αφορά τον φάκελο του Flutter, όχι τα project σου.\n\nΔες πρώτα τι έχει αλλάξει, και μετά αποφασίζεις αν θα συνεχίσεις.'**
  String get upLocalChangesMsg;

  /// No description provided for @upUnknownVersion.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter δεν αναγνωρίζει την έκδοσή του'**
  String get upUnknownVersion;

  /// No description provided for @upUnknownVersionMsg.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος του Flutter δεν είναι σε κάποια επίσημη έκδοση, γι\' αυτό σταμάτησε. Δες πρώτα αν υπάρχουν αλλαγές που θέλεις να κρατήσεις.'**
  String get upUnknownVersionMsg;

  /// No description provided for @upStatusFailed.
  ///
  /// In el, this message translates to:
  /// **'Δεν μπόρεσε να ελέγξει τα αρχεία του Flutter'**
  String get upStatusFailed;

  /// No description provided for @upStatusFailedMsg.
  ///
  /// In el, this message translates to:
  /// **'Το git δεν απάντησε σωστά. Δες τι λέει ο έλεγχος αρχείων.'**
  String get upStatusFailedMsg;

  /// No description provided for @upLocked.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος του Flutter είναι κλειδωμένος'**
  String get upLocked;

  /// No description provided for @upLockedMsg.
  ///
  /// In el, this message translates to:
  /// **'Έμεινε ένα κλείδωμα του git, συνήθως από ενημέρωση που διακόπηκε. Αν δεν τρέχει άλλο git, μπορώ να το αφαιρέσω.'**
  String get upLockedMsg;

  /// No description provided for @upLongPaths.
  ///
  /// In el, this message translates to:
  /// **'Κάποια ονόματα αρχείων είναι πολύ μεγάλα'**
  String get upLongPaths;

  /// No description provided for @upLongPathsMsg.
  ///
  /// In el, this message translates to:
  /// **'Τα Windows περιορίζουν το μήκος της διαδρομής. Μπορώ να το επιτρέψω στο git, μόνο για τον φάκελο του Flutter.'**
  String get upLongPathsMsg;

  /// No description provided for @upNotTrusted.
  ///
  /// In el, this message translates to:
  /// **'Το git δεν εμπιστεύεται τον φάκελο του Flutter'**
  String get upNotTrusted;

  /// No description provided for @upNotTrustedMsg.
  ///
  /// In el, this message translates to:
  /// **'Ο φάκελος ανήκει σε άλλον χρήστη των Windows. Αν τον εγκατέστησες εσύ, μπορώ να τον προσθέσω στους έμπιστους φακέλους του git.'**
  String get upNotTrustedMsg;

  /// No description provided for @upNoChannel.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter δεν είναι σε κανάλι ενημερώσεων'**
  String get upNoChannel;

  /// No description provided for @upNoChannelMsg.
  ///
  /// In el, this message translates to:
  /// **'Χωρίς κανάλι δεν ξέρει ποια έκδοση να πάρει. Μπορώ να το γυρίσω στο stable, το κανονικό κανάλι.'**
  String get upNoChannelMsg;

  /// No description provided for @upNoGit.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκε το git'**
  String get upNoGit;

  /// No description provided for @upNoGitMsg.
  ///
  /// In el, this message translates to:
  /// **'Το Flutter ενημερώνεται μέσω git. Εγκατάστησέ το από το git-scm.com, κλείσε και άνοιξε ξανά το Build Studio.'**
  String get upNoGitMsg;

  /// No description provided for @upNotOfficial.
  ///
  /// In el, this message translates to:
  /// **'Αυτό το Flutter δεν ήρθε από την επίσημη πηγή'**
  String get upNotOfficial;

  /// No description provided for @upNotOfficialMsg.
  ///
  /// In el, this message translates to:
  /// **'Δεν μπορεί να ενημερωθεί από εδώ, ούτε με force. Χρειάζεται νέα εγκατάσταση από το flutter.dev.'**
  String get upNotOfficialMsg;

  /// No description provided for @upNetwork.
  ///
  /// In el, this message translates to:
  /// **'Δεν υπάρχει σύνδεση με τον διακομιστή'**
  String get upNetwork;

  /// No description provided for @upNetworkMsg.
  ///
  /// In el, this message translates to:
  /// **'Έλεγξε το internet, το VPN ή το antivirus και δοκίμασε ξανά.'**
  String get upNetworkMsg;

  /// No description provided for @upInUse.
  ///
  /// In el, this message translates to:
  /// **'Ένα αρχείο του Flutter χρησιμοποιείται'**
  String get upInUse;

  /// No description provided for @upInUseMsg.
  ///
  /// In el, this message translates to:
  /// **'Κλείσε το Android Studio, το VS Code και όποια εφαρμογή Flutter τρέχει, και δοκίμασε ξανά.'**
  String get upInUseMsg;

  /// No description provided for @upDiskFull.
  ///
  /// In el, this message translates to:
  /// **'Γέμισε ο δίσκος'**
  String get upDiskFull;

  /// No description provided for @upDiskFullMsg.
  ///
  /// In el, this message translates to:
  /// **'Ελευθέρωσε μερικά GB και δοκίμασε ξανά.'**
  String get upDiskFullMsg;

  /// No description provided for @upStopped.
  ///
  /// In el, this message translates to:
  /// **'Τη σταμάτησες εσύ'**
  String get upStopped;

  /// No description provided for @upStoppedMsg.
  ///
  /// In el, this message translates to:
  /// **'Αν είχε αρχίσει να κατεβάζει, τρέξε την ξανά για να ολοκληρωθεί.'**
  String get upStoppedMsg;

  /// No description provided for @upUnknown.
  ///
  /// In el, this message translates to:
  /// **'Άγνωστο σφάλμα'**
  String get upUnknown;

  /// No description provided for @upUnknownMsg.
  ///
  /// In el, this message translates to:
  /// **'Διάβασε παρακάτω τι έγραψε το flutter. Μπορείς επίσης να ελέγξεις αν έχουν αλλάξει αρχεία του.'**
  String get upUnknownMsg;

  /// No description provided for @upReview.
  ///
  /// In el, this message translates to:
  /// **'Τι έχει αλλάξει στο Flutter'**
  String get upReview;

  /// No description provided for @upReviewCmd.
  ///
  /// In el, this message translates to:
  /// **'Αποτέλεσμα του «git status» στον φάκελο {path}'**
  String upReviewCmd(String path);

  /// No description provided for @upReviewFailed.
  ///
  /// In el, this message translates to:
  /// **'Το git status δεν έτρεξε: {error}'**
  String upReviewFailed(String error);

  /// No description provided for @upNothing.
  ///
  /// In el, this message translates to:
  /// **'Κανένα αρχείο δεν έχει αλλάξει.'**
  String get upNothing;

  /// No description provided for @upModified.
  ///
  /// In el, this message translates to:
  /// **'Αλλαγμένο'**
  String get upModified;

  /// No description provided for @upAdded.
  ///
  /// In el, this message translates to:
  /// **'Προστέθηκε'**
  String get upAdded;

  /// No description provided for @upDeleted.
  ///
  /// In el, this message translates to:
  /// **'Διαγράφηκε'**
  String get upDeleted;

  /// No description provided for @upRenamed.
  ///
  /// In el, this message translates to:
  /// **'Μετονομάστηκε'**
  String get upRenamed;

  /// No description provided for @upConflict.
  ///
  /// In el, this message translates to:
  /// **'Σύγκρουση'**
  String get upConflict;

  /// No description provided for @upUntracked.
  ///
  /// In el, this message translates to:
  /// **'Δικό σου αρχείο, μένει'**
  String get upUntracked;

  /// No description provided for @upGenerated.
  ///
  /// In el, this message translates to:
  /// **'Το αλλάζει μόνο του το Flutter'**
  String get upGenerated;

  /// No description provided for @upCommits.
  ///
  /// In el, this message translates to:
  /// **'Commits που υπάρχουν μόνο εδώ: {count}'**
  String upCommits(int count);

  /// No description provided for @upMore.
  ///
  /// In el, this message translates to:
  /// **'…και άλλα {count}'**
  String upMore(int count);

  /// No description provided for @upForceTitle.
  ///
  /// In el, this message translates to:
  /// **'Αν συνεχίσεις με force'**
  String get upForceTitle;

  /// No description provided for @upForceLoses.
  ///
  /// In el, this message translates to:
  /// **'Χάνονται οι αλλαγές σε {count} αρχεία του Flutter.'**
  String upForceLoses(int count);

  /// No description provided for @upForceLosesCommits.
  ///
  /// In el, this message translates to:
  /// **'Φεύγουν και τα commits που υπάρχουν μόνο εδώ.'**
  String get upForceLosesCommits;

  /// No description provided for @upForceKeeps.
  ///
  /// In el, this message translates to:
  /// **'Τα project σου και τα δικά σου νέα αρχεία δεν πειράζονται.'**
  String get upForceKeeps;

  /// No description provided for @upForceSafe.
  ///
  /// In el, this message translates to:
  /// **'Είναι ασφαλές: το μόνο που άλλαξε το γράφει το ίδιο το Flutter.'**
  String get upForceSafe;

  /// No description provided for @upForceNothing.
  ///
  /// In el, this message translates to:
  /// **'Δεν χάνεται τίποτα.'**
  String get upForceNothing;

  /// No description provided for @upKeepBackup.
  ///
  /// In el, this message translates to:
  /// **'Κράτα πρώτα αντίγραφο των αλλαγών'**
  String get upKeepBackup;

  /// No description provided for @upForce.
  ///
  /// In el, this message translates to:
  /// **'Ενημέρωση με force'**
  String get upForce;

  /// No description provided for @upForceUseless.
  ///
  /// In el, this message translates to:
  /// **'Το force δεν λύνει αυτό το πρόβλημα, γι\' αυτό δεν προσφέρεται.'**
  String get upForceUseless;

  /// No description provided for @upBackupFailed.
  ///
  /// In el, this message translates to:
  /// **'Δεν κρατήθηκε αντίγραφο, γι\' αυτό δεν άλλαξα τίποτα: {error}'**
  String upBackupFailed(String error);

  /// No description provided for @upBackupAt.
  ///
  /// In el, this message translates to:
  /// **'Αντίγραφο των αλλαγών: {path}'**
  String upBackupAt(String path);

  /// No description provided for @upBack.
  ///
  /// In el, this message translates to:
  /// **'Πίσω'**
  String get upBack;

  /// No description provided for @upClose.
  ///
  /// In el, this message translates to:
  /// **'Κλείσιμο'**
  String get upClose;

  /// No description provided for @licenses.
  ///
  /// In el, this message translates to:
  /// **'Άδειες χρήσης'**
  String get licenses;

  /// No description provided for @licensesNote.
  ///
  /// In el, this message translates to:
  /// **'Άδεια MIT © 2026 vrakts. Παρακάτω οι άδειες των βιβλιοθηκών που περιέχει.'**
  String get licensesNote;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['el', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
