# ViTrends AI

ViTrends AI is an intelligent, AI-powered dashboard for health, fitness, and nutrition. The app consolidates health data (e.g. from Health Connect or via local Samsung Health export), performs smart analyses, and dynamically calculates target values for nutrition, activity, and exercise.

> **Platform:** Android only (minSdk 26 / Android 8+). All health data is read and written via [Health Connect](https://developer.android.com/health-connect), which is not available on other platforms. The iOS/macOS/web folders only contain platform scaffolding.

## Screenshots

<!-- TODO: capture and add a food scanner screenshot below, e.g. docs/screenshots/food_scan.png -->
![Dashboard](docs/screenshots/dashboard.png)

## Features

### 📊 Health Dashboard
* **Personalized tiles**: Visualisation of resting heart rate, activity (steps), sleep, nutrition (kcal & macros), hydration, and body weight.
* **Smart charts**: Detailed views per category, such as a stacked area chart for macronutrients (carbohydrates, proteins, fats) or resting heart rate correlations.

### 🍏 Dynamic Nutrition Targets (Energy Target)
Instead of a static calorie goal, the app dynamically calculates the actual **daily energy requirement**:
* **Basal Metabolic Rate (BMR)**, read from Health Connect.
* **Activity energy**, either from the configured *activity level* or directly from tracked sports activities of the day.
* **Thermic Effect of Food (TEF)**: A 10% surcharge for digestion.
* **Protein ideal line**: Dynamic daily minimum based on body weight and physical activity.

### 🍏 Favorites Backup (Export / Import)
* Favorites (incl. photos) can be exported as a single JSON file – on Android straight into the **Downloads/ViTrends** folder – and imported again after a reinstall or app switch.
* Import skips dishes that already exist (deduplication by name), so importing the same backup twice is safe.

### 🧭 App Sections
The dashboard is the **Start** tab of a bottom navigation with **Food / Cardio / Sleep** sections (Cardio/Sleep in progress). Settings stay in the top-right corner.

#### 🍽️ Food Section
* **Nutrition tile**: daily intake with 14-day trend and the calculated daily target (Mifflin-St Jeor from profile + live weight × activity factor; measured active energy from Health Connect as a boost).
* **Eaten meals list**: meals saved to Health Connect by the scanner, grouped by day (Today/Yesterday/date) and time segment (evening → midday → morning, newest first, empty segments hidden). Entries can be deleted (with confirmation); kJ values from third-party sources are normalized to kcal automatically.
* **Gender field** in settings (Male/Female) feeds the calorie calculation; scan results (meal name) are localized to the app language.

### 🧪 Micronutrient Tracking
* Tracks **Magnesium** (and other micronutrients) via the food scan AI and manual logging.
* Displays a **30-day Magnesium chart** with a dynamic daily target on the nutrition detail page.
* The AI dynamically adjusts the magnesium target based on workout intensity (e.g. +50–100 mg after a high-intensity session detected via Health Connect).

### 🤖 AI Analysis & Food Scanner
* **Macro Insights**: Automated evaluation of the 30-day macro history using generative AI. The app identifies patterns (e.g. the relationship between carbohydrate/fat distribution and resting heart rate).
* **Food Scanner**: Simply photograph a meal and let the AI analyse it (break it down into macros, including micronutrients like magnesium).
* **Bring your own endpoint**: The AI features talk to any OpenAI-compatible `chat/completions` API (e.g. OpenAI, OpenRouter, or a local server). Configure base URL, model, and API key in the app settings — the key is stored in secure storage on the device.

### 💤 Sleep & HRV

#### HRV Chart (30-day view)
The sleep detail page shows a **30-day HRV trend chart** (RMSSD, in milliseconds). Reference lines show your **personal baseline** and an **age-based reference value** for orientation. The chart shows:
* **Current** – most recent nightly HRV value
* **Ø 30 days** – 30-day average
* **Maximum** – best value in the period

#### Samsung Health HRV Import
A built-in importer reads HRV data directly from a Samsung Health export archive and writes it to Health Connect — fully offline and on-device.

**Data source:**
* Master file: `com.samsung.health.hrv.{timestamp}.csv` — one row per hourly measurement window
* JSON files: `jsons/com.samsung.health.hrv/{first_char}/{uuid}.binning_data.json` — 30-second RMSSD/SDNN readings

**Algorithm:**

1. **Sleep session correlation**: The importer fetches sleep sessions from Health Connect and finds all HRV hourly bins that overlap with each sleep window.
2. **Raw data collection**: All 30-second RMSSD readings within the sleep window are collected into a single list.
3. **Outlier filter**: Readings that deviate more than **2 standard deviations from the nightly median** are removed.
4. **RMS formula** — the nightly HRV is calculated as the *quadratic mean* of the filtered values:

$$RMSSD_{night} = \sqrt{\frac{1}{n} \sum_{i=1}^{n} RMSSD_i^2}$$

5. **Deduplication**: Already-imported dates are stored in `SharedPreferences` (`samsung_hrv_imported_dates`) and skipped on subsequent runs.
6. The result is written to Health Connect as `HEART_RATE_VARIABILITY_RMSSD` with the **sleep-end timestamp**.

> **Required Android permissions** (declared in `AndroidManifest.xml`):
> `READ_HEART_RATE_VARIABILITY`, `WRITE_HEART_RATE_VARIABILITY`

### 📥 Samsung Health Import (General)
A dedicated importer automatically scans the device's `Downloads` folder for the latest *Samsung Health ZIP export* to import data (sleep with stages, blood pressure, HRV) locally, offline, and securely — entirely on-device. Triggered via **Settings → Import Samsung Health Data**.

### 🌍 Bilingual Support
The app fully supports **German and English** (standard Flutter localisation via `flutter_localizations`), from the dashboard through all interactive detail screens.

## Architecture

The app follows a layered architecture with Riverpod for state management:

```
lib/
├── core/          # Services (AI, Health Connect, Samsung import), providers, theme, router
├── data/          # Datasources & models (local Health DB via sqflite, trend analysis)
├── domain/        # Entities, repositories, use cases
└── presentation/  # Pages & widgets (UI)
```

Key building blocks: **Riverpod** (state), **go_router** (navigation), **sqflite** (local food database), **health** (Health Connect), **fl_chart** (charts), **freezed/json_serializable** (models, generated via build_runner).

## Setup & Development

Requirements: current stable Flutter (Dart SDK `^3.14.0`), Android toolchain, a device/emulator with Android 8+ and Health Connect installed.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # code gen (freezed, json, riverpod)
flutter run                                                 # generated localisations are created on build
```

Health Connect permissions are requested at runtime; grant the health data permissions in the app on first launch.

Quality checks:

```bash
flutter analyze
flutter test
```

### Localisation
* To add or extend languages, edit `app_de.arb` or `app_en.arb` in `lib/l10n`.
* Generated files in `lib/l10n/` are regenerated automatically on build (`generate: true`); `flutter gen-l10n` works too.

## Privacy & Data

* All health data stays **on the device** (Health Connect / local sqflite database); the Samsung Health importer works fully offline.
* AI features send the relevant data to the **self-configured API endpoint** in the app settings; API keys are stored in the device's secure storage. No telemetry, no analytics.
