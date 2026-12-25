# Data-Safety-Formular – Punkt für Punkt (DE)

Basiert auf tatsächlichem Code (`AndroidManifest.xml`, `lib/`). Stand: 25.12.2026.

## Health-Connect-Kontext (vorab)

- App liest/schreibt Gesundheitsdaten über Health Connect → im Formular: Kategorie **„Gesundheit & Fitness“ → „Ja“** für lesen/schreiben.
- Google-Policy: Gesundheitsdaten dürfen **nicht weitergegeben/verkauft** werden, nur für den von Nutzern-initiierten App-Zweck (Declared Use). Diese App tut das nicht (siehe unten).

## 1. Datentypen – Erfassung (Collect) & Modus

Pro Datentyp im Formular angeben: *Collect / not collect*, *Required / Optional*, ob Weitergabe.

| Datentyp (Play-Kategorie) | Health-Connect-Feld | Erfasst? | Obligatorisch? | Weitergabe? | Anmerkung |
|---|---|---|---|---|---|
| Gesundheit & Fitness → Ruhepuls/Herzfrequenz | `READ_RESTING_HEART_RATE`, `READ_HEART_RATE` | Ja (lesen) | Nein (optional per HC-Freigabe) | Nein | Nur lokal, KI-Prompt nutzt aggregierte Werte |
| Gesundheit & Fitness → Schritte/aktive Kalorien | `READ_STEPS`, `READ_ACTIVE_CALORIES_BURNED`, `READ_TOTAL_CALORIES_BURNED` | Ja | Nein | Nein | |
| Gesundheit & Fitness → Schlaf | `READ_SLEEP` + `WRITE_SLEEP` | Ja (lesen u. **schreiben**) | Nein | Nein | Schreiben: Samsung-Import |
| Gesundheit & Fitness → Blutdruck | `READ_BLOOD_PRESSURE` + `WRITE_BLOOD_PRESSURE` | Ja | Nein | Nein | |
| Gesundheit & Fitness → HRV | `READ_/WRITE_HEART_RATE_VARIABILITY` | Ja | Nein | Nein | |
| Körpermaße: Gewicht | `READ_WEIGHT` | Ja | Nein | Nein | KI-Insights nutzen Gewicht/Größe/BMI |
| Körpermaße: Größe | `READ_HEIGHT` | Ja | Nein | Nein | dito |
| Ernährung | `READ_/WRITE_NUTRITION` | Ja | Nein | Nein | |
| Flüssigkeitsaufnahme | `READ_/WRITE_HYDRATION` | Ja | Nein | Nein | |
| Grundumsatz | `READ_BASAL_METABOLIC_RATE` | Ja | Nein | Nein | |
| Gesundheitsverlauf > 30 Tage | `READ_HEALTH_DATA_HISTORY` | Ja | Nein | Nein | Erlaubnis nur, wenn HC-Version es verlangt |
| Fotos (Food-Scanner) | – | Ja (nur bei Nutzung, optional) | Nein | **Ja – nur an vom Nutzer konfigurierten KI-Endpoint** | Im Formular: „Fotos & Videos“ → Collect: Ja, Optional, Weitergabe an Drittanbieter-Endpoint (Nutzerkonfiguration), Zweck: App-Funktionalität |
| Nachrichten/Logs/Diagnosedaten | keine SDKs | Nein | – | – | Kein Analytics/Crashlytics im Projekt |
| Name, E-Mail, Telefon, Adresse | – | **Nein** | – | – | App erfasst keine identifiers |
| Standort | keine Berechtigung | Nein | – | – | |
| Browser-/App-Interaktionen, Käufe | keine | Nein | – | – | |
| Gesundheitsinfo (allg.) | diverse s. o. | Ja | Nein | Nein | |

## 2. „Data gets shared?“ (Weitergabe)

- **Health-Daten: Nein** – keine Weitergabe an Dritte durch App/Anbieter; nur lokal bzw. via Health Connect auf dem Gerät.
- **KI-Funktionen:** Daten gehen an den **vom Nutzer selbst eingetragenen** Endpoint. Im Formular als „Third-party sharing“ mit Zweck **„App-Funktionalität“** und Explicit vermerken „Nutzer konfiguriert den Empfänger; keine Weitergabe durch den Anbieter“ deklarieren (oder Daten als „collect: ja, shared: ja → App functionality“).
- **Verkauf/Advertising:** klar **Nein**.

## 3. Löschungsmöglichkeit (Deletion request)

Im Formular „Can users request data deletion?“:
- Serverseitige Daten existieren nicht → Frage faktisch entfallen. Trotzdem konfigurieren: App-Daten lokal löschbar per **Deinstallation**; HC-Zugriff per HC-Einstellungen widerrufbar.
- Falls Console eine Deletion-URL verlangt: `HOSTING_URL` (Datenschutzerklärung, Abschnitt „Löschung“) als Nachweis; alternativ E-Mail `KONTACT_EMAIL`.

## 4. Verschlüsselung & Datensparsamkeit

- „Is data encrypted in transit?“ → **Ja** (HTTPS zum KI-Endpoint).
- „Encrypted at rest?“ → lokal, Android-Keystore für API-Key; HC-Daten unterliegen HC-Verschlüsselung.
- Zusicherungen: keine Gesundheitsdaten für Werbung/Werbeprofilierung, kein Verkauf, kein Mining.

## 5. Declared Use / Health-Connect-Richtlinien-Checkliste

- [x] Zweck: persönliche Gesundheits-Visualisierung & KI-Analyse im Auftrag des Nutzers (Declared Use: „Health information & fitness“ – permitted)
- [x] Keine Weitergabe/Verkauf an Dritte durch Anbieter
- [x] Keine Werbung, kein Profiling für Werbung
- [x] Rationale-Dialoge im Code vorhanden (`ACTION_SHOW_PERMISSIONS_RATIONALE`-Intent)
- [x] Datenschutz-URL in Console verknüpft (siehe `datenschutz.md`)

> Hinweis: Google kann Health-Connect-Apps manuell prüfen (Permissions-Usage-Review). Die Vollbeschreibung und Datenschutzerklärung müssen HC-Lesen/Schreiben sowie den eigenen KI-Endpoint transparent machen.