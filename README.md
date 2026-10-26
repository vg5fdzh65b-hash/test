# Closer – A Daily Journey with God

**Mission:** Helping people grow closer to God, one day at a time.

Closer ist ein nativer täglicher geistlicher Begleiter für iPhone, iPad und Apple Watch. Das SwiftUI-MVP wird auf Grundlage der Produktdefinition aus Sprint 0 entwickelt.

## Plattformen

### Erste Version

- iPhone
- iPad
- Apple Watch (Tagesimpuls, Gebetsmoment und lokale iPhone-Synchronisierung)

### Später

- macOS
- Android

## Dokumentation

- [Sprint 0: Produktdefinition](docs/product-definition.md)
- [MVP-PRD](docs/mvp-prd.md)
- [Offene Produktentscheidungen](docs/open-decisions.md)
- [Roadmap](docs/roadmap.md)
- [App-Store-Metadaten](docs/app-store-metadata.md)
- [Release-Checkliste](docs/release-checklist.md)
- [App-Review- und Privacy-Antworten](docs/app-review-submission.md)
- [Datenschutzentwurf](docs/privacy-policy.md)
- [Monetarisierung und verantwortbare Motivation](docs/monetization-and-gamification.md)
- [Aktualität, Social Discovery und Feedback](docs/relevance-and-social.md)
- [Support- und Datenschutz-Website](site/README.md)

## Status

Version 1.1: werktags eine eigene Journey zum Psalm des Tages (34 Psalmen), Psalm-Widget für Home- und Sperrbildschirm, Vorlesen mit Gerätestimme, Stille mit Atemgebet, Wochenleiste, Tage-mit-Gott-Kalender, Siri-Kurzbefehle und vollständiger Dunkelmodus. Dazu Onboarding, sieben zum Kirchenjahr passende Journey-Varianten für Sonntage, saisonalem Psalm des Tages, lokaler Psalm-Sammlung und Share-Sheet, deutscher und englischer Lokalisierung, lokaler Reflexion, textfreier Gebetsfokus-Liste, sanften Fortschritts-Insights, optionalem Catholic Mode, Rückblick, Datenlöschung und einer begleitenden watchOS-App. Die Watch zeigt den Tagesimpuls und Psalm, synchronisiert abgeschlossene Gebetsmomente; private Reflexionen und Gebetsfokusse verlassen das iPhone nicht.

## Lokale Entwicklung

1. `Closer.xcodeproj` mit Xcode öffnen.
2. Im Target `Closer` ein Apple Development Team und eine eigene Bundle-ID auswählen.
3. Einen iPhone- oder iPad-Simulator auswählen und die App starten.

Für die Watch-App das Scheme `Closer Watch App` und einen watchOS-Simulator auswählen. Das iPhone-Scheme bettet die Watch-App und die Widget-Erweiterung `CloserWidgets` automatisch ein.

Wichtig: Liegt das Repository in einem iCloud-Drive-Ordner (z. B. `Documents`), kann `xcodebuild` beim Laden hängen bleiben. Dann das Projekt in einen lokalen Ordner spiegeln und dort bauen.

Voraussetzung ist eine vollständige Xcode-Installation. Die alleinstehenden Apple Command Line Tools reichen für iOS-Simulator- und Archiv-Builds nicht aus.

Mit vollständigem Xcode lässt sich die XCTest-Suite über `swift test` prüfen. Ohne Xcode kann der frameworkfreie Core-Check direkt mit `swiftc` aus den Dateien unter `CloserApp/Models`, `CloserApp/Data`, `CloserApp/Services` und `Checks/CoreVerification.swift` gebaut werden.

Ein entsperrtes, verbundenes iPhone lässt sich mit `scripts/install_on_device.sh` automatisch erkennen, provisionieren, signieren, installieren und starten. Beim ersten Start muss das Apple-Development-Profil einmalig unter **Einstellungen > Allgemein > VPN & Geräteverwaltung** als vertrauenswürdig bestätigt werden. Der Geräte-Build liegt bewusst außerhalb von `Documents`, damit FileProvider-Metadaten die Codesignatur nicht beschädigen.

Vor Archivierung oder TestFlight-Upload prüft `scripts/app_store_preflight.sh` Xcode, Bundle-ID, Team, Signierungsidentität, Version, Screenshots, Lokalisierungen und Privacy Manifest.

Sobald der Preflight grün ist, erstellt `scripts/archive_and_upload.sh` ein signiertes Release-Archiv und lädt es über Xcode zu App Store Connect hoch.
