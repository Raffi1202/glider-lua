# Glider versions (formerly Segler)

The version number is in `src/glider/main.lua` (`local VERSION`). It is the same in the manual, the Suite package and here.
The top section appears in the FrSky Suite as version note. From 0.4.0 on in English; older entries in German.

## 0.11.0 (20 Dec 2026)

- **Common look ("linie"), same as all widgets:** grid, tiles, rings, fields, pills, buttons and colours now come from the shared `linie.lua`. Tiles with a coloured bar on the left (rings: stripe on top); for monitored values (a warning or alarm limit is set) the bar shows the state colour, otherwise the accent colour. The same applies to Lua-Studio places.
- **Main page (full screen):** three tiles 38/31/31 % (default vario with column, altitude, flight time with flight mode), the history below (can be switched off), the bottom bar with receiver battery, motor battery and link. Receiver battery with one decimal like all voltages.
- **Page 2 "Power":** one column per battery (motor battery first) with voltage, a bar per cell (or one bar for the whole battery with "%  Ø cell"), Δ and MIN; the motor column also shows %, mAh and A. Below the link per band (RX VFR, 2.4 GHz, 900 MHz) with bar, MIN and the RSSI next to VFR. Values without a sensor are left out, the others move up.
- **Page 3 "Flights":** tap a flight to see its values on the left instead of TOTAL, including "Time per flight mode"; the detail window is gone. Buttons TOTAL | DELETE FLIGHT n | RESET SUMMARY (delete and reset with confirmation). After a flight the finished flight is selected; with nothing selected TOTAL is shown. The list has a header line (No., duration, launch, release height); "Ø per flight" and the arrow buttons stay.
- **Paging:** tap the page counter (full screen, touch area at least 32 px high) or turn the rotary encoder: page 1 -> 2 -> 3, on page 3 it selects the flight (before the first flight TOTAL, then back to page 2).
- **Compact window:** now has all three pages (swipe or rotary encoder). Page 1 with the bar on top, rings vario (zero on top), altitude, motor battery (pure glider: link), RX battery and eight fields.
- **Menu:** same order as all widgets: "Find sensors automatically" with the button "Search (empty only)", name and version, Studio file with the button "Reset" in one line, Studio layout, then the own buttons. Group "Switches in status bar" is now "Switches"; start page, tiles, history, bottom bar and vario scale are in the new group "Fields and scales" before "Display". No setting removed, settings from 0.10.1 are kept.
- Deutsch: einheitliche Linie wie alle Luas (linie.lua): Balken links bzw. Streifen oben in Zustandsfarbe bei überwachten Werten, sonst Akzent, auch auf Studio-Plätzen. Seite 2 «Elektrik» mit Zellbalken je Akku und Empfang je Band, Werte ohne Sensor entfallen. Seite 3: Flug antippen zeigt seine Werte links samt «Zeit je Flugphase» (kein Detailfenster mehr), Knöpfe GESAMT | FLUG n LÖSCHEN | ÜBERSICHT ZURÜCKSETZEN, nach dem Flug ist der beendete Flug gewählt. Seitenzähler antippen und Drehrad blättern; Kompaktfenster mit allen drei Seiten. Menü: «Sensoren automatisch suchen», Studio-Datei mit Knopf Zurück in einer Zeile, Gruppe «Schalter», neue Gruppe «Felder und Skalen»; keine Einstellung fällt weg, Einstellungen aus 0.10.1 bleiben.
- **Storage (same layout in all widgets):** the Ethos widget storage now holds only the telemetry sensors (storage format 6: 16 values instead of 25, the limit is about 51), so it stays safely below the limit. Channels and switches (tow release, motor off, throttle, mute, switch 1 and 2, announce altitude), the Studio layout choice and the note "RSSI set by the search" are now in the model's data file `daten/<model>.txt`, together with all numbers as before. Update from 0.10.1 and older without loss: channels and switches are written into the file at once; until that has worked, the widget storage keeps the old format with everything, and as long as an old format is in the widget storage, its sources and choices count. Going back to an older version: it does not read the new storage; assign the sensors again (menu button "Search"), set channels, switches and the Studio layout again (numbers and the flight list stay). If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original).
- Deutsch: Speicher wie in allen Luas: Im Widget-Speicher von Ethos stehen nur noch die Telemetrie-Sensoren (Speicherformat 6: 16 statt 25 Werte, Grenze rund 51), sicher unter der Grenze. Kanäle und Schalter (Schleppkupplung, Motor aus, Gas, Stumm, Schalter 1 und 2, Höhe ansagen), die Wahl «Studio-Layout» und der Merker «RSSI von der Suche eingetragen» stehen jetzt in der Modelldatei `daten/<Modell>.txt`, mit allen Zahlen wie bisher. Update von 0.10.1 und älter ohne Verlust: Kanäle und Schalter kommen sofort in die Datei; bis das geklappt hat, bleibt der Widget-Speicher im alten Format mit allem, und solange ein altes Format im Widget-Speicher steht, gelten dessen Quellen und Wahl. Zurück auf eine ältere Version: Sie liest den neuen Speicher nicht; Sensoren neu zuweisen (Menüknopf «Suchen»), Kanäle, Schalter und Studio-Layout neu einstellen (Zahlen und Flugliste bleiben). Wird ein Modell in Ethos kopiert, kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original).
- Tests: `test/update-test.lua` with real source kinds (switch position SF up = member 15, switch, channel, logic switch, sensor in a switch field), empty fields, failed lookups and the way back; `test/last-test.lua` with all channel and switch fields set; new `test/update-kern-test.lua` (save before the file is written, file not writable, old storage before the file).
- **Fix:** release by the tow-release switch was never detected (no release height, no announcement) and "Announce altitude (switch)" never fired: a switch that was "off" became `nil` instead of `false`, so the edge off -> on was missed. Now `false` stays `false`. The release height is the height at the moment of release.
- **Link display:** the shown value is VFR in % ("VFR 97 %"), without VFR the RSSI in dB ("RSSI 80 dB"), the same in tile, page 2, compact view, bottom bar, header bar and voice. The tile title stays "Link". Warning and alarm limits apply to the shown value; the minimum value follows it. The Studio value "Link" shows "dB" without VFR.
- **Link, automatic:** during operation the receive source never changes. Only when setting up (first search of a new model) and on "Search" in the menu does the Lua take VFR (0xF010, otherwise RX VFR 0xF011) instead of an RSSI set by the search (it remembers that, saved). The background search only fills empty fields and never replaces a set source; the periodic search for VFR is removed. An RSSI source chosen by hand stays. Per field (2.4 and 900). Update from older versions without loss; going back to an older version needs the sensors assigned again.
- **Deleted sensors:** if a telemetry sensor is deleted in Ethos, the Lua empties the field (saved, dash in the display, "---" in the menu) and clears the RSSI note; the search may fill it again. Switches, controls and channels are not touched. A lost signal never empties a field.
- **Fix, link alarm with VFR:** "Link alarm below" was ignored while VFR was shown (only the fixed "RX VFR alarm below" worked), although the limits apply to the shown value. Now both work; if both are due, one alarm sounds.
- **Fix, deleted sensor:** a deleted sensor reports the value 0 until the throttled check empties the field, which caused false alarms ("Link alarm 0 %", "Motor battery alarm 0 %"). A deleted source now counts at once as "no value" (name "---" is checked only when the value is 0). A sensor newly entered by the search does not count a first value 0 for 3 s. Minimum/maximum of an emptied field (link, speed, battery) are reset.
- **Fix, repeat after the end:** during the 3 s the message stays in the display after the cause has gone, no tone, voice or vibration comes any more.
- **Fix, search:** a sensor that already sits in a field (e.g. "RSSI Link" in % as RSSI) is no longer assigned to a second field (it had become "Motor battery %").
- **Fix:** a sensor with AppID 0xF010/0xF011 in the field "RSSI" counts as VFR in %, whatever its unit; values outside 0 to 100 % show as a dash. Thermal gain is never negative. Hint after the search in the singular ("1 sensor ...").
- **Fix, new widget on a model with a data file:** if all sensor fields are empty, the automatic search runs (it did not start, "NO DATA" stayed until "Search").
- The info file `scripts/studio/<id>.glider.info.json` lists the sensors after the sensor search (it stayed empty before).
- Phase name in the tile "Flight time" no longer shortened with the prefix "Phase" (it was cut off).
- Manual: menu order as in the radio, link rule, note on the thermal announcement during a tow (intended); README: install from the source code, tests.
- Tests: new `test/wahl-faelle.lua` (flight selection on page 3), `test/live-faelle.lua` (live-test corrections), `test/schlepp-faelle.lua`, `test/empfang-faelle.lua`, `test/loesch-faelle.lua`, simulator flow `test/simulator/loeschen.json`; test kit for the simulator in `test/simulator/`, test files in `test/format1-testdateien/`, instructions in `test/LIESMICH.md`.
- Deutsch (Live-Test-Korrekturen): «Empfang Alarm unter» wirkt auch bei VFR (ein Alarm statt doppelt); gelöschter Sensor gilt sofort als «kein Wert» (keine Falschalarme «0 %»), erste 0 eines neu eingetragenen Sensors zählt 3 s nicht, Max/Min des geleerten Felds werden zurückgesetzt; im Nachlauf nach Alarm-Ende kein Ton/Ansage mehr; die Suche weist einen schon belegten Sensor nicht ein zweites Mal zu; Sensor mit AppID 0xF010/0xF011 im Feld RSSI zählt als VFR in %; Thermik-Gewinn nie negativ; Einzahl im Suchhinweis; neues Widget auf Modell mit Datendatei startet die Suche.
- Deutsch: Fehler behoben: Ausklinken per Schleppkupplung und «Höhe ansagen (Schalter)» wurden nie erkannt (aus wurde `nil` statt `false`). Empfang: «VFR 97 %», ohne VFR «RSSI 80 dB», überall gleich (Kachel, Seite 2, Kompaktansicht, Leiste, Kopfleiste, Ansage); beim Einrichten und bei «Suchen» nimmt das Lua VFR statt eines von der Suche gesetzten RSSI (gespeichert); im Betrieb wechselt die Quelle nie; von Hand gewählte Quellen bleiben. Gelöschter Telemetriesensor: das Lua leert das Feld (Strich, Menü «---»); die Suche füllt es wieder; Telemetrieverlust leert nie. Info-Datei mit Sensorliste nach der Suche. Phasenname nicht mehr abgeschnitten. Handbuch: Menüreihenfolge wie am Sender, Empfangsregel, Hinweis zur Thermik-Ansage beim Schleppen.
- Widget menu «Studio layout»: the first entry is now just «automatic» (or «automatic (default)» when `Standard.<lua>.lua` applies), without «(model name)». In Lua-Studio a layout gets any name and is chosen here once per model.
- **Fix:** choosing a file in the widget menu «Studio layout» no longer empties the sensors, channels and switches (bug of earlier versions; they were then saved empty with the model). Test `test/studiowahl-test.lua`.
- Free Studio places with a bar view (bar wide / bar small) now have the frame like the preset bars: the grey track is the frame, the fill sits 2 px inside (before, the fill was as big as the track, so there was no frame).
- Deutsch: Frei gesetzte Studio-Felder mit Balken (Balken breit / klein) haben jetzt den Rahmen wie die Preset-Balken: die graue Spur ist der Rahmen, die Füllung sitzt 2 px innen (vorher war die Füllung so gross wie die Spur, also ohne Rahmen).
- Saving: if writing the model file fails when Ethos saves, the Lua tries again in wakeup (like DLG).
- Deutsch: Speichern: schlägt das Schreiben der Modelldatei beim Speichern durch Ethos fehl, versucht das Lua es im wakeup nochmals (wie DLG).

