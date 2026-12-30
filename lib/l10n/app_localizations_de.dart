// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'ViTrends AI';

  @override
  String get settings => 'Einstellungen';

  @override
  String get heartRate => 'Ruhepuls';

  @override
  String get activity => 'Aktivität';

  @override
  String get sleep => 'Schlaf';

  @override
  String get nutrition => 'Ernährung';

  @override
  String get water => 'Wasser';

  @override
  String get body => 'Körper';

  @override
  String get favorites => 'Favoriten';

  @override
  String get favoritesSub => 'Sofort hinzufügen';

  @override
  String get foodScanner => 'Foodscanner';

  @override
  String get foodScannerSub => 'KI-Analyse';

  @override
  String get sleepDetails => 'Schlaf Details';

  @override
  String get favoritesTitle => 'Favoriten';

  @override
  String get cardioDetails => 'Herz & Kreislauf';

  @override
  String get bodyDetails => 'Gewicht';

  @override
  String get nutritionAndLifestyle => 'Ernährung & Lifestyle';

  @override
  String get foodScannerError =>
      'Das Essen konnte leider nicht erkannt werden. Serverfehler.';

  @override
  String get foodScannerSaveForLaterSuccess => 'Foto für später gespeichert.';

  @override
  String get foodScannerDiscardConfirmTitle => 'Scan verwerfen?';

  @override
  String get foodScannerDiscardConfirmContent =>
      'Möchtest du diesen Foodscan wirklich löschen?';

  @override
  String get keep => 'Behalten';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get loading => 'Laden...';

  @override
  String get foodScannerSavedToHealth => 'In Health gespeichert!';

  @override
  String get newScan => 'Neuer Scan';

  @override
  String get processPending => 'Offene bearbeiten';

  @override
  String get pendingScansTitle => 'Offene Foodscans';

  @override
  String pendingScansContent(Object count) {
    return 'Du hast $count noch nicht zugeordnete Foodscans. Möchtest du diese jetzt bearbeiten?';
  }

  @override
  String get permissionRestricted => 'Zugriff eingeschränkt';

  @override
  String get permissionOtherApps =>
      'Bitte erlaube in den Health Connect Einstellungen den Zugriff für \"Andere Apps\".';

  @override
  String get permissionMissingOtherApps => 'Berechtigung fehlt (Andere Apps)';

  @override
  String get sampleDataBadge => 'Beispielwerte';

  @override
  String sampleDataNote(Object days) {
    return 'Beispielwerte – keine Messdaten in den letzten $days Tagen.';
  }

  @override
  String get sampleDataInsight => 'Beispielwerte – keine echten Daten.';

  @override
  String get targetEstimated => 'Ziel geschätzt';

  @override
  String get noData => 'Keine Daten';

  @override
  String get analyzingData => 'Analysiere Daten...';

  @override
  String get analysisFailed => 'Analyse fehlgeschlagen.';

  @override
  String get error => 'Fehler';

  @override
  String get loadFailed => 'Laden fehlgeschlagen';

  @override
  String get checkPermission => 'Bitte Berechtigung prüfen.';

  @override
  String get dailyGoalReached => 'Tagesziel erreicht!';

  @override
  String get stepsLabel => 'Schritte';

  @override
  String nochSchritteBisZiel(String remaining) {
    return 'Noch $remaining Schritte bis zum Ziel.';
  }

  @override
  String letzteNacht(String hours) {
    return 'Letzte Nacht: ${hours}h';
  }

  @override
  String get sleepGoalReached => 'Schlafziel erreicht!';

  @override
  String nochBisSchlafziel(String remaining) {
    return 'Noch bis zum Schlafziel: ${remaining}h';
  }

  @override
  String get sleepDurationLabel => 'Schlafdauer';

  @override
  String get avg7Days => 'Ø Letzte 7 Tage';

  @override
  String get noDataForAiInsight => 'Keine Daten für KI-Analyse.';

  @override
  String get analyzingNutrition => 'Analysiere Ernährung...';

  @override
  String get today => 'Heute';

  @override
  String get hydrationGoalReached => 'Ziel erreicht! Gut hydriert.';

  @override
  String get drinkWater => 'Trink noch ein Glas Wasser.';

  @override
  String get weightStable => 'Dein Gewicht ist stabil.';

  @override
  String get weightLabel => 'Gewicht';

  @override
  String errorWithMessage(String message) {
    return 'Fehler: $message';
  }

  @override
  String loadErrorWithMessage(String message) {
    return 'Fehler beim Laden: $message';
  }

  @override
  String get noDataAvailable => 'Keine Daten verfügbar.';

  @override
  String get aiAnalysis => 'KI-Analyse';

  @override
  String get showLess => 'Weniger anzeigen';

  @override
  String get showMore => 'Mehr anzeigen';

  @override
  String get macros30Days => 'Makros der letzten 30 Tage';

  @override
  String get proteinIntake => 'Proteinaufnahme';

  @override
  String get magnesiumIntake => 'Magnesiumaufnahme';

  @override
  String get calciumIntake => 'Kalziumaufnahme';

  @override
  String get vitaminDIntake => 'Vitamin-D-Aufnahme';

  @override
  String get restingHr30Days => 'Ruhepuls der letzten 30 Tage';

  @override
  String get bloodPressure30Days => 'Blutdruck der letzten 30 Tage';

  @override
  String get weight30Days => 'Gewicht der letzten 30 Tage';

  @override
  String get weight12Months => 'Gewicht der letzten 12 Monate';

  @override
  String get hrvTitle30Days => 'HRV (RMSSD) – 30 Tage';

  @override
  String get hrvDescription =>
      'Herzratenvariabilität während des Schlafs. Höhere Werte = bessere Erholung. Orange: eigene 30-Tage-Baseline · Grün: Alters-Referenz.';

  @override
  String get currently => 'Aktuell';

  @override
  String get avg30Days => 'Ø 30 Tage';

  @override
  String get maximum => 'Maximum';

  @override
  String get noHrvData =>
      'Keine HRV-Daten vorhanden.\nBitte Samsung Health Daten importieren.';

  @override
  String baselineHrvLabel(String value) {
    return 'Baseline Ø $value ms';
  }

  @override
  String ageReferenceLabel(String value) {
    return 'Alter ~$value ms';
  }

  @override
  String get noFavoritesYet => 'Noch keine Favoriten gespeichert.';

  @override
  String dishDeleted(String name) {
    return '$name gelöscht';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String dishUsage(String kcal, String count) {
    return '$kcal kcal • ${count}x genutzt';
  }

  @override
  String get edit => 'Bearbeiten';

  @override
  String get saveToHealth => 'In Health speichern';

  @override
  String get editFavoriteTitle => 'Favorit bearbeiten';

  @override
  String get nameLabel => 'Name';

  @override
  String get requiredField => 'Pflichtfeld';

  @override
  String get invalidInput => 'Ungültig';

  @override
  String get calories => 'Kalorien';

  @override
  String get protein => 'Protein';

  @override
  String get fat => 'Fett';

  @override
  String get carbs => 'Kohlenhydrate';

  @override
  String get micronutrients => 'Mikronährstoffe';

  @override
  String get micronutrientsColon => 'Mikronährstoffe:';

  @override
  String get noWordsYet => 'Noch keine Wörter vorhanden.';

  @override
  String get refineAnalysis => 'Analyse verfeinern';

  @override
  String get refineHint => 'Was möchtest du ergänzen?';

  @override
  String get startAnalysis => 'Analyse starten';

  @override
  String get frequentAdditions => 'Häufige Ergänzungen:';

  @override
  String get aiAnalyzingPhoto => 'KI analysiert dein Foto...';

  @override
  String get analysisCancelled => 'Analyse abgebrochen.';

  @override
  String get mainMeal => 'Hauptmahlzeit';

  @override
  String get snack => 'Snack';

  @override
  String get adjust => 'Anpassen';

  @override
  String caloriesWithValue(String value) {
    return 'Kalorien: $value kcal';
  }

  @override
  String proteinWithValue(String value) {
    return 'Protein: $value g';
  }

  @override
  String totalFatWithValue(String value) {
    return 'Fett gesamt: $value g';
  }

  @override
  String totalCarbsWithValue(String value) {
    return 'Kohlenhydrate gesamt: $value g';
  }

  @override
  String ofWhichSugarWithValue(String value) {
    return '  davon Zucker: $value g';
  }

  @override
  String fiberWithValue(String value) {
    return 'Ballaststoffe: $value g';
  }

  @override
  String calciumWithValue(String value) {
    return 'Kalzium: $value mg';
  }

  @override
  String ironWithValue(String value) {
    return 'Eisen: $value mg';
  }

  @override
  String potassiumWithValue(String value) {
    return 'Kalium: $value mg';
  }

  @override
  String zincWithValue(String value) {
    return 'Zink: $value mg';
  }

  @override
  String vitaminCWithValue(String value) {
    return 'Vitamin C: $value mg';
  }

  @override
  String vitaminDWithValue(String value) {
    return 'Vitamin D: $value mg';
  }

  @override
  String caffeineWithValue(String value) {
    return 'Koffein: $value mg';
  }

  @override
  String waterWithValue(String value) {
    return 'Wasser: $value ml';
  }

  @override
  String get sourcePrefix => 'Quelle: ';

  @override
  String sourceDuration(String seconds) {
    return ' • ${seconds}s';
  }

  @override
  String get decideLater => 'Später bestimmen';

  @override
  String get saveAsFavorite => 'Als Favorit merken';

  @override
  String get newLabel => 'Neu';

  @override
  String get analysisAndFavoriteSaved => 'Analyse & Favorit gespeichert';

  @override
  String get analysisSaved => 'Analyse gespeichert';

  @override
  String get readyForFood => 'Bereit für dein Essen?';

  @override
  String get foodScannerIntro =>
      'Mache ein Foto von deinem Gericht, um Kalorien und Nährwerte automatisch zu bestimmen.';

  @override
  String get openCamera => 'Kamera öffnen';

  @override
  String get fileAccessRequired => 'Dateizugriff erforderlich';

  @override
  String get fileAccessRequiredContent =>
      'Zum Lesen des Samsung-Health-Exports braucht die App den Zugriff auf alle Dateien. Bitte aktiviere in den geöffneten Einstellungen „Zugriff auf alle Dateien“ für ViTrends und starte dann den Import erneut.';

  @override
  String get ok => 'OK';

  @override
  String importErrorSleep(String error) {
    return 'Schlaf: $error';
  }

  @override
  String importErrorBloodPressure(String error) {
    return 'Blutdruck: $error';
  }

  @override
  String importErrorHrv(String error) {
    return 'HRV: $error';
  }

  @override
  String importDone(String sleep, String bp, String hrv) {
    return 'Import fertig: $sleep Schlaf-Sessions, $bp Blutdruck, $hrv HRV.';
  }

  @override
  String importWithErrors(String errors) {
    return 'Import mit Fehlern: $errors';
  }

  @override
  String importError(String message) {
    return 'Fehler beim Import: $message';
  }

  @override
  String get modelsMissingCredentials =>
      'Bitte Base-URL und API-Key eingeben, bevor die Modelle geladen werden.';

  @override
  String connectionOk(String count) {
    return 'Verbindung OK! $count Modelle gefunden.';
  }

  @override
  String modelsLoadFailed(String message) {
    return 'Modelle konnten nicht geladen werden: $message';
  }

  @override
  String get connectionTestError => 'Verbindungstest Fehler';

  @override
  String get healthSyncRunning => 'Abgleich mit Health Connect läuft...';

  @override
  String get syncSuccess => 'Daten erfolgreich synchronisiert.';

  @override
  String get noRecentData => 'Keine aktuellen Daten gefunden.';

  @override
  String get userProfile => 'Benutzerprofil';

  @override
  String get birthYear => 'Geburtsjahr';

  @override
  String get heightMeters => 'Größe (m)';

  @override
  String get weightKg => 'Gewicht (kg)';

  @override
  String get samsungHealthImport => 'Samsung Health Import';

  @override
  String get samsungHealthImportDescription =>
      'Der Import sucht automatisch im Ordner \"Downloads/Samsung Health\" nach dem neuesten Export und importiert Schlaf (mit Phasen), Blutdruck und HRV nach Health Connect.';

  @override
  String get startImport => 'Import starten';

  @override
  String customPath(String path) {
    return 'Benutzerdefinierter Pfad: $path';
  }

  @override
  String get aiConnectionTitle => 'KI-Anbindung (OpenAI-kompatibel)';

  @override
  String get aiConnectionDescription =>
      'Jeder OpenAI-kompatible Dienst (OpenAI, OpenRouter, LM Studio, vLLM ...). Der API-Key wird sicher im Gerätespeicher (Keychain/Keystore) abgelegt. Ohne Konfiguration ist die KI-Funktion nicht verfügbar.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get fallbackBaseUrl => 'Fallback-Base-URL (optional)';

  @override
  String get fallbackBaseUrlHint =>
      'Alternative URL, die automatisch verwendet wird, wenn die Base-URL nicht erreichbar ist – z. B. LAN-IP zu Hause und Tailscale-URL unterwegs.';

  @override
  String get apiKey => 'API-Key';

  @override
  String get model => 'Modell';

  @override
  String get selectModel => 'Modell wählen';

  @override
  String get loadingModels => 'Lade Modelle...';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get showApiKey => 'API-Key anzeigen';

  @override
  String get hideApiKey => 'API-Key verbergen';

  @override
  String get targetValues => 'Zielwerte';

  @override
  String get targetHeartRate => 'Ziel Ruhepuls (bpm)';

  @override
  String get targetSteps => 'Ziel Schritte (Tag)';

  @override
  String get targetSleep => 'Ziel Schlaf (Stunden)';

  @override
  String get activityLevel => 'Aktivitätslevel';

  @override
  String get dietaryPreference => 'Ernährungsweise';

  @override
  String get noNutritionData => 'Keine Ernährungsdaten vorhanden.';

  @override
  String get relativeMode => 'Relative (%)';

  @override
  String get absoluteMode => 'Absolute (kcal)';

  @override
  String get sugarLabel => 'Zucker';

  @override
  String get dietaryFiberLabel => 'Ballaststoffe';

  @override
  String get saturatedFatLabel => 'Gesättigte Fette';

  @override
  String get monounsaturatedFatLabel => 'Einfach ungesättigte Fette';

  @override
  String get polyunsaturatedFatLabel => 'Mehrfach ungesättigte Fette';

  @override
  String get unsaturatedFatLabel => 'Ungesättigte Fette';

  @override
  String get transFatLabel => 'Transfettsäuren';

  @override
  String get cholesterolLabel => 'Cholesterin';

  @override
  String get sodiumLabel => 'Natrium';

  @override
  String get calciumLabel => 'Kalzium';

  @override
  String get magnesiumLabel => 'Magnesium';

  @override
  String get phosphorusLabel => 'Phosphor';

  @override
  String get potassiumLabel => 'Kalium';

  @override
  String get ironLabel => 'Eisen';

  @override
  String get zincLabel => 'Zink';

  @override
  String get copperLabel => 'Kupfer';

  @override
  String get manganeseLabel => 'Mangan';

  @override
  String get seleniumLabel => 'Selen';

  @override
  String get iodineLabel => 'Jod';

  @override
  String get chlorideLabel => 'Chlorid';

  @override
  String get chromiumLabel => 'Chrom';

  @override
  String get molybdenumLabel => 'Molybdän';

  @override
  String get vitaminALabel => 'Vitamin A';

  @override
  String get vitaminCLabel => 'Vitamin C';

  @override
  String get vitaminDLabel => 'Vitamin D';

  @override
  String get vitaminELabel => 'Vitamin E';

  @override
  String get vitaminKLabel => 'Vitamin K';

  @override
  String get vitaminB1Label => 'Vitamin B1 (Thiamin)';

  @override
  String get vitaminB2Label => 'Vitamin B2 (Riboflavin)';

  @override
  String get vitaminB3Label => 'Vitamin B3 (Niacin)';

  @override
  String get vitaminB5Label => 'Vitamin B5 (Pantothensäure)';

  @override
  String get vitaminB6Label => 'Vitamin B6';

  @override
  String get biotinLabel => 'Vitamin B7 (Biotin)';

  @override
  String get folateLabel => 'Folat';

  @override
  String get vitaminB12Label => 'Vitamin B12';

  @override
  String get caffeineLabel => 'Koffein';

  @override
  String get dietaryVegan => 'Vegan';

  @override
  String get dietaryVegetarian => 'Vegetarisch';

  @override
  String get dietaryFlexitarian => 'Flexitarisch';

  @override
  String get dietaryOmnivore => 'Omnivor (Allesesser)';

  @override
  String get activitySedentary => 'Wenig bis gar keine Bewegung';

  @override
  String get activityLightlyActive => 'Leichte Bewegung';

  @override
  String get activityModeratelyActive => 'Mittlere Bewegung';

  @override
  String get activityVeryActive => 'Hohe Bewegung';

  @override
  String get activityExtraActive => 'Extreme Bewegung';

  @override
  String localAiModel(Object model) {
    return 'Lokale KI ($model)';
  }

  @override
  String get diagnosticsSection => 'Diagnose';

  @override
  String get exportLogs => 'Logs exportieren';

  @override
  String get dataBackupSection => 'Datensicherung';

  @override
  String get exportBackup => 'Exportieren';

  @override
  String get importBackup => 'Importieren';

  @override
  String backupImported(Object imported, Object total) {
    return '$imported Gerichte importiert ($total gesamt)';
  }

  @override
  String backupExportedToDownloads(Object fileName) {
    return 'In Downloads gespeichert: $fileName';
  }

  @override
  String backupFailed(Object error) {
    return 'Backup fehlgeschlagen: $error';
  }

  @override
  String get tabStart => 'Start';

  @override
  String get tabEssen => 'Essen';

  @override
  String get tabKardio => 'Kardio';

  @override
  String get tabSchlaf => 'Schlaf';

  @override
  String logsExportFailed(Object message) {
    return 'Log-Export fehlgeschlagen: $message';
  }

  @override
  String get foodListTitle => 'Gegessene Sachen';

  @override
  String get foodListSub => 'In Health Connect gespeicherte Mahlzeiten';

  @override
  String deleteMealConfirm(Object name) {
    return '$name wirklich löschen?';
  }

  @override
  String get mealLogEmpty => 'Noch keine Mahlzeiten gespeichert.';

  @override
  String mealDeleted(Object name) {
    return '$name gelöscht';
  }

  @override
  String mealMacroLine(Object carbs, Object fat, Object kcal, Object protein) {
    return '$kcal kcal • Eiw $protein g • Fette: $fat g • Kohlenh $carbs g';
  }

  @override
  String get yesterday => 'Gestern';

  @override
  String get morningSegment => 'Vormittag';

  @override
  String get middaySegment => 'Mittag';

  @override
  String get eveningSegment => 'Abend';

  @override
  String get genderLabel => 'Geschlecht';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderNone => 'Nicht angegeben';

  @override
  String energyTargetLabel(Object kcal) {
    return 'Ziel: $kcal kcal';
  }
}
