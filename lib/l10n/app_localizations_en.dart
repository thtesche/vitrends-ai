// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ViTrends AI';

  @override
  String get settings => 'Settings';

  @override
  String get heartRate => 'Resting Heart Rate';

  @override
  String get activity => 'Activity';

  @override
  String get sleep => 'Sleep';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get water => 'Water';

  @override
  String get body => 'Body';

  @override
  String get favorites => 'Favorites';

  @override
  String get favoritesSub => 'Tap to add';

  @override
  String get foodScanner => 'Food Scanner';

  @override
  String get foodScannerSub => 'AI Analysis';

  @override
  String get sleepDetails => 'Sleep Details';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get activityDetails => 'Activity Details';

  @override
  String get cardioDetails => 'Cardio & Circulation';

  @override
  String get bodyDetails => 'Weight';

  @override
  String get nutritionAndLifestyle => 'Nutrition & Lifestyle';

  @override
  String get foodScannerError => 'Could not recognize the food. Server error.';

  @override
  String get foodScannerSaveForLaterSuccess => 'Photo saved for later.';

  @override
  String get foodScannerDiscardConfirmTitle => 'Discard scan?';

  @override
  String get foodScannerDiscardConfirmContent =>
      'Do you really want to delete this food scan?';

  @override
  String get keep => 'Keep';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading...';

  @override
  String get foodScannerSavedToHealth => 'Saved to Health!';

  @override
  String get newScan => 'New Scan';

  @override
  String get processPending => 'Process Pending';

  @override
  String get pendingScansTitle => 'Pending Food Scans';

  @override
  String pendingScansContent(Object count) {
    return 'You have $count unassigned food scans. Would you like to process them now?';
  }

  @override
  String get permissionRestricted => 'Access Restricted';

  @override
  String get permissionOtherApps =>
      'Please allow access for \"Other apps\" in Health Connect settings.';

  @override
  String get permissionMissingOtherApps => 'Permission missing (Other apps)';

  @override
  String get sampleDataBadge => 'Sample data';

  @override
  String sampleDataNote(Object days) {
    return 'Sample data – no measurements in the last $days days.';
  }

  @override
  String get sampleDataInsight => 'Sample data – no real measurements.';

  @override
  String get targetEstimated => 'Estimated target';

  @override
  String get noData => 'No data';
}
