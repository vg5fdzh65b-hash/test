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
- [x] Support-/Datenschutz-Website gebaut, getestet und privat bereitgestellt

## Inhalte und Recht

- [x] gemeinfreie Bibeltexte mit dokumentierten Quellen
- [x] Psalm-des-Tages-Auswahl, Lesejahrzyklen und Hochfeste automatisiert getestet
- [ ] theologische/redaktionelle Freigabe aller Journeys
- [ ] öffentliche Support-URL
- [ ] öffentliche Datenschutz-URL
- [ ] Website-Zugriff nach ausdrücklicher Freigabe auf öffentlich stellen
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
