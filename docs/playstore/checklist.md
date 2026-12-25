# Play-Console-Checkliste – restliche Schritte

App: VITrends AI · `de.health.vitrends_ai` · Version 1.0.0 (1) · Android min 26 (Android 8+), nur Android.

## 1. Screenshots (Store-Listing)

Pflicht pro Auflöseskala (mindestens 2, empfohlen 4–8):

| Gerät | Größe | Anzahl | Inhalt |
|---|---|---|---|
| Phone | 1080×1920 oder 1080×2400 (9:16–19.5:9) | 2–8 | Dashboard, Schlaf-/HRV-Details, Food-Scanner, Macro-Chart |
| 7" Tablet | 1280×800 o. ä. | 1+ (optional) | Dashboard landscape |
| 10" Tablet | 1920×1200 | optional | Dashboard |

- Vorhandene Rohdateien: `docs/screenshots/dashboard.png`, `docs/screenshots/sleep_details.png`. **Food-Scanner-Screenshot fehlt** (README-TODO).
- Format: PNG oder JPEG, max. 8 MB/Stück; keine Placeholder-Rahmen/Text überfüllt — Text-/Marketing-Overlays erlaubt, aber keine Health-Claims.
- Feature-Grafik: 1024×500 PNG (Pflicht). App-Icon: 512×512.
- DE **und** EN Store-Listing separat pflegen (App ist zweisprachig).

## 2. Content-Rating (IARC)

Console → App-Content → Content-Rating → Fragebogen:
- Erwartete Antwort: **Keine** Gewalt/Sex/Drogen/Glücksspiel/Profanität → Likely Rating **„Everyone / Ab 0“** (in DE: „Ohne Altersbeschränkung“).
- Gesundheitsdaten sind **kein** Rating-Kriterium, aber: keine medizinischen Ratschläge/Diagnosen bewerben (Health-Claims-Policy) → im Listing neutral halten (ist bereits der Fall: Disclaimer enthalten).

## 3. App-Zugriffs-Berechtigungen & Health-App-Declaration

- **Health-Connect-Permissions** werden bei Runtime abgefragt (bereits im Code). Console fragt nach Rechtfertigung für jede Health-Permission → kurze DE-Rechtfertigung aus `data-safety.md`-Tabellen verwenden.
- **Health App Declaration / Health Services Check:** In der Console unter „App-Content“ muss deklariert werden, dass die App Gesundheitsdaten über Health Connect nutzt (Kategorie „Gesundheit & Fitness“). Google prüft Permissions-Nutzung manuell; keine Nutzung für Werbung/Verkauf bestätigen.
- `MANAGE_EXTERNAL_STORAGE`: Google kann Nachweis verlangen → im Formular/Notizen angeben: „Nur für lokalem Samsung-Health-Export-Import aus Downloads-Ordner, keine Cloud-Übertragung.“ Falls Play das als missbräuchlich flaggt, ggf. alternatives Vorgehen (SAF/Open-Document-Picker) prüfen — aktuelle Lösung nutzt Allzugriff.

## 4. Ziel-Beta / Closed Testing

- Neue Apps brauchen **geschlossenes Testing**: mindestens 12 Tester (Opt-in) für ~14 Tage (Anforderungen können variieren).
- Empfohlen: Google-Gruppe oder E-Mail-Liste; Tester-Link pro Track.
- Vor Beta: Release-AAB (`flutter build appbundle`) auf Play-Upload, internen Track füllen, Smoke-Test auf echtem Gerät mit Health Connect (Permissions-Rationale-Fluss prüfen).

## 5. Store-Listing / Grunddaten

- [ ] Titel ≤30, Kurzbeschreibung ≤80, Vollbeschreibung (siehe `listing-de.md`)
- [ ] Kategorie: **Gesundheit & Fitness**
- [ ] Kontakt-E-Mail + Datenschutzerklärung-URL (siehe `datenschutz.md`, Platzhalter `HOSTING_URL`/`KONTACT_EMAIL` ersetzen und Seite live stellen)
- [ ] Data-Safety-Formular (siehe `data-safety.md`)
- [ ] Werbung: „Keine Werbung“
- [ ] App-Zugriff: keine Sonderzugriffe außer Health (und Storage wie oben)
- [ ] Datenschutz-Fragen (Data Safety) **und** Datenschutzerklärung-URL sind konsistent (Google gleicht ab)

## 6. Vor Release

- [ ] `flutter build appbundle --release` erfolgreich, Signing-Upload-Key konfiguriert
- [ ] Version/Build-Code hochgezählt bei Änderungen
- [ ] Privacy-Policy-URL per Browser erreichbar (kein Login)
- [ ] Test auf Gerät: HC-Erstanmeldung, Food-Scan, Samsung-Import