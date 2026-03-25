# ViTrends AI

ViTrends AI is an intelligent, AI-powered dashboard for health, fitness, and nutrition. The app consolidates health data (e.g. from Health Connect or via local Samsung Health export), performs smart analyses, and dynamically calculates target values for nutrition, activity, and exercise.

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

### 🧪 Micronutrient Tracking
* Tracks **Magnesium** (and other micronutrients) via the food scan AI and manual logging.
* Displays a **30-day Magnesium chart** with a dynamic daily target on the nutrition detail page.
* The AI dynamically adjusts the magnesium target based on workout intensity (e.g. +50–100 mg after a high-intensity session detected via Health Connect).

### 🤖 AI Analysis & Food Scanner
* **Macro Insights**: Automated evaluation of the 30-day macro history using generative AI. The app identifies patterns (e.g. the relationship between carbohydrate/fat distribution and resting heart rate).
* **Food Scanner**: Simply photograph a meal and let the AI analyse it (break it down into macros, including micronutrients like magnesium).

### 💤 Sleep & HRV

#### HRV Chart (30-day view)
The sleep detail page shows a **30-day HRV trend chart** (RMSSD, in milliseconds). A reference line at 50 ms provides orientation for healthy recovery. The chart shows:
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
A dedicated importer automatically scans the device's `Downloads` folder for the latest *Samsung Health ZIP export* to import data (blood pressure, HRV) locally, offline, and securely — entirely on-device. Triggered via **Settings → Import Samsung Health Data**.

### 🌍 Bilingual Support
The app fully supports **German and English** (standard Flutter localisation via `flutter_localizations`), from the dashboard through all interactive detail screens.

## Setup & Localisation
* To add or extend languages, edit `app_de.arb` or `app_en.arb` in `lib/l10n`.
* Then run `flutter gen-l10n`.

---

*ViTrends AI – Vibe Coding for Health & Longevity.*
