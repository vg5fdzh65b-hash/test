# MVP-PRD – Closer

Status: Arbeitsentwurf für Sprint 0  
Entscheidungsstand: Die folgenden Festlegungen sind Produkthypothesen und müssen vor Implementierungsbeginn bestätigt werden.

## 1. Problem

Viele Christen möchten regelmäßig Zeit mit Gott verbringen, scheitern aber an Zeitdruck, fehlender Struktur oder der Frage, womit sie beginnen sollen. Bestehende Angebote können inhaltlich überladen, konfessionell eng oder auf Leistung und Serien ausgerichtet wirken. Closer soll eine ruhige tägliche Praxis ermöglichen, die in wenige Minuten passt und Nutzer nicht unter Druck setzt.

## 2. Ziele des MVP

- Neue Nutzer verstehen den Nutzen und beginnen ihre erste Journey innerhalb von zwei Minuten.
- Eine vollständige tägliche Journey ist in fünf bis zehn Minuten möglich.
- Nutzer können ihre Praxis ohne Konto beginnen und ihre privaten Reflexionen lokal behalten.
- Die App unterstützt Beständigkeit durch behutsame Erinnerungen, nicht durch Schuld oder Verlustangst.
- Das Nutzungserlebnis funktioniert vollständig auf iPhone und iPad.

## 3. Nicht-Ziele des MVP

- Kein soziales Netzwerk, keine öffentlichen Profile und keine Gruppen.
- Keine KI-generierte geistliche oder seelsorgerische Beratung.
- Kein vollständiges Bibelstudienwerkzeug und keine Bibelsuche.
- Keine Apple-Watch-, macOS- oder Android-App im ersten Release.
- Keine komplexe Cloud-Plattform; Synchronisierung wird erst nach Klärung von Datenschutz und Nutzerbedarf umgesetzt.
- Keine konfessionellen Debatten oder Bewertung persönlicher Glaubenspraxis.

## 4. Tägliches Kernritual

Arbeitshypothese: Eine Journey dauert fünf bis zehn Minuten und hat sechs ruhige Schritte.

1. **Ankommen** – kurzer Moment der Stille und bewusste Ausrichtung.
2. **Wort** – eine ausgewählte Bibelstelle lesen.
3. **Impuls** – einen kurzen, redaktionell geprüften Gedanken lesen.
4. **Reflexion** – über eine konkrete Frage nachdenken; Schreiben ist optional.
5. **Gebet** – ein vorgeschlagenes Gebet lesen oder frei beten.
6. **Mitnehmen** – einen kleinen Gedanken oder eine Handlung für den Tag wählen.

Eine Journey gilt nach dem letzten Schritt als abgeschlossen. Nutzer dürfen Schritte überspringen. Es gibt keinen Strafmechanismus für ausgelassene Tage.

## 5. Onboarding

Das Onboarding fragt nur Informationen ab, die unmittelbar einen Nutzen erzeugen:

1. Willkommen und Produktversprechen
2. Gewünschte tägliche Dauer: 5 oder 10 Minuten
3. Bevorzugter Zeitpunkt für eine optionale Erinnerung
4. Christliche Grundausrichtung oder optionaler Catholic Mode
5. Direkter Start der ersten Journey

Ein Konto ist für den Einstieg nicht erforderlich. Jede optionale Datenerhebung wird verständlich erklärt und kann übersprungen werden.

## 6. User Stories

- Als beschäftigter Christ möchte ich eine geführte tägliche Praxis beginnen, damit ich trotz wenig Zeit bewusst Nähe zu Gott suchen kann.
- Als neuer Nutzer möchte ich ohne Registrierung starten, damit ich die App zuerst vertrauensvoll ausprobieren kann.
- Als Nutzer möchte ich einzelne Schritte überspringen, damit sich die Journey meiner aktuellen Situation anpasst.
- Als Nutzer möchte ich eine private Reflexion festhalten, damit ich Gedanken später wieder aufgreifen kann.
- Als Nutzer möchte ich freundlich erinnert werden, damit die Praxis im Alltag nicht untergeht.
- Als katholischer Nutzer möchte ich passende Inhalte aktivieren können, ohne dass die allgemeine App andere christliche Traditionen ausschließt.
- Als suchender Mensch möchte ich Begriffe verständlich erklärt bekommen, damit ich die App ohne theologisches Vorwissen nutzen kann.

