# Glider – Flug-Anzeige für Segler und E-Segler (FrSky Ethos)

[English](README.md) · **Deutsch** · Dokumentation: [Wiki (Deutsch)](wiki/de/Installation.md) · [Wiki (English)](wiki/en/Installation.md)

Dieses Projekt ist Open Source und kostenlos. Wenn es dir gefällt, kannst du es mit einer Spende unterstützen:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-spenden.png" alt="Spenden mit PayPal" width="200"></a>

> **Archiviert. Der Nachfolger ist [Lua Studio](https://github.com/Raffi1202/lua-studio)**: ein Programm für Windows und Mac und ein Widget für Electric, Heli, Jet, Glider, DLG und Gas Engine. Download: [neuester Release](https://github.com/Raffi1202/lua-studio/releases/latest). Die letzte Version dieses Widgets bleibt zum Herunterladen da und läuft weiter, wird aber nicht mehr weiterentwickelt. Das frühere PC-Programm «Lua-Studio» (bis 0.18), das in dieser Dokumentation vorkommt, gibt es nicht mehr. Seine Layouts laufen mit diesem Widget weiter, das neue Lua Studio kann sie nicht öffnen.

**Glider** ist ein Ethos-Widget (Vollbild oder Kompaktansicht mit den Ethos-Leisten) für Segler und E-Segler auf
FrSky-Sendern mit Farbdisplay. Es zeigt Vario, Höhe, Flugzeit, Akkus und Empfang. Start, Ausklinkhöhe und Thermik
erkennt es selbst und sagt sie an. Jeder Flug kommt in eine Liste mit Übersicht. Anzeige, Menü und Ansagen gibt es auf
Deutsch und Englisch.

| Vollbild, Design dunkel (Seite 1 von 3) | Vollbild, Design hell |
|---|---|
| ![Vollbild dunkel](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2004%20Normal.png) | ![Vollbild hell](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2040%20Hell%20Seite%201.png) |

| Alarm (Höhe und Antriebsakku) | Kompaktansicht (Layout mit Kopf- und Fussleiste) |
|---|---|
| ![Alarm](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2006%20Alarm.png) | ![Kompakt](docs/bilder-simulator/Glider%20-%20Sim%20784x316%2020%20Kompakt%20E-Segler.png) |

- **Vario** mit Balken, Verlauf 2 Minuten, Mittel 20 s und Thermik-Ansage ab Schwelle.
- **Ausklinkhöhe** je Startart (Schleppkupplung, Motor aus, höchster Punkt), angesagt und je Flug gespeichert.
- **Akkus** mit Zellensensor oder nur Gesamtspannung; Grenzen in zwei Stufen (Warnung orange, Alarm rot mit Ton und Ansage).
- **Flugliste** mit Übersicht; jeder Flug einzeln löschbar.
- **Lua-Studio:** Eine Datei je Modell gestaltet die Anzeige frei; ohne sie arbeitet alles wie bisher.
- **Neu in 0.9.1:** Vario- und Höhenverlauf als durchgehende Linie, Thermik-Schwelle als dünne Linie.
- **Neu in 0.9.0:** Farben wie Ethos 26.2 (gleiches Bild wie die anderen Widgets), «Max/Min», gemeinsame Menüfolge.
- **Neu in 0.8.0:** Design hell und dunkel. Glider folgt dem Design der Funke; Menü Anzeige › Design: Wie Funke / Hell / Dunkel.
- **0.6.0:** Studio-Layout wird immer gefunden (Suche SD + Funke, Wahl im Menü «Studio-Layout», Umrechnen anderer Fenstergrössen, Hinweiszeile). **Neu in 0.5.0:** umbenannt von **Segler** in **Glider** (nicht rückwärts verträglich: Widget in jedem Modell neu wählen; Studio-Dateien `<Kennung>.glider.lua`, alte `<Kennung>.segler.lua` werden übergangsweise gelesen). Siehe [Update von Segler](wiki/de/Installation.md#update-von-segler-040-und-älter).
- **0.4.0:** «Alarm auch bei Motor aus» je Wert (Menü und Lua-Studio, ab Werk ein); eine Lua-Studio-Grenze
  ohne Zahl-Stufe schaltet nie ab; Speicherformat 2 (Einstellungen aus 0.3.x bleiben).

**Stand:** Stabile Version. **Voraussetzung:** Ethos ab 26.1.

## Schnellstart

1. Aus dem neusten **Release** `Glider-0.11.0.zip` laden (`Glider-0.11.0-share.zip` enthält zusätzlich die Anleitungen).
2. Sender per USB anschliessen, am Sender **Ethos Suite** wählen und auf dem Computer die **FrSky Suite** öffnen.
3. Suite › **Lua-Bibliothek** › **Von lokaler ZIP installieren** › ZIP wählen. Danach den Sender neu starten.
4. Modell › Bildschirme › **+** › Layout **Vollbild** (oder ein Feld mit Leisten) › ins Feld tippen › Widget **Glider**.
5. In Ethos die Sensoren suchen, dann Widget-Menü › **Sensoren automatisch suchen** › **Suchen (nur leere)** und das Ergebnis kontrollieren. Hat das Modell schon eine Datendatei (z. B. Widget entfernt und neu eingesetzt) und sind alle Sensorfelder leer, füllt die automatische Suche sie von selbst, sobald Telemetrie läuft.

Ohne Suite: Sender als USB-Speicher anschliessen und den Ordner `glider` nach `scripts/` auf die SD-Karte kopieren.

Aus dem Quellcode (ohne ZIP): den Ordner `src/glider` dieses Repos auf die SD-Karte nach `scripts/glider` kopieren, den Sender neu starten und das Widget **Glider** wählen (Modell › Bildschirme › **+** › Layout › Feld › Widget **Glider**).

## Dokumentation

| Was | Datei |
|---|---|
| Wiki | [Deutsch](wiki/de/Installation.md) · [English](wiki/en/Installation.md) |
| Anleitung (PDF) | [`docs/Glider - Anleitung.pdf`](docs/Glider%20-%20Anleitung.pdf) · Englisch: [`docs/Glider - Manual.pdf`](docs/Glider%20-%20Manual.pdf) |
| Fehler und Wünsche | GitHub › Issues › New issue |
| Versionen | [`CHANGELOG.md`](CHANGELOG.md) |

## Empfang (Anzeige)

Die Suche nimmt zuerst VFR (0xF010), dann RX VFR (0xF011), sonst RSSI. Angezeigt wird VFR in % («VFR 97 %»), ohne VFR der RSSI in dB («RSSI 80 dB»): in Kachel, Seite 2, Kompaktansicht, Leisten, Kopfleiste und Ansage. Die Überschrift der Kachel bleibt «Empfang». Grenzen und Alarme gelten für den angezeigten Wert (bei VFR in %): «Empfang Warnung unter» und «Empfang Alarm unter» wirken auch bei VFR, «RX VFR Alarm unter» ist eine zusätzliche Grenze nur für VFR (kein doppelter Alarm). Ein Sensor mit AppID 0xF010/0xF011 im Feld «RSSI» zählt als VFR in %, auch ohne Einheit %; ein Wert ausserhalb 0 bis 100 % erscheint als Strich.
Beim Einrichten und bei «Suchen» nimmt das Lua VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie. Eine von Hand im Menü gewählte Quelle bleibt.

## Tests

Testfälle, Simulator-Treiber und Anleitung: [`test/LIESMICH.md`](test/LIESMICH.md). Die Lua-Tests laufen auf dem Computer mit Lua 5.4 (`cd src/glider && lua ../../test/<name>.lua`).

## Studio-Layout wird nicht angezeigt?

1. Die Datei nach `scripts/studio/` kopieren (SD-Karte oder Funkenspeicher, beides geht).
2. Passt der Dateiname nicht zum Modellnamen: Widget-Menü › **Studio-Layout** › Datei wählen.
3. Die Hinweiszeile unten im Widget nennt den Grund für die Standardanzeige (Datei fehlerhaft, keine passende Ansicht, gewählte Datei fehlt).
4. Die Info-Datei `scripts/studio/<Kennung>.glider.info.json` zeigt `studioQuelle`, `studioWahl` und `hinweis`.

## Ein Layout für alle Modelle (ab 0.7.0)

Ein Layout für alle Modelle: Legt man `Standard.glider.lua` in `scripts/studio/`, nutzt jedes Modell ohne eigene `<Kennung>.glider.lua` und ohne Wahl im Menü dieses Layout. Reihenfolge: Wahl im Menü, Datei des Modells, `Standard.glider.lua`, eingebaute Anzeige. Änderungen am Sender bleiben je Modell (`<Kennung>.glider.funke.lua`). Ein Modell namens «Standard» nimmt seine eigene Datei. Im Menü «Studio-Layout» heisst der Eintrag «Standard (alle Modelle)».

## Unterstützte Sender

| Display | Sender |
|---|---|
| 800 × 480, Berührung | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, ohne Berührung | Twin X14, X14S |
| 480 × 320, Berührung | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, ohne Berührung | X10, X10S, X10 Express, X12S (mit Ethos) |

Elektrik und Flüge gibt es im Vollbild und (ab 0.11.0) in der Kompaktansicht. Der Gasgeber wird als «S1» gesucht; bei manchen Sendern im Menü von Hand wählen.

## Wo liegt was

| Inhalt | Ort |
|---|---|
| Skript, so wie es auf den Sender kommt | `src/glider/` |
| Anleitung (PDF) und ihre Quelle (HTML) | `docs/`, `docs/anleitung/` |
| Bilder aus dem Ethos-Simulator | `docs/bilder-simulator/` |
| Texte aller Sprachansagen | `docs/Sprachansagen.md` |
| Abläufe für den Simulator, feste Testfälle | `test/` |
| Beschreibung für Lua-Studio, Beispiel-Datei | `studio/` |

## Lizenz

GPL-3.0, siehe [LICENSE](LICENSE).

## Weitere Projekte

| Projekt | Wozu |
|---|---|
| [Electric](https://github.com/Raffi1202/electric-lua) | Ethos-Widget für Elektromodelle |
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos-Widget für Helis mit Telemetrie (jedes Flybarless-System) |
| [Jet](https://github.com/Raffi1202/jet-lua) | Ethos-Widget für Turbinen (mehrere ECU-Hersteller) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos-Widgets für Verbrennungsmotoren |
| [Lua Studio](https://github.com/Raffi1202/lua-studio) | Nachfolger dieses Widgets (Windows/Mac) |