## 0.10.1 (30 Nov 2026, stable release)

- Header bar pills always use the same font size. A text that does not fit is shortened to its first word
  (e.g. "STANDARD" instead of "STANDARD-FLIGHT MODE"), otherwise cut with a dot. Prepared once per text, not every frame.
- Deutsch: Pillentexte in der Kopfleiste nie kleiner, sondern am Wortende gekürzt («STANDARD» statt «STANDARD-FLUGPHASE»).

## 0.10.0 (30 Nov 2026)

- **Selectable header bar** (same layout in all widgets): up to three pills on the left (state, flight mode, motor,
  switch 1, switch 2) and up to three fields on the right (VFR, RSSI, LQ, receiver battery, radio battery icon,
  signal bars, flight time, clock, model name, flight number); the page number is always on the far right.
  Menu: Display › Header bar. Default: state · flight mode · motor | VFR · flight time.
- All existing settings are kept on update; the new header settings start with the default.
- Flights page: the summary is calculated in the background, not while drawing.
- Deutsch: Kopfleiste wählbar (Anzeige › Kopfleiste), ab Werk Zustand · Flugphase · Motor | VFR · Flugzeit.

## 0.9.2 (30 Nov 2026)

- Less work per call with a full flight list (40 flights): flights are read in small portions over several cycles,
  the text of finished flights is kept, so reading and saving stay far below the radio's instruction limit.
