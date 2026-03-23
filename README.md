# ViTrends AI

ViTrends AI ist ein intelligentes, KI-gestütztes Dashboard für Gesundheit, Fitness und Ernährung. Die App bündelt Gesundheitsdaten (z. B. aus Health Connect oder via lokalem Samsung Health Export), führt smarte Analysen durch und berechnet dynamische Zielwerte für Ernährung, Aktivitäten und Sport.

## Features

### 📊 Health Dashboard
* **Personalisierte Kacheln**: Visualisierung von Ruhepuls, Aktivität (Schritte), Schlaf, Ernährung (Kcal & Makros), Wasser und Körpergewicht.
* **Smart Charts**: Detaillierte Ansichten je Kategorie, wie ein gestapeltes Flächendiagramm für Makronährstoffe (Kohlenhydrate, Proteine, Fette) oder Korrelationen beim Ruhepuls.

### 🍏 Dynamische Ernährungsziele (Energy Target)
Anstatt eines statischen Kalorienziels berechnet die App den tatsächlichen **Tagesbedarf an Kcal** dynamisch:
* **Grundumsatz (BMR)**, ausgelesen durch Health Connect.
* **Aktivitätsenergie**, entweder aus dem festgelegten *Aktivitätslevel* oder direkt aus den tatsächlich getrackten, sportlichen Aktivitäten des Tages.
* **Thermic Effect of Food (TEF)**: Ein Aufschlag von 10 % für die Verdauung.
* **Protein-Ideallinie**: Dynamisches Tagesminimum basierend auf Gewicht und Bewegung.

### 🤖 KI-Analysen & Food Scanner
* **Makro-Insights**: Automatisierte Auswertung der Makro-Historie (30-Tage Durchschnitt) mittels generativer KI. Die App sucht nach Erkenntnissen (z. B. Zusammenhang zwischen Verteilung von Kohlenhydraten/Fetten und der Ruheherzfrequenz).
* **Food Scanner**: Mahlzeiten einfach abfotografieren und von der KI analysieren (bzw. auf Makros aufschlüsseln) lassen.

### 📥 Lokaler Samsung Health Import
Ein speziell entwickelter Importer, der automatisch den 'Downloads'-Ordner des Geräts nach dem neuesten *Samsung Health ZIP-Export* durchsucht, um fehlende Blutdruck-Daten oder weitere Werte lokal, offline und sicher direkt auf dem Gerät auszuwerten.

### 🌍 Zweisprachigkeit
Die Anwendung unterstützt vollständig Deutsch und Englisch (Standard Flutter Lokalisierung `flutter_localizations`), beginnend vom Dashboard bis in alle interaktiven Detailscreens.

## Setup & Lokalisierung
* Um neue Sprachen zu erweitern, können die `app_de.arb` oder `app_en.arb` Dateien in `lib/l10n` angepasst werden. 
* Danach `flutter gen-l10n` ausführen.

---

*ViTrends AI – Vibe Coding for Health & Longevity.*
