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

  @override
  String get analyzingData => 'Analyzing data...';

  @override
  String get analysisFailed => 'Analysis failed.';

  @override
  String get error => 'Error';

  @override
  String get loadFailed => 'Loading failed';

  @override
  String get checkPermission => 'Please check permissions.';

  @override
  String get dailyGoalReached => 'Daily goal reached!';

  @override
  String get stepsLabel => 'Steps';

  @override
  String nochSchritteBisZiel(String remaining) {
    return '$remaining steps left to reach your goal.';
  }

  @override
  String letzteNacht(String hours) {
    return 'Last night: ${hours}h';
  }

  @override
  String get sleepGoalReached => 'Sleep goal reached!';

  @override
  String nochBisSchlafziel(String remaining) {
    return '${remaining}h left to reach your sleep goal.';
  }

  @override
  String get sleepDurationLabel => 'Sleep duration';

  @override
  String get avg7Days => 'Ø Last 7 days';

  @override
  String get noDataForAiInsight => 'No data for AI analysis.';

  @override
  String get analyzingNutrition => 'Analyzing nutrition...';

  @override
  String get today => 'Today';

  @override
  String get hydrationGoalReached => 'Goal reached! Well hydrated.';

  @override
  String get drinkWater => 'Drink another glass of water.';

  @override
  String get weightStable => 'Your weight is stable.';

  @override
  String get weightLabel => 'Weight';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String loadErrorWithMessage(String message) {
    return 'Error loading: $message';
  }

  @override
  String get noDataAvailable => 'No data available.';

  @override
  String get aiAnalysis => 'AI Analysis';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get macros30Days => 'Macros of the last 30 days';

  @override
  String get proteinIntake => 'Protein intake';

  @override
  String get magnesiumIntake => 'Magnesium intake';

  @override
  String get calciumIntake => 'Calcium intake';

  @override
  String get vitaminDIntake => 'Vitamin D intake';

  @override
  String get restingHr30Days => 'Resting heart rate of the last 30 days';

  @override
  String get bloodPressure30Days => 'Blood pressure of the last 30 days';

  @override
  String get weight30Days => 'Weight of the last 30 days';

  @override
  String get weight12Months => 'Weight of the last 12 months';

  @override
  String get hrvTitle30Days => 'HRV (RMSSD) – 30 days';

  @override
  String get hrvDescription =>
      'Heart rate variability during sleep. Higher values = better recovery. Orange: personal 30-day baseline · Green: age reference.';

  @override
  String get currently => 'Current';

  @override
  String get avg30Days => 'Ø 30 days';

  @override
  String get maximum => 'Maximum';

  @override
  String get noHrvData =>
      'No HRV data available.\nPlease import Samsung Health data.';

  @override
  String baselineHrvLabel(String value) {
    return 'Baseline Ø $value ms';
  }

  @override
  String ageReferenceLabel(String value) {
    return 'Age ~$value ms';
  }

  @override
  String get noFavoritesYet => 'No favorites saved yet.';

  @override
  String dishDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get undo => 'Undo';

  @override
  String dishUsage(String kcal, String count) {
    return '$kcal kcal • used ${count}x';
  }

  @override
  String get edit => 'Edit';

  @override
  String get saveToHealth => 'Save to Health';

  @override
  String get editFavoriteTitle => 'Edit favorite';

  @override
  String get nameLabel => 'Name';

  @override
  String get requiredField => 'Required field';

  @override
  String get invalidInput => 'Invalid';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get fat => 'Fat';

  @override
  String get carbs => 'Carbs';

  @override
  String get micronutrients => 'Micronutrients';

  @override
  String get micronutrientsColon => 'Micronutrients:';

  @override
  String get noWordsYet => 'No words yet.';

  @override
  String get refineAnalysis => 'Refine analysis';

  @override
  String get refineHint => 'What would you like to add?';

  @override
  String get startAnalysis => 'Start analysis';

  @override
  String get frequentAdditions => 'Frequent additions:';

  @override
  String get aiAnalyzingPhoto => 'AI is analyzing your photo...';

  @override
  String get analysisCancelled => 'Analysis cancelled.';

  @override
  String get mainMeal => 'Main meal';

  @override
  String get snack => 'Snack';

  @override
  String get adjust => 'Adjust';

  @override
  String caloriesWithValue(String value) {
    return 'Calories: $value kcal';
  }

  @override
  String proteinWithValue(String value) {
    return 'Protein: $value g';
  }

  @override
  String totalFatWithValue(String value) {
    return 'Total fat: $value g';
  }

  @override
  String totalCarbsWithValue(String value) {
    return 'Total carbs: $value g';
  }

  @override
  String ofWhichSugarWithValue(String value) {
    return '  of which sugar: $value g';
  }

  @override
  String fiberWithValue(String value) {
    return 'Fiber: $value g';
  }

  @override
  String calciumWithValue(String value) {
    return 'Calcium: $value mg';
  }

  @override
  String ironWithValue(String value) {
    return 'Iron: $value mg';
  }

  @override
  String potassiumWithValue(String value) {
    return 'Potassium: $value mg';
  }

  @override
  String zincWithValue(String value) {
    return 'Zinc: $value mg';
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
    return 'Caffeine: $value mg';
  }

  @override
  String waterWithValue(String value) {
    return 'Water: $value ml';
  }

  @override
  String get sourcePrefix => 'Source: ';

  @override
  String sourceDuration(String seconds) {
    return ' • ${seconds}s';
  }

  @override
  String get decideLater => 'Decide later';

  @override
  String get saveAsFavorite => 'Save as favorite';

  @override
  String get newLabel => 'New';

  @override
  String get analysisAndFavoriteSaved => 'Analysis & favorite saved';

  @override
  String get analysisSaved => 'Analysis saved';

  @override
  String get readyForFood => 'Ready for your meal?';

  @override
  String get foodScannerIntro =>
      'Take a photo of your dish to automatically determine calories and nutrients.';

  @override
  String get openCamera => 'Open camera';

  @override
  String get fileAccessRequired => 'File access required';

  @override
  String get fileAccessRequiredContent =>
      'To read the Samsung Health export, the app needs access to all files. Please enable \"Access to all files\" for ViTrends in the opened settings, then start the import again.';

  @override
  String get ok => 'OK';

  @override
  String importErrorSleep(String error) {
    return 'Sleep: $error';
  }

  @override
  String importErrorBloodPressure(String error) {
    return 'Blood pressure: $error';
  }

  @override
  String importErrorHrv(String error) {
    return 'HRV: $error';
  }

  @override
  String importDone(String sleep, String bp, String hrv) {
    return 'Import done: $sleep sleep sessions, $bp blood pressure, $hrv HRV.';
  }

  @override
  String importWithErrors(String errors) {
    return 'Import with errors: $errors';
  }

  @override
  String importError(String message) {
    return 'Import error: $message';
  }

  @override
  String get modelsMissingCredentials =>
      'Please enter base URL and API key before loading the models.';

  @override
  String connectionOk(String count) {
    return 'Connection OK! Found $count models.';
  }

  @override
  String modelsLoadFailed(String message) {
    return 'Could not load models: $message';
  }

  @override
  String get connectionTestError => 'Connection test error';

  @override
  String get healthSyncRunning => 'Syncing with Health Connect...';

  @override
  String get syncSuccess => 'Data synchronized successfully.';

  @override
  String get noRecentData => 'No recent data found.';

  @override
  String get userProfile => 'User profile';

  @override
  String get birthYear => 'Birth year';

  @override
  String get heightMeters => 'Height (m)';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get samsungHealthImport => 'Samsung Health Import';

  @override
  String get samsungHealthImportDescription =>
      'The import automatically looks for the newest export in the \"Downloads/Samsung Health\" folder and imports sleep (with stages), blood pressure and HRV to Health Connect.';

  @override
  String get startImport => 'Start import';

  @override
  String customPath(String path) {
    return 'Custom path: $path';
  }

  @override
  String get aiConnectionTitle => 'AI connection (OpenAI-compatible)';

  @override
  String get aiConnectionDescription =>
      'Any OpenAI-compatible service (OpenAI, OpenRouter, LM Studio, vLLM ...). The API key is stored securely on the device (Keychain/Keystore). Without configuration, AI features are not available.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get fallbackBaseUrl => 'Fallback Base URL (optional)';

  @override
  String get fallbackBaseUrlHint =>
      'Alternative URL, used automatically when the base URL is unreachable — e.g. LAN IP at home and Tailscale URL on the go.';

  @override
  String get apiKey => 'API Key';

  @override
  String get model => 'Model';

  @override
  String get selectModel => 'Select model';

  @override
  String get loadingModels => 'Loading models...';

  @override
  String get testConnection => 'Test connection';

  @override
  String get showApiKey => 'Show API key';

  @override
  String get hideApiKey => 'Hide API key';

  @override
  String get targetValues => 'Target values';

  @override
  String get targetHeartRate => 'Target resting heart rate (bpm)';

  @override
  String get targetSteps => 'Target steps (day)';

  @override
  String get targetSleep => 'Target sleep (hours)';

  @override
  String get activityLevel => 'Activity level';

  @override
  String get dietaryPreference => 'Dietary preference';

  @override
  String get noNutritionData => 'No nutrition data available.';

  @override
  String get relativeMode => 'Relative (%)';

  @override
  String get absoluteMode => 'Absolute (kcal)';

  @override
  String get sugarLabel => 'Sugar';

  @override
  String get dietaryFiberLabel => 'Dietary fiber';

  @override
  String get saturatedFatLabel => 'Saturated fats';

  @override
  String get monounsaturatedFatLabel => 'Monounsaturated fats';

  @override
  String get polyunsaturatedFatLabel => 'Polyunsaturated fats';

  @override
  String get unsaturatedFatLabel => 'Unsaturated fats';

  @override
  String get transFatLabel => 'Trans fats';

  @override
  String get cholesterolLabel => 'Cholesterol';

  @override
  String get sodiumLabel => 'Sodium';

  @override
  String get calciumLabel => 'Calcium';

  @override
  String get magnesiumLabel => 'Magnesium';

  @override
  String get phosphorusLabel => 'Phosphorus';

  @override
  String get potassiumLabel => 'Potassium';

  @override
  String get ironLabel => 'Iron';

  @override
  String get zincLabel => 'Zinc';

  @override
  String get copperLabel => 'Copper';

  @override
  String get manganeseLabel => 'Manganese';

  @override
  String get seleniumLabel => 'Selenium';

  @override
  String get iodineLabel => 'Iodine';

  @override
  String get chlorideLabel => 'Chloride';

  @override
  String get chromiumLabel => 'Chromium';

  @override
  String get molybdenumLabel => 'Molybdenum';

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
  String get vitaminB1Label => 'Vitamin B1 (Thiamine)';

  @override
  String get vitaminB2Label => 'Vitamin B2 (Riboflavin)';

  @override
  String get vitaminB3Label => 'Vitamin B3 (Niacin)';

  @override
  String get vitaminB5Label => 'Vitamin B5 (Pantothenic acid)';

  @override
  String get vitaminB6Label => 'Vitamin B6';

  @override
  String get biotinLabel => 'Vitamin B7 (Biotin)';

  @override
  String get folateLabel => 'Folate';

  @override
  String get vitaminB12Label => 'Vitamin B12';

  @override
  String get caffeineLabel => 'Caffeine';

  @override
  String get dietaryVegan => 'Vegan';

  @override
  String get dietaryVegetarian => 'Vegetarian';

  @override
  String get dietaryFlexitarian => 'Flexitarian';

  @override
  String get dietaryOmnivore => 'Omnivore (eats everything)';

  @override
  String get activitySedentary => 'Little to no exercise';

  @override
  String get activityLightlyActive => 'Light exercise';

  @override
  String get activityModeratelyActive => 'Moderate exercise';

  @override
  String get activityVeryActive => 'Heavy exercise';

  @override
  String get activityExtraActive => 'Very heavy exercise';

  @override
  String localAiModel(Object model) {
    return 'Local AI ($model)';
  }

  @override
  String get diagnosticsSection => 'Diagnostics';

  @override
  String get exportLogs => 'Export logs';

  @override
  String get dataBackupSection => 'Data backup';

  @override
  String get exportBackup => 'Export';

  @override
  String get importBackup => 'Import';

  @override
  String backupImported(Object imported, Object total) {
    return 'Imported $imported dishes ($total total)';
  }

  @override
  String backupExportedToDownloads(Object fileName) {
    return 'Saved to Downloads: $fileName';
  }

  @override
  String backupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String get tabStart => 'Start';

  @override
  String get tabEssen => 'Food';

  @override
  String get tabKardio => 'Cardio';

  @override
  String get tabSchlaf => 'Sleep';

  @override
  String logsExportFailed(Object message) {
    return 'Log export failed: $message';
  }

  @override
  String get foodListTitle => 'Eaten foods';

  @override
  String get foodListSub => 'Meals saved via Health Connect';

  @override
  String deleteMealConfirm(Object name) {
    return 'Really delete $name?';
  }

  @override
  String get mealLogEmpty => 'No meals saved yet.';

  @override
  String mealDeleted(Object name) {
    return '$name deleted';
  }

  @override
  String mealMacroLine(Object carbs, Object fat, Object kcal, Object protein) {
    return '$kcal kcal • Pro: $protein g • Fat: $fat g • Carbs: $carbs g';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get morningSegment => 'Morning';

  @override
  String get middaySegment => 'Midday';

  @override
  String get eveningSegment => 'Evening';

  @override
  String get genderLabel => 'Sex';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderNone => 'Not specified';

  @override
  String energyTargetLabel(Object kcal) {
    return 'Target: $kcal kcal';
  }
}