- Safe saving: the file is written to `.neu` first and then renamed; a red error line disappears after the next
  successful save (other errors after 10 s). Compact view: hint bar text now black on the accent colour.
- Includes 0.9.0/0.9.1 (if you update from 0.8.x): colours like Ethos 26.2, "Max/Min", common menu order,
  history as a continuous line.
- Deutsch: Flugliste in Häppchen lesen, sicheres Speichern, Fehlerzeile verschwindet wieder; enthält auch 0.9.0/0.9.1
  (Farben wie Ethos, Menüfolge, Verlauf als Linie).

## 0.9.1 (30 Nov 2026)

- Vario and altitude history drawn as a continuous line (2 px) instead of columns: climb green, sink in the accent colour,
  split at zero; missing values leave a gap. Thermal threshold as a thin solid grey line (was dashed).
- Deutsch: Vario- und Höhenverlauf als durchgehende Linie statt Säulen, Thermik-Schwelle dünn und durchgehend.

## 0.9.0 (30 Nov 2026, pilot for the common look, not released yet)

- **Colours like Ethos 26.2** in light and dark (same table in all widgets). No more blue: accent colour (orange/amber)
  for marks and bars, secondary text grey. Coloured text in the light theme uses darker green/orange/red (contrast ≥ 4.5:1).
