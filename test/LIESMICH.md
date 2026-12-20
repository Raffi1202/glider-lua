# Tests Glider

Alle Aufrufe im Repo-Ordner. Die Lua-Tests brauchen **Lua 5.4** (`lua`, z. B. `/opt/homebrew/opt/lua@5.4/bin/lua`) und laufen ohne Sender und ohne Simulator. Jeder Test endet mit «ERGEBNIS: kein Fehler» und Exit-Code 0.

## Lua-Tests (Arbeitsordner `src/glider`)

Aufruf: `cd src/glider && lua ../../test/<name>.lua`

| Test | Zweck | Braucht |
|---|---|---|
| `last-test.lua` | Befehlsgrenze: wakeup, paint, configure je Aufruf unter 10'000 Befehlen (Lasttest) | nur Lua |
| `platz-befehle.lua` | Befehle beim Zeichnen der Studio-Plätze (unter 5'000) | nur Lua |
| `suche-faelle.lua` | automatische Sensorzuordnung (Sensoren, Instanzen, Rückfälle), Befehle je Suchschritt | nur Lua |
| `empfang-faelle.lua` | Empfang: VFR in %, sonst RSSI in dB; VFR nur beim Einrichten und bei «Suchen», Hintergrundsuche füllt nur leere Felder; Handwahl bleibt; Tiefstwert | nur Lua |
| `loesch-faelle.lua` | Gelöschter Telemetriesensor leert das Feld (Quelle meldet «---»); Telemetrieverlust nie; Schalter/Geber unberührt; Suche füllt wieder | nur Lua |
| `live-faelle.lua` | Korrekturen aus dem Live-Test: Empfang-Alarm bei VFR, gelöschter Sensor sofort «kein Wert», erste 0 nach Neuanlage, kein Ton im Nachlauf, Englisch, VFR an der AppID, Suche ohne doppelte Zuweisung, Thermik-Gewinn, Max/Min leeren | nur Lua |
| `schlepp-faelle.lua` | Schleppkupplung und «Höhe ansagen (Schalter)»: `false` bleibt `false`; Ausklinkhöhe | nur Lua |
| `thermik-faelle.lua` | Thermik-Gewinn, Dauer, Ende | nur Lua |
| `motoraus-faelle.lua` | «Alarm auch bei Motor aus», Grenzen, Empfangsalarm | nur Lua |
| `gas-faelle.lua` | Gas umkehren, Motor läuft, Speicherreihenfolge | nur Lua |
| `design-faelle.lua` | Hell/Dunkel-Design | nur Lua |
| `wahl-faelle.lua` | Flugwahl auf Seite 3 (Linie, ab 0.11.0): nach dem Flug ist der beendete Flug gewählt, Löschen und Zurücksetzen passen die Wahl an, Knöpfe GESAMT / FLUG n LÖSCHEN, Drehrad, Seitenzahl antippen | nur Lua |
| `update-kern-test.lua` | Update-Absicherung über den Kern (K.lies, K.wecke, K.schreibe): Speichern vor dem Schreiben der Datei, Datei nicht schreibbar (Widget-Speicher bleibt im alten Format mit allem), alter Widget-Speicher gilt vor den `q_`-Zeilen der Datei | nur Lua |
| `studio-faelle.lua` | Lua-Studio-Datei (Format 1): Angriffsdateien, Grenzen, `.funke.lua`, Info-Datei, Befehle, Speicher | die Dateien in `test/format1-testdateien/` (liegen im Repo); mit der Umgebungsvariablen `GLIDER_FORMAT_TESTS=<Ordner>/` (mit `/` am Ende) lässt sich ein anderer Ordner nehmen |
| `studiowahl-test.lua` | Wahl im Widget-Menü «Studio-Layout»: danach sind alle Sensoren, Kanäle und Schalter noch belegt (Fehler bis 0.10.1) | nur Lua |

## Update-Test

Zweck: Einstellungen, Sensoren und Flugliste mit der **letzten veröffentlichten Version** schreiben und mit der aktuellen Fassung lesen (Speicherformat nach Reihenfolge).

Braucht einen **vollen Git-Clone mit Tags**. Aufruf im Repo-Ordner:

```
mkdir -p /tmp/glider-alt && git archive v0.10.1 src | tar -x -C /tmp/glider-alt
lua test/update-test.lua /tmp/glider-alt/src/glider src/glider
mkdir -p /tmp/glider-main && git archive main src | tar -x -C /tmp/glider-main
lua test/update-test.lua /tmp/glider-main/src/glider src/glider
```

(`v0.10.1` ist das letzte Release mit Speicherformat 4; `main` hat Speicherformat 5. Beide Aufrufe gehören dazu.) Geprüft werden alle Einstellungen, Sensoren, Kanäle und Schalter (auch Schalterstellung SF oben = member 15 und ein Sensor in einem Schalterfeld), Studio-Wahl, Merker und Flugliste; ab Speicherformat 6 stehen Kanäle und Schalter als `q_<name>=…` in der Datei. Dazu leere Felder, Fehlgriffe (Quelle «---») und der Rückweg: Die Vorversion liest, was die aktuelle schrieb, ohne Absturz; der Test nennt, was dabei verloren geht (bei älterem Speicherformat die Quellen).

## Simulator-Abläufe `test/*.json` (Bilder der Doku)

Zweck: Widget im Ethos-Simulator (X18RS/X20RS, Ethos 26.2) mit vorgegebenen Werten zeigen und Bilder ablegen (`docs/bilder-simulator/`).

Die Ablaufdateien (`1-einbauen.json` … `63-menue-stumm-anders.json`) benutzen die Schritte `zustand`, `warte`, `drehe`, `widget`, `layout`, `ersetze` und `makro`. Das sind Schritte eines **eigenen Läufers, der nicht im Repo liegt**. Der mitgelieferte Treiber `test/simulator/sim.cjs` kennt nur `tipp`, `wisch`, `halte`, `taste`, `makro`, `bild`, `sichern`, `ende` und kann diese Dateien **nicht** abspielen. Die Dateien sind daher nur Beschreibung, wie die Doku-Bilder entstanden sind. Für eigene Abläufe mit dem Treiber siehe `test/simulator/LIESMICH.md`.

Die Hilfsdatei `test/schneide.py` schneidet die Widget-Fläche aus einem 800x480-Simulatorbild (`python3 test/schneide.py docs/bilder-simulator test/stand-bilder/roh-*.png`).

`test/30-suche-simulator.lua` ist ein Makro für den Simulator (legt Sensoren an und startet die Suche). Es gehört zu `30-suche-simulator.json`.

## Simulator-Baukasten `test/simulator/`

`sim.cjs` (fensterloser Ethos-Simulator mit Ablaufliste), `telemetrie.lua` (Telemetrie einspielen), `grundstand-X18RS/` (leere Funke). Braucht **Node.js 18+** und den Ethos-Simulator (WASM, gehört FrSky, wird nicht mitgeliefert). Einrichtung und Aufruf: `test/simulator/LIESMICH.md`.

```
node test/simulator/sim.cjs <ablauf.json>
```

Umgebungsvariablen: `ETHOS_SIM_JS` (Pfad zu `X18RS_EU.js`), `ETHOS_SIM_ABBILD` (Ordner einer Funke, z. B. `test/simulator/grundstand-X18RS`).

## English (short)

The Lua tests run with Lua 5.4 from `src/glider` (`lua ../../test/<name>.lua`), without a radio or simulator. `studio-faelle.lua` uses the files in `test/format1-testdateien/`. The update test needs a full git clone with tags (`git archive v0.10.1 src`). The JSON flows `test/*.json` need a runner that is not part of this repository; they only document how the manual images were made. `test/simulator/` is a small Node.js driver for the Ethos WASM simulator.
