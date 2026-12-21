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
  String get activityDetails => 'Aktivität Details';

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
}
