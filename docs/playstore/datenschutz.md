# Datenschutzerklärung – VITrends AI

> Platzhalter ersetzen: `DEVELOPER_NAME` (Anbieter/Firma oder Name), `KONTACT_EMAIL` (Kontakt-Mail), `HOSTING_URL` (URL dieser Erklärung, z. B. `https://<domain>/datenschutz.html`).
> Veröffentlichen (z. B. GitHub Pages) und die URL in der Play Console unter „App-Content → Datenschutzerklärung“ eintragen.

---

## Datenschutzerklärung der App „VITrends AI“

Stand: 25. Dezember 2026

### 1. Verantwortlicher

Verantwortlich für die Datenverarbeitung im Sinne der DSGVO:

DEVELOPER_NAME
Kontakt: KONTACT_EMAIL

### 2. Überblick

VITrends AI ist eine Android-App zur Visualisierung und KI-gestützten Analyse von Gesundheitsdaten (Schlaf, HRV, Puls, Schritte, Ernährung, Blutdruck, Gewicht u. a.). Grundprinzip: **Gesundheitsdaten bleiben auf dem Gerät.** Die App enthält keine Werbung, keine Analyse- oder Tracking-SDKs und überträgt Gesundheitsdaten nur dann, wenn du KI-Funktionen aktiv nutzt – und zwar ausschließlich an den API-Endpoint, den **du selbst** in den App-Einstellungen konfigurierst.

### 3. Welche Daten verarbeitet werden

**3.1 Gesundheitsdaten aus Health Connect (nur lokal auf deinem Gerät)**

Die App liest und schreibt über Android Health Connect u. a.: Herzfrequenz / Ruhepuls, Schritte, Schlaf (inkl. Phasen), Blutdruck, HRV (RMSSD), Höhe, Gewicht, Ernährung (Makro-/Mikronährstoffe), Kalorien, Grundumsatz, Trinkmenge. Zugriff erfolgt nur nach erteilter Freigabe in Health Connect; du kannst die Berechtigungen jederzeit dort widerrufen.

**3.2 Lokale Speicherung (nur auf deinem Gerät)**

- Lokale Datenbank (sqflite) für Mahlzeiten, Favoriten und Import-Daten
- Einstellungen und Import-Marker (SharedPreferences)
- API-Key für den KI-Endpoint: sicherer Gerätespeicher (Android Keystore)

Diese Daten verlassen dein Gerät nicht und werden beim Deinstallieren der App entfernt.

**3.3 Daten bei Nutzung der KI-Funktionen**

Wenn du „Macro-Insights“ oder den Food-Scanner nutzt, werden die dafür erforderlichen Inhalte (z. B. aggregierte Ernährungswerte, Gewichts-/Größenwerte zur Zielberechnung, das Food-Foto) per HTTPS an den von dir konfigurierten OpenAI-kompatiblen API-Endpoint übertragen. Empfänger und Datenschutzerklärung dieses Endpunkts liegen in **deiner** Verantwortung (z. B. OpenAI, OpenRouter oder ein lokal betriebener Server). Nutze für sensible Daten idealerweise einen lokalen Endpoint.

**3.4 Samsung-Health-Import**

Der Import liest Exportdateien (ZIP/CSV/JSON) aus deinem Downloads-Ordner und verarbeitet sie vollständig offline auf dem Gerät. Es findet keine Übertragung statt.

### 4. Berechtigungen

- **Health-Connect-Berechtigungen:** Laufzeit-Freigabe; Zweck s. o.
- **Internet / Netzwerkstatus:** Nur für KI-Requests an deinen Endpoint.
- **Interner Speicher (Allzugriff):** Nur für den Samsung-Health-Import aus dem Downloads-Ordner.

### 5. Weitergabe von Daten

Eine Weitergabe an Dritte durch die App oder den Anbieter findet **nicht** statt. Gesundheitsdaten werden nicht verkauft, nicht zu Werbung genutzt und nicht an uns übermittelt. Eine Übertragung an einen KI-Dienstanbieter erfolgt nur, wenn du es initiiert hast (siehe 3.3) – dann gelten die Bedingungen des jeweiligen Anbieters.

### 6. Speicherdauer & Löschung

Alle App-Daten liegen lokal auf deinem Gerät. Löschung: Deinstallation der App oder Entzug der Health-Connect-Berechtigungen. Es besteht keine serverseitige Speicherung durch den Anbieter.

### 7. Deine Rechte (DSGVO)

Auskunft (Art. 15), Berichtigung (16), Löschung (17), Einschränkung (18), Datenübertragbarkeit (20), Widerspruch (21) sowie Beschwerderecht bei einer Aufsichtsbehörde (Art. 77). Da der Anbieter keine personenbezogenen Daten auf Servern hält, beziehen sich diese Rechte praktisch nur auf die lokal gespeicherten bzw. über deinen eigenen KI-Endpoint laufenden Verarbeitungen.

### 8. Kinder

Die App richtet sich nicht an Kinder unter 13 Jahren (bzw. nach lokalem Alter).

### 9. Sicherheit

API-Keys werden im Android-Keystore-geschützten Gerätespeicher abgelegt; KI-Kommunikation erfolgt per HTTPS/TLS.

### 10. Änderungen

Wir können diese Erklärung anpassen; die aktuelle Version steht unter HOSTING_URL.

---

## Pflichtangaben für die Play Console (obligatorische URLs-Sektion)

In der Play Console unter **App-Content → App-Content/Datenschutz** und **Store-Listing** werden folgende URLs zwingend benötigt:

| Feld | URL / Wert |
|---|---|
| Datenschutzerklärung (Privacy Policy URL) | `HOSTING_URL` (z. B. `https://<domain>/datenschutz.html`) |
| Kontakt-E-Mail (Support/Provider) | `KONTACT_EMAIL` |
| Website (optional) | `HOSTING_URL` bzw. Projektseite |
| Datenschutzformular (Data Safety) | siehe `data-safety.md` |

> Die Datenschutzerklärung muss **direkt abrufbar** (HTML, kein Login, keine Weiterleitung auf Impressum-Seite) sein und den Health-Connect-/KI-Datenfluss wie oben beschrieben korrekt abbilden.