## 7. Anforderungen

### P0 – erforderlich

- Eine kuratierte Journey pro Kalendertag mit den sechs definierten Schritten.
- Journey-Player mit Vor, Zurück, Überspringen und Fortsetzen.
- Lesbare Darstellung auf unterstützten iPhone- und iPad-Größen einschließlich Hoch- und Querformat auf dem iPad.
- Anpassung an Dynamic Type, VoiceOver und Hell-/Dunkelmodus.
- Lokale Speicherung von Fortschritt, Einstellungen und optionalen Reflexionen.
- Reflexionen sind standardmäßig privat und werden nicht für Analysen übertragen.
- Optionale lokale Benachrichtigung zu einer vom Nutzer gewählten Zeit.
- Einfache Historie abgeschlossener Journeys und eigener Reflexionen.
- Redaktionell freigegebene Inhalte; keine ungeprüften generativen Inhalte.
- Offline-Zugriff auf die aktuelle und bereits geladene Journey.
- Datenschutzinformation und Möglichkeit, alle lokalen Daten zu löschen.

### P1 – wichtiger Folgeschritt

- Vollständig ausgearbeiteter Catholic Mode mit liturgischem Bezug.
- Favoriten und persönliche Gebetsliste.
- iCloud-Synchronisierung nach ausdrücklicher Zustimmung.
- Mehrere Sprachen.
- Audio für Bibelstelle, Impuls und Gebet.
- Flexible Journey-Längen jenseits der Startauswahl.

### P2 – später

- Apple Watch, macOS und Android.
- Widgets und Live Activities.
- Gemeinsame Journeys für Familien oder kleine Gruppen.
- Erweiterte Themenreihen und saisonale Programme.

## 8. Akzeptanzkriterien für den Kernfluss

- Ein Erstnutzer kann ohne Konto bis zur ersten Journey gelangen.
- Eine Journey kann vollständig mit VoiceOver bedient werden.
- Das Schließen der App erhält den zuletzt erreichten Schritt.
- Übersprungene Schritte verhindern den Abschluss nicht.
- Ein ausgelassener Tag erzeugt keine negative oder beschämende Meldung.
- Ohne Netzwerk bleibt eine zuvor geladene Journey verwendbar.
- Das Löschen lokaler Daten entfernt Fortschritt, Einstellungen und Reflexionen vom Gerät.

## 9. Erfolgsmessung

Die Zielwerte sind zunächst Hypothesen und werden nach einem TestFlight-Baseline-Test angepasst.

- Aktivierung: mindestens 60 % der neuen Nutzer schließen innerhalb von 24 Stunden eine erste Journey ab.
- Journey-Abschluss: mindestens 70 % der begonnenen Journeys erreichen den letzten Schritt.
- Frühe Wiederkehr: mindestens 35 % der aktivierten Nutzer absolvieren innerhalb der ersten sieben Tage an drei verschiedenen Tagen eine Journey.
- Wahrgenommener Nutzen: mindestens 70 % der befragten Tester stimmen nach zwei Wochen der Aussage zu, dass Closer ihnen hilft, bewusst Zeit mit Gott zu verbringen.
- Vertrauen: keine Übertragung von Reflexionsinhalten und keine dafür erforderliche Analyseberechtigung.

## 10. Blockierende Entscheidungen

- Welche Bibelübersetzung darf rechtssicher verwendet werden?
- Wer trägt die theologische und redaktionelle Verantwortung?
- Sind Catholic-Mode-Inhalte Bestandteil von Version 1 oder ein Folgerelease?
- Werden Inhalte mit der App ausgeliefert oder aus einem redaktionellen Backend geladen?
- Welche Startsprache beziehungsweise Startsprachen werden unterstützt?
- Welches Geschäftsmodell finanziert Inhalte und Betrieb?

## 11. Umsetzungsetappen

1. Produkthypothesen mit fünf bis acht Zielgruppengesprächen prüfen.
2. Kernritual und Tonalität anhand eines klickbaren Prototyps testen.
3. Inhaltsformat und erste 14 Journeys redaktionell definieren.
4. Technische Architektur sowie Datenschutzkonzept festlegen.
5. Native MVP-App für iPhone und iPad implementieren.
6. TestFlight-Test mit qualitativer Befragung durchführen.
7. MVP nach Befunden schärfen und für den App Store einreichen.