- Text on filled areas: black on green, orange, accent and grey; on red black (dark) or white (light).
- "Max"/"Min" instead of "Höchst…/Tiefst…" (German). Thousands separator only from 10 000, German with apostrophe, English none.
- Menu groups in the common order: Sensors › own groups › Limits › Warnings › Alarm also with motor off › Switches ›
  Announcements › Display. Storage order unchanged, all settings are kept on update.
- Deutsch: Farben wie Ethos 26.2 (hell und dunkel), kein Blau mehr, «Max/Min», Tausender ab 10'000, Menüfolge wie alle Luas.

## 0.8.1 (29 Nov 2026)

- Manual corrected. No change to the widget.
- Deutsch: Anleitung berichtigt. Widget unverändert.

## 0.8.0 (29 Nov 2026)

- **Light and dark theme:** Glider follows the theme of the radio (light or dark) and switches within about one second.
  New setting Display › Theme: Like radio (default) / Light / Dark. The dark theme looks exactly as before.
- Own Lua-Studio colours that are too light for the light theme (e.g. white) are darkened there; dark theme unchanged.
- Lua-Studio: new setting `design` (0 = like radio, 1 = light, 2 = dark). Storage unchanged, all settings are kept on update.
- Deutsch: Glider folgt dem Design der Funke (hell oder dunkel), neue Einstellung Anzeige › Design: Wie Funke / Hell /
  Dunkel. Dunkel sieht aus wie bisher; zu helle Studio-Farben werden im hellen Design abgedunkelt.

## 0.7.4 (24 Nov 2026)

- Unit of the Lua-Studio values `rssi_24` and `rssi_900` is now dB, as in the other widgets. Deutsch: Einheit von
  `rssi_24` und `rssi_900` jetzt dB wie bei den anderen Widgets.

## 0.7.3 (24 Nov 2026)

- Lua-Studio value keys of the two bands renamed to match the other widgets: `lua:rssi_24`, `lua:rssi_900`, `lua:vfr_24`,
  `lua:vfr_900`, `lua:rx_vfr` (were rssi24, rssi900, vfr24, vfr900, rxvfr). Nothing else changed.
- Deutsch: Studio-Schlüssel der beiden Bänder wie bei den anderen Widgets umbenannt (rssi_24, rssi_900, vfr_24, vfr_900,
  rx_vfr). Sonst keine Änderung.

## 0.7.2 (24 Nov 2026)

