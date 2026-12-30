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

  /// No description provided for @analyzingData.
  ///
  /// In de, this message translates to:
  /// **'Analysiere Daten...'**
  String get analyzingData;

  /// No description provided for @analysisFailed.
  ///
  /// In de, this message translates to:
  /// **'Analyse fehlgeschlagen.'**
  String get analysisFailed;

  /// No description provided for @error.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get error;

  /// No description provided for @loadFailed.
  ///
  /// In de, this message translates to:
  /// **'Laden fehlgeschlagen'**
  String get loadFailed;

  /// No description provided for @checkPermission.
  ///
  /// In de, this message translates to:
  /// **'Bitte Berechtigung prüfen.'**
  String get checkPermission;

  /// No description provided for @dailyGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Tagesziel erreicht!'**
  String get dailyGoalReached;

  /// No description provided for @stepsLabel.
  ///
  /// In de, this message translates to:
  /// **'Schritte'**
  String get stepsLabel;

  /// No description provided for @nochSchritteBisZiel.
  ///
  /// In de, this message translates to:
  /// **'Noch {remaining} Schritte bis zum Ziel.'**
  String nochSchritteBisZiel(String remaining);

  /// No description provided for @letzteNacht.
  ///
  /// In de, this message translates to:
  /// **'Letzte Nacht: {hours}h'**
  String letzteNacht(String hours);

  /// No description provided for @sleepGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Schlafziel erreicht!'**
  String get sleepGoalReached;

  /// No description provided for @nochBisSchlafziel.
  ///
  /// In de, this message translates to:
  /// **'Noch bis zum Schlafziel: {remaining}h'**
  String nochBisSchlafziel(String remaining);

  /// No description provided for @sleepDurationLabel.
  ///
  /// In de, this message translates to:
  /// **'Schlafdauer'**
  String get sleepDurationLabel;

  /// No description provided for @avg7Days.
  ///
  /// In de, this message translates to:
  /// **'Ø Letzte 7 Tage'**
  String get avg7Days;

  /// No description provided for @noDataForAiInsight.
  ///
  /// In de, this message translates to:
  /// **'Keine Daten für KI-Analyse.'**
  String get noDataForAiInsight;

  /// No description provided for @analyzingNutrition.
  ///
  /// In de, this message translates to:
  /// **'Analysiere Ernährung...'**
  String get analyzingNutrition;

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get today;

  /// No description provided for @hydrationGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Ziel erreicht! Gut hydriert.'**
  String get hydrationGoalReached;

  /// No description provided for @drinkWater.
  ///
  /// In de, this message translates to:
  /// **'Trink noch ein Glas Wasser.'**
  String get drinkWater;

  /// No description provided for @weightStable.
  ///
  /// In de, this message translates to:
  /// **'Dein Gewicht ist stabil.'**
  String get weightStable;

  /// No description provided for @weightLabel.
  ///
  /// In de, this message translates to:
  /// **'Gewicht'**
  String get weightLabel;

  /// No description provided for @errorWithMessage.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @loadErrorWithMessage.
  ///
  /// In de, this message translates to:
  /// **'Fehler beim Laden: {message}'**
  String loadErrorWithMessage(String message);

  /// No description provided for @noDataAvailable.
  ///
  /// In de, this message translates to:
  /// **'Keine Daten verfügbar.'**
  String get noDataAvailable;

  /// No description provided for @aiAnalysis.
  ///
  /// In de, this message translates to:
  /// **'KI-Analyse'**
  String get aiAnalysis;

  /// No description provided for @showLess.
  ///
  /// In de, this message translates to:
  /// **'Weniger anzeigen'**
  String get showLess;

  /// No description provided for @showMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr anzeigen'**
  String get showMore;

  /// No description provided for @macros30Days.
  ///
  /// In de, this message translates to:
  /// **'Makros der letzten 30 Tage'**
  String get macros30Days;

  /// No description provided for @proteinIntake.
  ///
  /// In de, this message translates to:
  /// **'Proteinaufnahme'**
  String get proteinIntake;

  /// No description provided for @magnesiumIntake.
  ///
  /// In de, this message translates to:
  /// **'Magnesiumaufnahme'**
  String get magnesiumIntake;

  /// No description provided for @calciumIntake.
  ///
  /// In de, this message translates to:
  /// **'Kalziumaufnahme'**
  String get calciumIntake;

  /// No description provided for @vitaminDIntake.
  ///
  /// In de, this message translates to:
  /// **'Vitamin-D-Aufnahme'**
  String get vitaminDIntake;

  /// No description provided for @restingHr30Days.
  ///
  /// In de, this message translates to:
  /// **'Ruhepuls der letzten 30 Tage'**
  String get restingHr30Days;

  /// No description provided for @bloodPressure30Days.
  ///
  /// In de, this message translates to:
  /// **'Blutdruck der letzten 30 Tage'**
  String get bloodPressure30Days;

  /// No description provided for @weight30Days.
  ///
  /// In de, this message translates to:
  /// **'Gewicht der letzten 30 Tage'**
  String get weight30Days;

  /// No description provided for @weight12Months.
  ///
  /// In de, this message translates to:
  /// **'Gewicht der letzten 12 Monate'**
  String get weight12Months;

  /// No description provided for @hrvTitle30Days.
  ///
  /// In de, this message translates to:
  /// **'HRV (RMSSD) – 30 Tage'**
  String get hrvTitle30Days;

  /// No description provided for @hrvDescription.
  ///
  /// In de, this message translates to:
  /// **'Herzratenvariabilität während des Schlafs. Höhere Werte = bessere Erholung. Orange: eigene 30-Tage-Baseline · Grün: Alters-Referenz.'**
  String get hrvDescription;

  /// No description provided for @currently.
  ///
  /// In de, this message translates to:
  /// **'Aktuell'**
  String get currently;

  /// No description provided for @avg30Days.
  ///
  /// In de, this message translates to:
  /// **'Ø 30 Tage'**
  String get avg30Days;

  /// No description provided for @maximum.
  ///
  /// In de, this message translates to:
  /// **'Maximum'**
  String get maximum;

  /// No description provided for @noHrvData.
  ///
  /// In de, this message translates to:
  /// **'Keine HRV-Daten vorhanden.\nBitte Samsung Health Daten importieren.'**
  String get noHrvData;

  /// No description provided for @baselineHrvLabel.
  ///
  /// In de, this message translates to:
  /// **'Baseline Ø {value} ms'**
  String baselineHrvLabel(String value);

  /// No description provided for @ageReferenceLabel.
  ///
  /// In de, this message translates to:
  /// **'Alter ~{value} ms'**
  String ageReferenceLabel(String value);

  /// No description provided for @noFavoritesYet.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Favoriten gespeichert.'**
  String get noFavoritesYet;

  /// No description provided for @dishDeleted.
  ///
  /// In de, this message translates to:
  /// **'{name} gelöscht'**
  String dishDeleted(String name);

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @dishUsage.
  ///
  /// In de, this message translates to:
  /// **'{kcal} kcal • {count}x genutzt'**
  String dishUsage(String kcal, String count);

  /// No description provided for @edit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get edit;

  /// No description provided for @saveToHealth.
  ///
  /// In de, this message translates to:
  /// **'In Health speichern'**
  String get saveToHealth;

  /// No description provided for @editFavoriteTitle.
  ///
  /// In de, this message translates to:
  /// **'Favorit bearbeiten'**
  String get editFavoriteTitle;

  /// No description provided for @nameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @requiredField.
  ///
  /// In de, this message translates to:
  /// **'Pflichtfeld'**
  String get requiredField;

  /// No description provided for @invalidInput.
  ///
  /// In de, this message translates to:
  /// **'Ungültig'**
  String get invalidInput;

  /// No description provided for @calories.
  ///
  /// In de, this message translates to:
  /// **'Kalorien'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In de, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @fat.
  ///
  /// In de, this message translates to:
  /// **'Fett'**
  String get fat;

  /// No description provided for @carbs.
  ///
  /// In de, this message translates to:
  /// **'Kohlenhydrate'**
  String get carbs;

  /// No description provided for @micronutrients.
  ///
  /// In de, this message translates to:
  /// **'Mikronährstoffe'**
  String get micronutrients;

  /// No description provided for @micronutrientsColon.
  ///
  /// In de, this message translates to:
  /// **'Mikronährstoffe:'**
  String get micronutrientsColon;

  /// No description provided for @noWordsYet.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Wörter vorhanden.'**
  String get noWordsYet;

  /// No description provided for @refineAnalysis.
  ///
  /// In de, this message translates to:
  /// **'Analyse verfeinern'**
  String get refineAnalysis;

  /// No description provided for @refineHint.
  ///
  /// In de, this message translates to:
  /// **'Was möchtest du ergänzen?'**
  String get refineHint;

  /// No description provided for @startAnalysis.
  ///
  /// In de, this message translates to:
  /// **'Analyse starten'**
  String get startAnalysis;

  /// No description provided for @frequentAdditions.
  ///
  /// In de, this message translates to:
  /// **'Häufige Ergänzungen:'**
  String get frequentAdditions;

  /// No description provided for @aiAnalyzingPhoto.
  ///
  /// In de, this message translates to:
  /// **'KI analysiert dein Foto...'**
  String get aiAnalyzingPhoto;

  /// No description provided for @analysisCancelled.
  ///
  /// In de, this message translates to:
  /// **'Analyse abgebrochen.'**
  String get analysisCancelled;

  /// No description provided for @mainMeal.
  ///
  /// In de, this message translates to:
  /// **'Hauptmahlzeit'**
  String get mainMeal;

  /// No description provided for @snack.
  ///
  /// In de, this message translates to:
  /// **'Snack'**
  String get snack;

  /// No description provided for @adjust.
  ///
  /// In de, this message translates to:
  /// **'Anpassen'**
  String get adjust;

  /// No description provided for @caloriesWithValue.
  ///
  /// In de, this message translates to:
  /// **'Kalorien: {value} kcal'**
  String caloriesWithValue(String value);

  /// No description provided for @proteinWithValue.
  ///
  /// In de, this message translates to:
  /// **'Protein: {value} g'**
  String proteinWithValue(String value);

  /// No description provided for @totalFatWithValue.
  ///
  /// In de, this message translates to:
  /// **'Fett gesamt: {value} g'**
  String totalFatWithValue(String value);

  /// No description provided for @totalCarbsWithValue.
  ///
  /// In de, this message translates to:
  /// **'Kohlenhydrate gesamt: {value} g'**
  String totalCarbsWithValue(String value);

  /// No description provided for @ofWhichSugarWithValue.
  ///
  /// In de, this message translates to:
  /// **'  davon Zucker: {value} g'**
  String ofWhichSugarWithValue(String value);

  /// No description provided for @fiberWithValue.
  ///
  /// In de, this message translates to:
  /// **'Ballaststoffe: {value} g'**
  String fiberWithValue(String value);

  /// No description provided for @calciumWithValue.
  ///
  /// In de, this message translates to:
  /// **'Kalzium: {value} mg'**
  String calciumWithValue(String value);

  /// No description provided for @ironWithValue.
  ///
  /// In de, this message translates to:
  /// **'Eisen: {value} mg'**
  String ironWithValue(String value);

  /// No description provided for @potassiumWithValue.
  ///
  /// In de, this message translates to:
  /// **'Kalium: {value} mg'**
  String potassiumWithValue(String value);

  /// No description provided for @zincWithValue.
  ///
  /// In de, this message translates to:
  /// **'Zink: {value} mg'**
  String zincWithValue(String value);

  /// No description provided for @vitaminCWithValue.
  ///
  /// In de, this message translates to:
  /// **'Vitamin C: {value} mg'**
  String vitaminCWithValue(String value);

  /// No description provided for @vitaminDWithValue.
  ///
  /// In de, this message translates to:
  /// **'Vitamin D: {value} mg'**
  String vitaminDWithValue(String value);

  /// No description provided for @caffeineWithValue.
  ///
  /// In de, this message translates to:
  /// **'Koffein: {value} mg'**
  String caffeineWithValue(String value);

  /// No description provided for @waterWithValue.
  ///
  /// In de, this message translates to:
  /// **'Wasser: {value} ml'**
  String waterWithValue(String value);

  /// No description provided for @sourcePrefix.
  ///
  /// In de, this message translates to:
  /// **'Quelle: '**
  String get sourcePrefix;

  /// No description provided for @sourceDuration.
  ///
  /// In de, this message translates to:
  /// **' • {seconds}s'**
  String sourceDuration(String seconds);

  /// No description provided for @decideLater.
  ///
  /// In de, this message translates to:
  /// **'Später bestimmen'**
  String get decideLater;

  /// No description provided for @saveAsFavorite.
  ///
  /// In de, this message translates to:
  /// **'Als Favorit merken'**
  String get saveAsFavorite;

  /// No description provided for @newLabel.
  ///
  /// In de, this message translates to:
  /// **'Neu'**
  String get newLabel;

  /// No description provided for @analysisAndFavoriteSaved.
  ///
  /// In de, this message translates to:
  /// **'Analyse & Favorit gespeichert'**
  String get analysisAndFavoriteSaved;

  /// No description provided for @analysisSaved.
  ///
  /// In de, this message translates to:
  /// **'Analyse gespeichert'**
  String get analysisSaved;

  /// No description provided for @readyForFood.
  ///
  /// In de, this message translates to:
  /// **'Bereit für dein Essen?'**
  String get readyForFood;

  /// No description provided for @foodScannerIntro.
  ///
  /// In de, this message translates to:
  /// **'Mache ein Foto von deinem Gericht, um Kalorien und Nährwerte automatisch zu bestimmen.'**
  String get foodScannerIntro;

  /// No description provided for @openCamera.
  ///
  /// In de, this message translates to:
  /// **'Kamera öffnen'**
  String get openCamera;

  /// No description provided for @fileAccessRequired.
  ///
  /// In de, this message translates to:
  /// **'Dateizugriff erforderlich'**
  String get fileAccessRequired;

  /// No description provided for @fileAccessRequiredContent.
  ///
  /// In de, this message translates to:
  /// **'Zum Lesen des Samsung-Health-Exports braucht die App den Zugriff auf alle Dateien. Bitte aktiviere in den geöffneten Einstellungen „Zugriff auf alle Dateien“ für ViTrends und starte dann den Import erneut.'**
  String get fileAccessRequiredContent;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @importErrorSleep.
  ///
  /// In de, this message translates to:
  /// **'Schlaf: {error}'**
  String importErrorSleep(String error);

  /// No description provided for @importErrorBloodPressure.
  ///
  /// In de, this message translates to:
  /// **'Blutdruck: {error}'**
  String importErrorBloodPressure(String error);

  /// No description provided for @importErrorHrv.
  ///
  /// In de, this message translates to:
  /// **'HRV: {error}'**
  String importErrorHrv(String error);

  /// No description provided for @importDone.
  ///
  /// In de, this message translates to:
  /// **'Import fertig: {sleep} Schlaf-Sessions, {bp} Blutdruck, {hrv} HRV.'**
  String importDone(String sleep, String bp, String hrv);

  /// No description provided for @importWithErrors.
  ///
  /// In de, this message translates to:
  /// **'Import mit Fehlern: {errors}'**
  String importWithErrors(String errors);

  /// No description provided for @importError.
  ///
  /// In de, this message translates to:
  /// **'Fehler beim Import: {message}'**
  String importError(String message);

  /// No description provided for @modelsMissingCredentials.
  ///
  /// In de, this message translates to:
  /// **'Bitte Base-URL und API-Key eingeben, bevor die Modelle geladen werden.'**
  String get modelsMissingCredentials;

  /// No description provided for @connectionOk.
  ///
  /// In de, this message translates to:
  /// **'Verbindung OK! {count} Modelle gefunden.'**
  String connectionOk(String count);

  /// No description provided for @modelsLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Modelle konnten nicht geladen werden: {message}'**
  String modelsLoadFailed(String message);

  /// No description provided for @connectionTestError.
  ///
  /// In de, this message translates to:
  /// **'Verbindungstest Fehler'**
  String get connectionTestError;

  /// No description provided for @healthSyncRunning.
  ///
  /// In de, this message translates to:
  /// **'Abgleich mit Health Connect läuft...'**
  String get healthSyncRunning;

  /// No description provided for @syncSuccess.
  ///
  /// In de, this message translates to:
  /// **'Daten erfolgreich synchronisiert.'**
  String get syncSuccess;

  /// No description provided for @noRecentData.
  ///
  /// In de, this message translates to:
  /// **'Keine aktuellen Daten gefunden.'**
  String get noRecentData;

  /// No description provided for @userProfile.
  ///
  /// In de, this message translates to:
  /// **'Benutzerprofil'**
  String get userProfile;

  /// No description provided for @birthYear.
  ///
  /// In de, this message translates to:
  /// **'Geburtsjahr'**
  String get birthYear;

  /// No description provided for @heightMeters.
  ///
  /// In de, this message translates to:
  /// **'Größe (m)'**
  String get heightMeters;

  /// No description provided for @weightKg.
  ///
  /// In de, this message translates to:
  /// **'Gewicht (kg)'**
  String get weightKg;

  /// No description provided for @samsungHealthImport.
  ///
  /// In de, this message translates to:
  /// **'Samsung Health Import'**
  String get samsungHealthImport;

  /// No description provided for @samsungHealthImportDescription.
  ///
  /// In de, this message translates to:
  /// **'Der Import sucht automatisch im Ordner \"Downloads/Samsung Health\" nach dem neuesten Export und importiert Schlaf (mit Phasen), Blutdruck und HRV nach Health Connect.'**
  String get samsungHealthImportDescription;

  /// No description provided for @startImport.
  ///
  /// In de, this message translates to:
  /// **'Import starten'**
  String get startImport;

  /// No description provided for @customPath.
  ///
  /// In de, this message translates to:
  /// **'Benutzerdefinierter Pfad: {path}'**
  String customPath(String path);

  /// No description provided for @aiConnectionTitle.
  ///
  /// In de, this message translates to:
  /// **'KI-Anbindung (OpenAI-kompatibel)'**
  String get aiConnectionTitle;

  /// No description provided for @aiConnectionDescription.
  ///
  /// In de, this message translates to:
  /// **'Jeder OpenAI-kompatible Dienst (OpenAI, OpenRouter, LM Studio, vLLM ...). Der API-Key wird sicher im Gerätespeicher (Keychain/Keystore) abgelegt. Ohne Konfiguration ist die KI-Funktion nicht verfügbar.'**
  String get aiConnectionDescription;

  /// No description provided for @baseUrl.
  ///
  /// In de, this message translates to:
  /// **'Base URL'**
  String get baseUrl;

  /// No description provided for @fallbackBaseUrl.
  ///
  /// In de, this message translates to:
  /// **'Fallback-Base-URL (optional)'**
  String get fallbackBaseUrl;

  /// No description provided for @fallbackBaseUrlHint.
  ///
  /// In de, this message translates to:
  /// **'Alternative URL, die automatisch verwendet wird, wenn die Base-URL nicht erreichbar ist – z. B. LAN-IP zu Hause und Tailscale-URL unterwegs.'**
  String get fallbackBaseUrlHint;

  /// No description provided for @apiKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key'**
  String get apiKey;

  /// No description provided for @model.
  ///
  /// In de, this message translates to:
  /// **'Modell'**
  String get model;

  /// No description provided for @selectModel.
  ///
  /// In de, this message translates to:
  /// **'Modell wählen'**
  String get selectModel;

  /// No description provided for @loadingModels.
  ///
  /// In de, this message translates to:
  /// **'Lade Modelle...'**
  String get loadingModels;

  /// No description provided for @testConnection.
  ///
  /// In de, this message translates to:
  /// **'Verbindung testen'**
  String get testConnection;

  /// No description provided for @showApiKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key anzeigen'**
  String get showApiKey;

  /// No description provided for @hideApiKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key verbergen'**
  String get hideApiKey;

  /// No description provided for @targetValues.
  ///
  /// In de, this message translates to:
  /// **'Zielwerte'**
  String get targetValues;

  /// No description provided for @targetHeartRate.
  ///
  /// In de, this message translates to:
  /// **'Ziel Ruhepuls (bpm)'**
  String get targetHeartRate;

  /// No description provided for @targetSteps.
  ///
  /// In de, this message translates to:
  /// **'Ziel Schritte (Tag)'**
  String get targetSteps;

  /// No description provided for @targetSleep.
  ///
  /// In de, this message translates to:
  /// **'Ziel Schlaf (Stunden)'**
  String get targetSleep;

  /// No description provided for @activityLevel.
  ///
  /// In de, this message translates to:
  /// **'Aktivitätslevel'**
  String get activityLevel;

  /// No description provided for @dietaryPreference.
  ///
  /// In de, this message translates to:
  /// **'Ernährungsweise'**
  String get dietaryPreference;

  /// No description provided for @noNutritionData.
  ///
  /// In de, this message translates to:
  /// **'Keine Ernährungsdaten vorhanden.'**
  String get noNutritionData;

  /// No description provided for @relativeMode.
  ///
  /// In de, this message translates to:
  /// **'Relative (%)'**
  String get relativeMode;

  /// No description provided for @absoluteMode.
  ///
  /// In de, this message translates to:
  /// **'Absolute (kcal)'**
  String get absoluteMode;

  /// No description provided for @sugarLabel.
  ///
  /// In de, this message translates to:
  /// **'Zucker'**
  String get sugarLabel;

  /// No description provided for @dietaryFiberLabel.
  ///
  /// In de, this message translates to:
  /// **'Ballaststoffe'**
  String get dietaryFiberLabel;

  /// No description provided for @saturatedFatLabel.
  ///
  /// In de, this message translates to:
  /// **'Gesättigte Fette'**
  String get saturatedFatLabel;

  /// No description provided for @monounsaturatedFatLabel.
  ///
  /// In de, this message translates to:
  /// **'Einfach ungesättigte Fette'**
  String get monounsaturatedFatLabel;

  /// No description provided for @polyunsaturatedFatLabel.
  ///
  /// In de, this message translates to:
  /// **'Mehrfach ungesättigte Fette'**
  String get polyunsaturatedFatLabel;

  /// No description provided for @unsaturatedFatLabel.
  ///
  /// In de, this message translates to:
  /// **'Ungesättigte Fette'**
  String get unsaturatedFatLabel;

  /// No description provided for @transFatLabel.
  ///
  /// In de, this message translates to:
  /// **'Transfettsäuren'**
  String get transFatLabel;

  /// No description provided for @cholesterolLabel.
  ///
  /// In de, this message translates to:
  /// **'Cholesterin'**
  String get cholesterolLabel;

  /// No description provided for @sodiumLabel.
  ///
  /// In de, this message translates to:
  /// **'Natrium'**
  String get sodiumLabel;

  /// No description provided for @calciumLabel.
  ///
  /// In de, this message translates to:
  /// **'Kalzium'**
  String get calciumLabel;

  /// No description provided for @magnesiumLabel.
  ///
  /// In de, this message translates to:
  /// **'Magnesium'**
  String get magnesiumLabel;

  /// No description provided for @phosphorusLabel.
  ///
  /// In de, this message translates to:
  /// **'Phosphor'**
  String get phosphorusLabel;

  /// No description provided for @potassiumLabel.
  ///
  /// In de, this message translates to:
  /// **'Kalium'**
  String get potassiumLabel;

  /// No description provided for @ironLabel.
  ///
  /// In de, this message translates to:
  /// **'Eisen'**
  String get ironLabel;

  /// No description provided for @zincLabel.
  ///
  /// In de, this message translates to:
  /// **'Zink'**
  String get zincLabel;

  /// No description provided for @copperLabel.
  ///
  /// In de, this message translates to:
  /// **'Kupfer'**
  String get copperLabel;

  /// No description provided for @manganeseLabel.
  ///
  /// In de, this message translates to:
  /// **'Mangan'**
  String get manganeseLabel;

  /// No description provided for @seleniumLabel.
  ///
  /// In de, this message translates to:
  /// **'Selen'**
  String get seleniumLabel;

  /// No description provided for @iodineLabel.
  ///
  /// In de, this message translates to:
  /// **'Jod'**
  String get iodineLabel;

  /// No description provided for @chlorideLabel.
  ///
  /// In de, this message translates to:
  /// **'Chlorid'**
  String get chlorideLabel;

  /// No description provided for @chromiumLabel.
  ///
  /// In de, this message translates to:
  /// **'Chrom'**
  String get chromiumLabel;

  /// No description provided for @molybdenumLabel.
  ///
  /// In de, this message translates to:
  /// **'Molybdän'**
  String get molybdenumLabel;

  /// No description provided for @vitaminALabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin A'**
  String get vitaminALabel;

  /// No description provided for @vitaminCLabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin C'**
  String get vitaminCLabel;

  /// No description provided for @vitaminDLabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin D'**
  String get vitaminDLabel;

  /// No description provided for @vitaminELabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin E'**
  String get vitaminELabel;

  /// No description provided for @vitaminKLabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin K'**
  String get vitaminKLabel;

  /// No description provided for @vitaminB1Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B1 (Thiamin)'**
  String get vitaminB1Label;

  /// No description provided for @vitaminB2Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B2 (Riboflavin)'**
  String get vitaminB2Label;

  /// No description provided for @vitaminB3Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B3 (Niacin)'**
  String get vitaminB3Label;

  /// No description provided for @vitaminB5Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B5 (Pantothensäure)'**
  String get vitaminB5Label;

  /// No description provided for @vitaminB6Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B6'**
  String get vitaminB6Label;

  /// No description provided for @biotinLabel.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B7 (Biotin)'**
  String get biotinLabel;

  /// No description provided for @folateLabel.
  ///
  /// In de, this message translates to:
  /// **'Folat'**
  String get folateLabel;

  /// No description provided for @vitaminB12Label.
  ///
  /// In de, this message translates to:
  /// **'Vitamin B12'**
  String get vitaminB12Label;

  /// No description provided for @caffeineLabel.
  ///
  /// In de, this message translates to:
  /// **'Koffein'**
  String get caffeineLabel;

  /// No description provided for @dietaryVegan.
  ///
  /// In de, this message translates to:
  /// **'Vegan'**
  String get dietaryVegan;

  /// No description provided for @dietaryVegetarian.
  ///
  /// In de, this message translates to:
  /// **'Vegetarisch'**
  String get dietaryVegetarian;

  /// No description provided for @dietaryFlexitarian.
  ///
  /// In de, this message translates to:
  /// **'Flexitarisch'**
  String get dietaryFlexitarian;

  /// No description provided for @dietaryOmnivore.
  ///
  /// In de, this message translates to:
  /// **'Omnivor (Allesesser)'**
  String get dietaryOmnivore;

  /// No description provided for @activitySedentary.
  ///
  /// In de, this message translates to:
  /// **'Wenig bis gar keine Bewegung'**
  String get activitySedentary;

  /// No description provided for @activityLightlyActive.
  ///
  /// In de, this message translates to:
  /// **'Leichte Bewegung'**
  String get activityLightlyActive;

  /// No description provided for @activityModeratelyActive.
  ///
  /// In de, this message translates to:
  /// **'Mittlere Bewegung'**
  String get activityModeratelyActive;

  /// No description provided for @activityVeryActive.
  ///
  /// In de, this message translates to:
  /// **'Hohe Bewegung'**
  String get activityVeryActive;

  /// No description provided for @activityExtraActive.
  ///
  /// In de, this message translates to:
  /// **'Extreme Bewegung'**
  String get activityExtraActive;

  /// No description provided for @localAiModel.
  ///
  /// In de, this message translates to:
  /// **'Lokale KI ({model})'**
  String localAiModel(Object model);

  /// No description provided for @diagnosticsSection.
  ///
  /// In de, this message translates to:
  /// **'Diagnose'**
  String get diagnosticsSection;

  /// No description provided for @exportLogs.
  ///
  /// In de, this message translates to:
  /// **'Logs exportieren'**
  String get exportLogs;

  /// No description provided for @dataBackupSection.
  ///
  /// In de, this message translates to:
  /// **'Datensicherung'**
  String get dataBackupSection;

  /// No description provided for @exportBackup.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In de, this message translates to:
  /// **'Importieren'**
  String get importBackup;

  /// No description provided for @backupImported.
  ///
  /// In de, this message translates to:
  /// **'{imported} Gerichte importiert ({total} gesamt)'**
  String backupImported(Object imported, Object total);

  /// No description provided for @backupExportedToDownloads.
  ///
  /// In de, this message translates to:
  /// **'In Downloads gespeichert: {fileName}'**
  String backupExportedToDownloads(Object fileName);

  /// No description provided for @backupFailed.
  ///
  /// In de, this message translates to:
  /// **'Backup fehlgeschlagen: {error}'**
  String backupFailed(Object error);

  /// No description provided for @tabStart.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get tabStart;

  /// No description provided for @tabEssen.
  ///
  /// In de, this message translates to:
  /// **'Essen'**
  String get tabEssen;

  /// No description provided for @tabKardio.
  ///
  /// In de, this message translates to:
  /// **'Kardio'**
  String get tabKardio;

  /// No description provided for @tabSchlaf.
  ///
  /// In de, this message translates to:
  /// **'Schlaf'**
  String get tabSchlaf;

  /// No description provided for @logsExportFailed.
  ///
  /// In de, this message translates to:
  /// **'Log-Export fehlgeschlagen: {message}'**
  String logsExportFailed(Object message);

  /// No description provided for @foodListTitle.
  ///
  /// In de, this message translates to:
  /// **'Gegessene Sachen'**
  String get foodListTitle;

  /// No description provided for @foodListSub.
  ///
  /// In de, this message translates to:
  /// **'In Health Connect gespeicherte Mahlzeiten'**
  String get foodListSub;

  /// No description provided for @deleteMealConfirm.
  ///
  /// In de, this message translates to:
  /// **'{name} wirklich löschen?'**
  String deleteMealConfirm(Object name);

  /// No description provided for @mealLogEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Mahlzeiten gespeichert.'**
  String get mealLogEmpty;

  /// No description provided for @mealDeleted.
  ///
  /// In de, this message translates to:
  /// **'{name} gelöscht'**
  String mealDeleted(Object name);

  /// No description provided for @mealMacroLine.
  ///
  /// In de, this message translates to:
  /// **'{kcal} kcal • Eiw {protein} g • Fette: {fat} g • Kohlenh {carbs} g'**
  String mealMacroLine(Object carbs, Object fat, Object kcal, Object protein);

  /// No description provided for @yesterday.
  ///
  /// In de, this message translates to:
  /// **'Gestern'**
  String get yesterday;

  /// No description provided for @morningSegment.
  ///
  /// In de, this message translates to:
  /// **'Vormittag'**
  String get morningSegment;

  /// No description provided for @middaySegment.
  ///
  /// In de, this message translates to:
  /// **'Mittag'**
  String get middaySegment;

  /// No description provided for @eveningSegment.
  ///
  /// In de, this message translates to:
  /// **'Abend'**
  String get eveningSegment;

  /// No description provided for @genderLabel.
  ///
  /// In de, this message translates to:
  /// **'Geschlecht'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In de, this message translates to:
  /// **'Männlich'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In de, this message translates to:
  /// **'Weiblich'**
  String get genderFemale;

  /// No description provided for @genderNone.
  ///
  /// In de, this message translates to:
  /// **'Nicht angegeben'**
  String get genderNone;

  /// No description provided for @energyTargetLabel.
  ///
  /// In de, this message translates to:
  /// **'Ziel: {kcal} kcal'**
  String energyTargetLabel(Object kcal);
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
