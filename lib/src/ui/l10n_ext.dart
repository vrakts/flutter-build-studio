import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/project_profile.dart';
import '../services/flutter_sdk.dart';

export '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

/// Short description under a target's name.
String targetSubtitle(AppLocalizations l, String id) => switch (id) {
  'windows' => l.subWindows,
  'linux' => l.subLinux,
  'macos' => l.subMacos,
  'apk' => l.subApk,
  'appbundle' => l.subAab,
  'ios' => l.subIos,
  'ipa' => l.subIpa,
  'web' => l.subWeb,
  _ => '',
};

String prepDescription(AppLocalizations l, PrepStep s) => switch (s) {
  PrepStep.doctor => l.prepDoctor,
  PrepStep.clean => l.prepClean,
  PrepStep.pubGet => l.prepPubGet,
  PrepStep.pubUpgrade => l.prepPubUpgrade,
  PrepStep.analyze => l.prepAnalyze,
  PrepStep.test => l.prepTest,
};

String sdkErrorText(AppLocalizations l, SdkInfo sdk) => switch (sdk.error) {
  null => '',
  SdkError.notFound => l.sdkNotFound,
  SdkError.missingFile => l.sdkMissingFile(sdk.detail),
  SdkError.badResponse => l.sdkBadResponse(sdk.detail),
  SdkError.failed => l.sdkFailed(sdk.detail),
};

String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
