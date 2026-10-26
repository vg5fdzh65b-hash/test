# Release-Checkliste

## Technisch

Preflight ausführen: `scripts/app_store_preflight.sh`

Nach grünem Preflight archivieren und hochladen: `scripts/archive_and_upload.sh`

- [x] iPhone- und iPad-Target
- [x] Apple-Watch-Target mit eingebettetem Companion-Build
- [x] watchOS-Simulator-Build und App-Start
- [x] iPhone-/Watch-Synchronisierung mit gekoppelten Simulatoren
- [ ] Synchronisierung auf physischer Apple Watch testen
- [x] iOS-Simulator-Build
- [x] Release-Archiv ohne Signatur
- [x] App-Icon 1024 × 1024, ohne Alpha
- [x] Privacy Manifest
- [x] Deutsch und Englisch
- [x] lokale Unit-Tests
- [x] Dynamic-Type-Test bis zur größten Bedienungshilfe-Schrift im Simulator
- [x] VoiceOver-Beschriftungen für Fortschritt und dekorative Bilder geprüft
- [x] signierter Build, Installation und App-Start auf physischem iPhone
- [ ] manueller UI-Durchlauf auf physischem iPhone
- [ ] Build und UI-Test auf physischem iPad
- [x] finale Bundle-ID
- [x] Apple Development Team
- [x] automatische App-Store-Signierung und Provisioning beim Export
- [x] signiertes App-Store-Paket
- [x] App-Store-Upload-Validierung
- [x] TestFlight-Upload (Build 0.1.0 (1), bereit zur Übermittlung)
- [x] Watch-TestFlight-Upload (Build 0.1.0 (2), bereit zur Übermittlung)
- [x] Psalm-des-Tages-TestFlight-Upload (Build 0.1.0 (3), bereit zur Übermittlung)
- [x] Psalm-Favoriten-TestFlight-Upload (Build 0.1.0 (4), bereit zur Übermittlung)
- [x] Support-/Datenschutz-Website gebaut, getestet und öffentlich bereitgestellt

## Inhalte und Recht

- [x] gemeinfreie Bibeltexte mit dokumentierten Quellen
- [x] Psalm-des-Tages-Auswahl, Lesejahrzyklen und Hochfeste automatisiert getestet
- [ ] theologische/redaktionelle Freigabe aller Journeys
- [x] öffentliche Support-URL
- [x] öffentliche Datenschutz-URL
- [x] Website-Zugriff öffentlich freigegeben
- [ ] Anbieterkennzeichnung/Impressum prüfen
- [ ] App-Store-Datenschutzangaben mit Manifest abgleichen
- [ ] externe Explore-Links und Altersfreigabe vor Review erneut prüfen
- [x] Altersfreigabe-Antworten vorbereitet
- [ ] Altersfreigabe in App Store Connect bestätigen

## Store-Auftritt

- [x] Metadatenentwurf Deutsch und Englisch
- [x] finale Screenshots iPhone Deutsch/Englisch (6,9″, 1320 × 2868, ohne Alpha)
- [x] finale Screenshots iPad Deutsch/Englisch (13″, 2064 × 2752, ohne Alpha)
- [ ] App Preview optional
- [x] Review Notes vorbereitet
- [ ] Preis und Länderfreigabe
- [ ] In-App-Käufe erst nach StoreKit- und Review-Konfiguration

## Release 1.1.0 (Build 12)

- [x] Werktags-Journeys zum Psalm des Tages, 16 weitere Psalmen, Quellen geprüft
- [x] Psalm-Widget (Home- und Sperrbildschirm), Vorlesen, Stille/Atemgebet, Wochenleiste, Tage-mit-Gott-Kalender
- [x] App Shortcuts (Siri, Kurzbefehle) und `closer://`-Links
- [x] Dunkelmodus für alle Markenfarben
- [x] 47 Core-Tests grün, Simulator-Durchlauf iPhone (DE/EN, hell/dunkel) und iPad
- [x] Screenshots: je 5 pro Gerät und Sprache (roh unter `store/screenshots`, mit Überschrift unter `store/screenshots-framed`)
- [x] Mehrstufiges Review vor Einreichung: 18 bestätigte Befunde behoben (u. a. Journey nach Mitternacht, Watch-Tag in UTC, Kontrast, Plural, Mehrfenster-Tabs); Build 11 durch Build 12 ersetzt
- [x] Build 1.1.0 (11) hochgeladen (ersetzt, nicht einreichen)
- [ ] Widget auf physischem iPhone hinzufügen und Mitternachtswechsel prüfen
- [ ] Vorlesen auf physischem Gerät mit Stummschalter prüfen
- [x] Untertitel, Schlüsselwörter, Werbetext und Neuerungen in App Store Connect eintragen (Englisch und neue deutsche Lokalisierung)
- [x] Screenshots hochgeladen: iPhone 6,3″ (Pflicht) und 6,9″, iPad 13″, je Englisch und Deutsch; alte 1.0-Bilder entfernt
- [x] Version 1.1.0 (12) am 26.10.2026 zur Prüfung eingereicht; Veröffentlichung automatisch nach Freigabe
- [x] Neues Archiv mit Version 1.1.0 (12) erzeugen und hochladen (26.10.2026)
- [ ] Archiv und Upload auf einer stabilen macOS-Version ausführen (nicht auf der aktuellen Vorabversion).
- [ ] App Store Connect: Downloads, Produktseitenaufrufe, Conversion und Retention für die YouTube-Kampagne prüfen.
- [x] Bewertungsimpuls erst nach mindestens drei Journeys und positivem Feedback eingebaut.
