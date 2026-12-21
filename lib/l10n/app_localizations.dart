import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'ViTrends AI'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @heartRate.
  ///
  /// In de, this message translates to:
  /// **'Ruhepuls'**
  String get heartRate;

  /// No description provided for @activity.
  ///
  /// In de, this message translates to:
  /// **'Aktivität'**
  String get activity;

  /// No description provided for @sleep.
  ///
  /// In de, this message translates to:
  /// **'Schlaf'**
  String get sleep;

  /// No description provided for @nutrition.
  ///
  /// In de, this message translates to:
  /// **'Ernährung'**
  String get nutrition;

  /// No description provided for @water.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get water;

  /// No description provided for @body.
  ///
  /// In de, this message translates to:
  /// **'Körper'**
  String get body;

  /// No description provided for @favorites.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get favorites;

  /// No description provided for @favoritesSub.
  ///
  /// In de, this message translates to:
  /// **'Sofort hinzufügen'**
  String get favoritesSub;

  /// No description provided for @foodScanner.
  ///
  /// In de, this message translates to:
  /// **'Foodscanner'**
  String get foodScanner;

  /// No description provided for @foodScannerSub.
  ///
  /// In de, this message translates to:
  /// **'KI-Analyse'**
  String get foodScannerSub;

  /// No description provided for @sleepDetails.
  ///
  /// In de, this message translates to:
  /// **'Schlaf Details'**
  String get sleepDetails;

  /// No description provided for @favoritesTitle.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get favoritesTitle;

  /// No description provided for @activityDetails.
  ///
  /// In de, this message translates to:
  /// **'Aktivität Details'**
  String get activityDetails;

  /// No description provided for @cardioDetails.
  ///
  /// In de, this message translates to:
  /// **'Herz & Kreislauf'**
  String get cardioDetails;

  /// No description provided for @bodyDetails.
  ///
  /// In de, this message translates to:
  /// **'Gewicht'**
  String get bodyDetails;

  /// No description provided for @nutritionAndLifestyle.
  ///
  /// In de, this message translates to:
  /// **'Ernährung & Lifestyle'**
  String get nutritionAndLifestyle;

  /// No description provided for @foodScannerError.
  ///
  /// In de, this message translates to:
  /// **'Das Essen konnte leider nicht erkannt werden. Serverfehler.'**
  String get foodScannerError;

  /// No description provided for @foodScannerSaveForLaterSuccess.
  ///
  /// In de, this message translates to:
  /// **'Foto für später gespeichert.'**
  String get foodScannerSaveForLaterSuccess;

  /// No description provided for @foodScannerDiscardConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Scan verwerfen?'**
  String get foodScannerDiscardConfirmTitle;

  /// No description provided for @foodScannerDiscardConfirmContent.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du diesen Foodscan wirklich löschen?'**
  String get foodScannerDiscardConfirmContent;

  /// No description provided for @keep.
  ///
  /// In de, this message translates to:
  /// **'Behalten'**
  String get keep;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In de, this message translates to:
  /// **'Laden...'**
  String get loading;

  /// No description provided for @foodScannerSavedToHealth.
  ///
  /// In de, this message translates to:
  /// **'In Health gespeichert!'**
  String get foodScannerSavedToHealth;

  /// No description provided for @newScan.
  ///
  /// In de, this message translates to:
  /// **'Neuer Scan'**
  String get newScan;

  /// No description provided for @processPending.
  ///
  /// In de, this message translates to:
  /// **'Offene bearbeiten'**
  String get processPending;

  /// No description provided for @pendingScansTitle.
  ///
  /// In de, this message translates to:
  /// **'Offene Foodscans'**
  String get pendingScansTitle;

  /// No description provided for @pendingScansContent.
  ///
  /// In de, this message translates to:
  /// **'Du hast {count} noch nicht zugeordnete Foodscans. Möchtest du diese jetzt bearbeiten?'**
  String pendingScansContent(Object count);

  /// No description provided for @permissionRestricted.
  ///
  /// In de, this message translates to:
  /// **'Zugriff eingeschränkt'**
  String get permissionRestricted;

  /// No description provided for @permissionOtherApps.
  ///
  /// In de, this message translates to:
  /// **'Bitte erlaube in den Health Connect Einstellungen den Zugriff für \"Andere Apps\".'**
  String get permissionOtherApps;

  /// No description provided for @permissionMissingOtherApps.
  ///
  /// In de, this message translates to:
  /// **'Berechtigung fehlt (Andere Apps)'**
  String get permissionMissingOtherApps;

  /// No description provided for @sampleDataBadge.
  ///
  /// In de, this message translates to:
  /// **'Beispielwerte'**
  String get sampleDataBadge;

  /// No description provided for @sampleDataNote.
  ///
  /// In de, this message translates to:
  /// **'Beispielwerte – keine Messdaten in den letzten {days} Tagen.'**
  String sampleDataNote(Object days);

  /// No description provided for @sampleDataInsight.
  ///
  /// In de, this message translates to:
  /// **'Beispielwerte – keine echten Daten.'**
  String get sampleDataInsight;

  /// No description provided for @targetEstimated.
  ///
  /// In de, this message translates to:
  /// **'Ziel geschätzt'**
  String get targetEstimated;

  /// No description provided for @noData.
  ///
  /// In de, this message translates to:
  /// **'Keine Daten'**
  String get noData;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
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