- **Two bands (TD receivers, issue #1):** new sources RSSI 900 (2nd band), VFR 2.4, VFR 900 and RX VFR, found by the
  search via AppID and the band of the source (not the name). The link shows the better band large and both bands
  below ("2.4 / 900"). Warning per band (VFR below 70 %, without VFR the RSSI warning), alarm on RX VFR below 50 %
  (without RX VFR on the better VFR). Voice "link 2.4 / link 900". One or two bands automatically.
- Widget storage format 4 (new sources at the end); 0.7.1 and older are read without loss, the new sources start empty.
  Writing the data file now takes thirds (command limit).
- Deutsch: Zwei Bänder (TD-Empfänger, Issue #1): RSSI 900, VFR 2.4, VFR 900, RX VFR; besseres Band gross, beide darunter;
  Warnung je Band (VFR 70 %), Alarm auf RX VFR (50 %). Update ohne Verlust, neue Quellen danach leer.

## 0.7.1 (24 Nov 2026)

- **New setting "Reverse throttle"** (menu, directly below the throttle source; off by default). For pilots who fly
  "throttle reverse" (full throttle = stick back): throttle % = 100 − throttle %. Applies wherever the throttle is used:
  "motor runs", flight start and motor run time. Key `gasInv` (Lua-Studio `gas_inv`), stored at the end of the data
  file; the widget storage is unchanged, updating from 0.7.0 keeps all settings with the new setting off.
- Deutsch: Neue Einstellung «Gas umkehren» (Werk aus) für Gas Reverse, Vollgas = Knüppel hinten: Gas % = 100 − Gas %.
  Wirkt auf «Motor läuft», Flugstart und Motorlaufzeit. Update von 0.7.0 behält alle Einstellungen.

## 0.7.0 (22 Nov 2026)

- **One layout for all models:** `Standard.glider.lua` (searched in the same three places) is used by every model that has
  no own `<id>.glider.lua` and no explicit choice in the menu. Order: menu choice, model file, standard file, built-in
  display. Changes on the radio stay per model (`<id>.glider.funke.lua`). A model named "Standard" uses its own file.
- Widget menu › Studio layout: entry "Default (all models)"; "automatic" shows in brackets what applies (model name or
  default). Info file: `studioWahl` "standard", `studioQuelle` the path of the standard file.
- No new storage format, update without loss.
- Deutsch: Ein Layout für alle Modelle mit `Standard.glider.lua`. Reihenfolge: Wahl im Menü, Datei des Modells,
  Standard-Datei, eingebaute Anzeige. Änderungen am Sender bleiben je Modell. Menüeintrag «Standard (alle Modelle)».

## 0.6.2 (22 Nov 2026)

- **At most 48 entries per list** in a studio file (`einstellungen`, `werte`, `grenzen`, also in `.funke.lua`), as
  required by studio format 2 §7.2. Further entries are discarded and counted as errors ("Studio: n errors", `fehler`
  in the info file).
- **Tiles and bottom bar no longer come from Lua-Studio:** the settings k1–k3 (tiles of page 1) and l1–l3 (bottom bar)
  were removed from `studio/beschreibung.json` (now 45 settings). They stay in the widget menu on the radio. A studio
  view replaces page 1 anyway.

## 0.6.1 (22 Nov 2026)

- **Settings no longer stick after a layout change.** With a studio file the Lua wrote the studio values into its own
  data file; after choosing another layout (or removing the studio file) they stayed. The data file now keeps the own
  values. Changing the layout in the menu resets settings, limits, colours, min/max and studio alarms to the state
  without studio and then applies the new file. The running flight, flight list and totals stay.
- **Studio notes never cover values.** The note ("Studio: view 800x480 adapted", "Studio: file faulty (…)") is shown in
  the own top bar (compact view) or message line (full screen) instead of over the bottom row. Warnings, alarms and event
  notes keep priority.
- **Command limit in every wakeup:** writing the data file is split into five steps and never runs together with a
  studio or search step. Pending data is written completely when Ethos
  saves the model.

## 0.6.0 (22 Nov 2026)

- **Studio layout is always found.** The studio file is searched in `SCRIPTS:/studio/`, `SD:/scripts/studio/` and
  `RADIO:/scripts/studio/` (in this order, same folder only once). `.funke.lua` and the info file stay in `SCRIPTS:/studio/`.
- **Widget menu › Studio layout:** choose any `*.glider.lua` of the three places (place in brackets) or
  "automatic (model name)". The choice wins over the model name. Stored at the end of the widget storage (storage
  format 3); updating from 0.5.0 keeps everything, the choice starts at "automatic".
- **Other window size:** if no view matches exactly, the view with the most similar aspect ratio (tie: larger area) is
  scaled once to the window, below the own top bar. Too small places become numbers or are left out (counted in the note).
  Note "Studio: view 800x480 adapted" for 5 s.
- **Note line at the bottom** when the default display is shown although a file was found or chosen:
  "Studio: file faulty (…)", "Studio: no matching view", "Studio: chosen file missing".
- **Info file:** new fields at the end: `studioQuelle`, `studioWahl`, `ansichtGenutzt`, `angepasst`, `hinweis`.
- Unchanged: studio format 1/2, alarms and announcements, motor-off rule, command limits.

## 0.5.0 (21 Nov 2026)

- **Renamed from Segler to Glider – breaking: old models must re-add the widget; Studio files must be renamed or re-transferred.**
  Widget key and folder on the radio `glider` (was `segler`), Studio file `<id>.glider.lua`, `.glider.funke.lua`,
  `.glider.info.json`; `beschreibung.json` and the info file report `"lua": "glider"`. Ethos treats it as a new widget,
  so the settings stored with the old widget are not taken over. Package names `Glider-<version>.zip` and
  `Glider-<version>-share.zip`; repository `glider-lua`.
- Transition: if no `<id>.glider.lua` exists, an old `<id>.segler.lua` is read and the log shows
  "old studio file found, please re-transfer".
- The English model type is now "Glider" (German stays "Segler").
- Upgrading: settings and the flight list are stored in `scripts/segler/daten/`; copy these files to
  `scripts/glider/daten/` before the first start (see wiki "Upgrading from Segler").

## 0.4.0 (21 Nov 2026, as Segler)

- Fixed (critical): A limit entry in the Lua-Studio file **without a numeric level** (e.g. only `ansage = false`,
  only `beiMotorAus = false`, or `warnung = false` plus `alarm = false`) and without `aus = true` no longer switches the
  alarm off. The built-in limit applies instead (Lua-Studio format v1 §6.5, "no switch-off without `aus`").
- New: **"Alarm also with motor off"** per limit (Lua-Studio format 2 §3.5, key `beiMotorAus`). New widget menu group
  with one checkbox each for altitude, motor battery %, link, battery 1/2/3 cell and cell difference, default ON.
  Unticked: while the switch "Motor off" is at its "Motor off at" position, this alarm stays silent (no message,
  tone, voice or vibration); the display keeps its colour. Read from the studio file and `.funke.lua`; menu changes
  are written to `.funke.lua`. Info file and `beschreibung.json` report `"beiMotorAus": true`.
- New: widget storage FORMAT 2 (new settings appended at the end). FORMAT 1 from 0.3.x is still read without loss;
  the new checkboxes start ON.
- Fixed: a studio limit for a sensor or channel (no voice file) crashed the announcement step when it fired; it now
  plays a tone. A studio entry with `ansage = false` still plays a tone at the alarm level (format 2 §7.5).
- Changed: studio limits are read in a ring (12 per cycle, at most 16 reported at once) so that a run stays below
  the instruction limit even with 165 limits. The message band
  shows at most 6 messages.

## 0.3.1 (21.11.2026)

- Geändert: **Rote Alarme (Stufe 2) kommen trotz «Stumm»**. Der Stumm-Schalter hält
  nur noch Ereignisse (Ausklinkhöhe, Thermik, Intervalle) und Warnungen zurück. Liegen «Stumm» und «Motor aus» auf
  derselben Quelle (auch Schalter und eine Stellung davon, z. B. SF und SF↓), zeigt das Widget-Menü oben den Hinweis
  «Stumm = Motor aus: nur Alarme hörbar».
- Geändert: Der **Antriebsakku wird bei jeder Modellart überwacht**, sobald ihm ein Sensor zugewiesen ist (bisher nur
  beim E-Segler). Er erscheint dann auch beim reinen Segler in der Kompaktansicht, auf Seite 2 und in der Leiste.
- Behoben: Die Sensorliste für Studio-Sensoren und die Info-Datei kommt über die Zahlform
  `system.getSources(CATEGORY_TELEMETRY_SENSOR)`. Die Tabellenform liefert an der X18RS eine leere Liste
  (Info-Datei hatte «sensoren: []»). Studio-Sensoren werden immer über die Liste gesucht (AppID, Teilwert, Physical ID
  falls angegeben), nicht mehr über `getSource` mit appId (am Sender ohne Wert).
- Behoben: **Befehlsgrenze** beim Laden der Studio-Datei. Einstellungen, Werte und Grenzen werden in Stücken geprüft
  und angewendet (`JE_AUFRUF`), die Sensor-Zuordnung über ein Verzeichnis statt über alle Paare.
- Speicher: Der Kern hängt nur noch schwach an `main.lua`, fest gehalten von den Widget-Instanzen. Gibt Ethos die
  Instanzen frei (Modellwechsel), wird der Kern samt Seiten und Studio-Daten frei.

## 0.3.0 (20.11.2026)

- Neu: **Lua-Studio-Format v1** (Teil B). Eine Studio-Datei je Modell (`scripts/studio/<Kennung>.segler.lua`) legt fest,
  welcher Wert wo steht: Zahl, Ring, Balken waagrecht und senkrecht, Kurve, Zustand. Dazu kommen eigene Farben,
  Farbstufen, Min/Max/Mittel über den Flug, Wert-Anpassung (Faktor, Versatz, Einheit, Stellen, Name), Grenzen je Wert
  (auch für Sensoren und Kanäle) und Einstellungen. Bis zu 16 Plätze je Ansicht. Die Kompaktansicht und Vollbild-Seite 1
  werden ersetzt, wenn die Grösse genau passt. Ohne Datei bleibt alles wie bisher.
- Laden mit der Referenzfunktion `studio_laden` (wörtlich): Erlaubtliste, höchstens 16 KB, 1200 Elemente und
  240 Tabellen. Danach wird jedes Feld nach Abschnitt 6 geprüft; Ungültiges ergibt den Standard plus Hinweis, nie einen
  Absturz. Das Laden ist auf mehrere Aufrufe verteilt.
- Änderungen im Widget-Menü gehen bei geladener Studio-Datei in `….segler.funke.lua`. Das Schreiben ist sicher gegen
  Stromausfall (.funke.neu, zurücklesen, prüfen, umbenennen). Neu im Menü: Stand der Studio-Datei und «Zurück auf
  Studio-Stand» bzw. «Zurück auf Standard».
- Info-Datei `….segler.info.json` für das Studio (Modell, Sender, Fenster, Sensorliste).
- Eine kaputte oder zu neue Studio-Datei bzw. `.funke.lua` gibt zusätzlich eine Zeile im Log aus.
- Plätze werden im wakeup vorbereitet, paint zeichnet nur noch.
- `studio/beschreibung.json` beschreibt Werte, Einstellungen, Werkgrenzen und Standard für das Studio. `werte.lua`
  wird daraus erzeugt (`studio/werte_erzeugen.py`).

## 0.2.1 (20.11.2026)

- Behoben: Im ersten Durchlauf der Thermik-Erkennung konnte bei schwachem Steigen unter der Thermik-Schwelle ein
  Lua-Fehler entstehen (roter Text unten links, bis zu 2 s).

## 0.2.0 (20.11.2026)

- Neu: **Kompaktansicht** für das Ethos-Layout «ein Widget mit Kopf- und Fussleiste». Das Widget erkennt die
  Fenstergrösse selbst (Fenster flacher als 1:2), ein Menüpunkt ist nicht nötig. Oben eine schmale Leiste mit
  Flugzeit, Zustand, Motor, Flugphase und Empfang (Warnungen und Hinweise ersetzen dort die Pillen), darunter
  4 Ringe (Vario, Höhe, Antriebsakku, Empfängerakku; beim reinen Segler ohne Antriebsakku: Empfang) und 8 Felder
  (Flugphase mit Zeit, Ausklinkhöhe, höchste Höhe, Ø Steigen 20 s, Geschwindigkeit, Strom, Verbrauch,
  Thermik-Gewinn). Fenster: 784 × 316 (X20-Reihe, X18R/RS), 630 × 258 (X14), 472 × 210 (X18, Twin X Lite).
  Der Hinweis «nur im Vollbild» fällt weg; ganz kleine Felder zeigen «Feld zu klein».
- Neu: **Thermik-Gewinn**: höchste in der aktuellen Thermik gewonnene Höhe und die Zeit bis dahin. Zählt ab Beginn
  des Steigens über der Thermik-Schwelle, endet nach 10 s Sinken ohne Unterbruch oder wenn der Motor läuft, und
  bleibt bis zur nächsten Thermik stehen; auch das Flugende beendet sie. Kurze Dellen (auch vor der Erkennung, bis 2 s)
  setzen nichts zurück, Rauschen um 0 hält das Ende nicht auf. Im Vollbild als Kachel und als Wert der unteren Leiste wählbar.
- Sensorsuche: Das Indizieren der Kennung ist auf mehrere Aufrufe verteilt, je Aufruf werden 4 Sensoren gelesen.

## 0.1.4 (20.11.2026)

- Absturzschutz: Nach einem Neuladen der Skripte ruft Ethos die Widget-Rückrufe kurz ohne Widget (`w = nil`) auf.
  Alle Rückrufe und `paint` prüfen das jetzt und tun dann nichts.

## 0.1.3 (20.11.2026)

- Sensorsuche in Schritten: am Sender brach die Suche mit vielen Sensoren mit «Max instructions count reached» ab.
  Die Kennung wird jetzt einmal nach AppID-Bereich indiziert, je Aufruf werden höchstens 5 Sensoren gelesen,
  zugewiesen wird im letzten Schritt.
  Der Knopf «Suchen» im Menü startet die Suche; das Ergebnis erscheint als Hinweis auf der Anzeige.
- 640 × 360: Name der Flugphase in der Kachel «Flugzeit» gekürzt (überlappte bei langen Namen).

## 0.1.2 (20.11.2026)

- Automatische Sensorzuordnung nach der gemeinsamen Kennung (AppID + Teilwert, `kennung.lua`, nur während der Suche
  geladen): Rangfolge je Feld, der Name zählt nicht mehr. Mehrere passende Sensoren: gültiger Wert vor niedrigster
  Instanz vor niedrigster Physical ID, Hinweis im Menü. Ohne Teilwert entscheidet bei gepackten AppIDs die Einheit.
  «Kraftstoff» (0x0600) in mAh gilt als Verbrauch. Name und Einheit nur noch als Rückfall für Sensoren ohne Kennung.
- Menü: unter jedem zugewiesenen Sensor Physical ID und AppID.

## 0.1.1 (19.11.2026)

- Ansagen: Warnung und Alarm je Akku und beim Empfang mit eigener Sprachdatei («…_tief», «…_alarm»); Höhe,
  Flugzeit und «Flug gespeichert» mit Ansage vor der Zahl. Liste der 17 Ansagen in `docs/Sprachansagen.md`.
- Sprachansagen als WAV, deutsch und englisch (17 je Sprache, `src/segler/audio/`).
- Anleitung deutsch (PDF) und englisch (Manual), Paket für die FrSky Suite und ZIP zum Teilen.

## 0.1.0 (19.11.2026)

- Erste Fassung nach dem freigegebenen Konzept (19.11.2026): drei Seiten Flug, Elektrik, Flüge; für Segler und
  E-Segler (Modellart im Menü).
- Seite Flug: drei wählbare Kacheln (Vario mit Balken, Mittel 20 s und Höchstwert; Höhe mit Höchst- und
  Ausklinkhöhe; Flugzeit mit Zeit der Flugphase und Motorlaufzeit), Verlauf 1/2/5 min (Vario oder Höhe) mit
  Thermik-Schwelle, Leiste unten wählbar.
- Ausklinkhöhe automatisch je Startart: Schleppkupplung (SH), Motor aus (SF) beim E-Segler, sonst höchster Punkt.
  Ansage der Ausklinkhöhe, Ansage «Thermik» ab einstellbarem Steigen, Höhe auf Schalter (SG) und in Intervallen.
- Akkus bis 3 (Empfänger, Antrieb, Akku): Zellensensor mit Balken je Zelle oder nur Gesamtspannung mit einem
  Balken und Ø Zelle; ohne eingestellte Zellenzahl kein Schätzen, sondern Hinweis «Zellenzahl einstellen».
  Akku-% vom Regler, aus Verbrauch und Kapazität oder aus der Spannung je Akkuart (LiPo, LiFe, NiMH).
- Je überwachtem Wert zwei Schwellen (Höhe, Zelle, Antriebsakku-%, Empfang), Zellenunterschied, Startsperre,
  Stumm-Schalter.
- Flugliste (bis 40 Flüge) mit Gesamtwerten, Detailfenster mit Zeit je Flugphase, jeder Flug einzeln löschbar.
- Deutsch und englisch, alle Displaygrössen. Ansagen als WAV folgen (bis dahin Ton plus Zahl).
