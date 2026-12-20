-- Glider: Liste aller Einstellungen (für Menü, Werkwerte und Speicher). Wird nur bei Bedarf geladen und wieder
-- freigegeben. Eine Einstellung steht nur hier: Menü, Prüfung und Speichern richten sich nach dieser Liste.
-- Art: q = Quelle (Sensor, Kanal, Schalter), z = Zahl, b = Ja/Nein, w = Auswahl, t = Text.
-- Jeder Text steht in zwei Sprachen: { "deutsch", "english" }. Ein einfacher Text gilt für beide.
-- q: { name, "q", Text }
-- z: { name, "z", Text, Werkwert, min, max, Kommastellen, Einheit, Schritt }. Zahlen mit Kommastellen sind als ganze
--    Zahl gespeichert (Kommastellen 2: 350 bedeutet 3,50).
-- b: { name, "b", Text, Werkwert }
-- w: { name, "w", Text, Werkwert, { { "Text", 1 }, { "Text", 2 } } }
-- t: { name, "t", Text, Werkwert } (höchstens 12 Zeichen)
-- Werkwerte nach dem freigegebenen Konzept vom 19.11.2026. Zellgrenzen setzt die Akkuart (ART_GRENZE).
local M = {}

local POS = { { { "oben", "up" }, 1 }, { { "Mitte", "middle" }, 2 }, { { "unten", "down" }, 3 } }
local ROLLE = { { { "Empfänger", "Receiver" }, 1 }, { { "Antrieb", "Motor" }, 2 }, { { "Akku", "Battery" }, 3 } }
local ART = { { "LiPo", 1 }, { "LiFe", 2 }, { "NiMH", 3 } }
local ZELLEN = { { { "automatisch", "automatic" }, 0 } }
for i = 1, 12 do ZELLEN[i + 1] = { i .. "S", i } end
local KACHEL = { { "Vario", 1 }, { { "Höhe", "Altitude" }, 2 }, { { "Flugzeit", "Flight time" }, 3 },
  { { "Antriebsakku", "Motor battery" }, 4 }, { { "Empfängerakku", "Receiver battery" }, 5 },
  { { "Empfang", "Link" }, 6 }, { { "Geschwindigkeit", "Speed" }, 7 },
  { { "Thermik-Gewinn", "Thermal gain" }, 8 } }
local LEISTE = { { { "leer", "empty" }, 0 } }
for i, k in ipairs(KACHEL) do LEISTE[i + 1] = k end
-- Kopfleiste (0.10.0): Codes wie in kopf.lua, in allen Luas gleich und nie umnummeriert. Glider hat keinen Turbinen-/
-- Governor-Status (Code 4); eigene Pillen 10/11 = Schalter 1/2 aus der Gruppe «Schalter».
local KOPF_P = { { { "aus", "off" }, 0 }, { { "Zustand", "State" }, 1 }, { { "Flugphase", "Flight mode" }, 2 },
  { { "Motor (E-Segler)", "Motor (e-glider)" }, 3 }, { { "Schalter 1", "Switch 1" }, 10 },
  { { "Schalter 2", "Switch 2" }, 11 } }
local KOPF_F = { { { "aus", "off" }, 0 }, { "VFR", 1 }, { "RSSI", 2 }, { "LQ", 3 },
  { { "Empfängerakku", "Receiver battery" }, 4 }, { { "Senderakku", "Radio battery" }, 5 },
  { { "Empfangsbalken", "Signal bars" }, 6 }, { { "Flugzeit", "Flight time" }, 7 }, { { "Uhrzeit", "Clock" }, 8 },
  { { "Modellname", "Model name" }, 9 }, { { "Flugnummer", "Flight number" }, 10 } }

-- Akkuart: Zelle Warnung, Alarm, Balken leer, Balken voll (in 0,01 V). Wechselt man im Menü die Art, setzt das Menü
-- die Grenzen dieses Akkus auf die Werte der Art.
M.ART_GRENZE = { { 350, 330, 330, 420 }, { 310, 290, 280, 360 }, { 115, 105, 100, 145 } }

M.gruppen = {
  -- Gruppenfolge wie in allen Luas (30.11.2026, Linie 20.12.2026): Sensoren › eigene › Grenzwerte › Warnungen ›
  -- Alarm auch bei … aus › Schalter › Ansagen › Felder und Skalen › Anzeige. Nur die Menüfolge; die Speicherfolge steht
  -- in M.folge und bleibt.
  { { "Sensoren", "Sensors" }, {
    { "hoehe", "q", { "Höhe", "Altitude" } },
    { "vario", "q", "Vario" },
    { "rssi", "q", { "RSSI/LQ (ohne VFR)", "RSSI/LQ (without VFR)" } },   -- 0.10.2: «Empfang» ist VFR, wenn vorhanden
    { "rssi2", "q", { "RSSI 900 (2. Band)", "RSSI 900 (2nd band)" } },   -- 0.7.2 (Issue #1): TD-Empfänger, zwei Bänder
    { "vfr", "q", "VFR 2.4" },
    { "vfr2", "q", { "VFR 900 (2. Band)", "VFR 900 (2nd band)" } },
    { "rxvfr", "q", "RX VFR" },
    { "speed", "q", { "Geschwindigkeit", "Speed" } },
  } },
  { { "Modell", "Model" }, {
    { "modell", "w", { "Modellart", "Model type" }, 1, { { { "Segler", "Glider" }, 1 }, { { "E-Segler", "E-glider" }, 2 } } },
  } },
  { { "Akkus", "Batteries" }, {
    { "a1", "q", { "Akku 1 Sensor", "Battery 1 sensor" } },
    { "a1Rolle", "w", { "Akku 1 ist", "Battery 1 is" }, 1, ROLLE },
    { "a1S", "w", { "Akku 1 Zellen", "Battery 1 cells" }, 0, ZELLEN },
    { "a1Typ", "w", { "Akku 1 Art", "Battery 1 type" }, 2, ART, art = 1 },
    { "z1Warn", "z", { "Akku 1 Zelle Warn. unter", "Batt. 1 cell warn below" }, 310, 0, 500, 2, " V" },
    { "z1Alarm", "z", { "Akku 1 Zelle Alarm unter", "Batt. 1 cell alarm below" }, 290, 0, 500, 2, " V" },
    { "a2", "q", { "Akku 2 Sensor", "Battery 2 sensor" } },
    { "a2Rolle", "w", { "Akku 2 ist", "Battery 2 is" }, 2, ROLLE },
    { "a2S", "w", { "Akku 2 Zellen", "Battery 2 cells" }, 0, ZELLEN },
    { "a2Typ", "w", { "Akku 2 Art", "Battery 2 type" }, 1, ART, art = 2 },
    { "z2Warn", "z", { "Akku 2 Zelle Warn. unter", "Batt. 2 cell warn below" }, 350, 0, 500, 2, " V" },
    { "z2Alarm", "z", { "Akku 2 Zelle Alarm unter", "Batt. 2 cell alarm below" }, 330, 0, 500, 2, " V" },
    { "a3", "q", { "Akku 3 Sensor", "Battery 3 sensor" } },
    { "a3Rolle", "w", { "Akku 3 ist", "Battery 3 is" }, 3, ROLLE },
    { "a3S", "w", { "Akku 3 Zellen", "Battery 3 cells" }, 0, ZELLEN },
    { "a3Typ", "w", { "Akku 3 Art", "Battery 3 type" }, 1, ART, art = 3 },
    { "z3Warn", "z", { "Akku 3 Zelle Warn. unter", "Batt. 3 cell warn below" }, 350, 0, 500, 2, " V" },
    { "z3Alarm", "z", { "Akku 3 Zelle Alarm unter", "Batt. 3 cell alarm below" }, 330, 0, 500, 2, " V" },
    { "zDiff", "z", { "Zellenunterschied über", "Cell difference above" }, 15, 0, 100, 2, " V" },
    { "pQuelle", "w", { "Antrieb: Akku-% aus", "Motor: battery % from" }, 1,
      { { { "Regler-Sensor", "ESC sensor" }, 1 }, { { "Verbrauch + Kapazität", "Used + capacity" }, 2 },
        { { "Spannung", "Voltage" }, 3 } } },
    { "aProz", "q", { "Antrieb: Akku-% Sensor", "Motor: battery % sensor" } },
    { "aMah", "q", { "Antrieb: Verbrauch", "Motor: consumption" } },
    { "aStrom", "q", { "Antrieb: Strom", "Motor: current" } },
    { "kap", "z", { "Antrieb: Kapazität", "Motor: capacity" }, 0, 0, 20000, 0, " mAh", 50 },
  } },
  { { "Startart und Ausklinkhöhe", "Launch and release height" }, {
    { "akQuelle", "w", { "Ausklinkhöhe aus", "Release height from" }, 1,
      { { { "automatisch", "automatic" }, 1 }, { { "Schleppkupplung", "Tow release" }, 2 },
        { { "Motor aus", "Motor off" }, 3 }, { { "höchster Punkt", "highest point" }, 4 } } },
    { "swSchlepp", "q", { "Schleppkupplung", "Tow release" } },
    { "schleppPos", "w", { "Ausgeklinkt bei", "Released at" }, 3, POS },
    { "swMotor", "q", { "Motor aus (Schalter)", "Motor off (switch)" } },
    { "motorPos", "w", { "Motor aus bei", "Motor off at" }, 1, POS },
    { "gas", "q", { "Gas (Geber oder Kanal)", "Throttle (control/ch.)" } },
    { "gasInv", "b", { "Gas umkehren", "Reverse throttle" }, false },          -- 0.7.1: Gas Reverse (Vollgas = Knüppel hinten)
    { "gasAb", "z", { "Motor läuft ab Gas", "Motor runs from throttle" }, 10, 0, 100, 0, " %" },
    { "sinkS", "z", { "Höchster Punkt nach Sinken", "Highest point after sink" }, 3, 1, 10, 0, " s" },
  } },
  { { "Flug erkennen", "Flight detection" }, {
    { "startH", "z", { "Flug beginnt ab Höhe", "Flight starts above" }, 10, 1, 100, 0, " m" },
    { "endH", "z", { "Flug endet unter Höhe", "Flight ends below" }, 5, 0, 50, 0, " m" },
    { "ruhigS", "z", { "und ruhig während", "and calm for" }, 10, 3, 60, 0, " s" },
    { "minS", "z", { "Kürzere Flüge weglassen", "Skip flights shorter" }, 30, 0, 300, 0, " s", 5 },
  } },
  { { "Thermik", "Thermal" }, {
    { "thAb", "z", { "Ansage ab Steigen", "Announce from climb" }, 10, 1, 50, 1, " m/s" },
    { "thS", "z", { "während", "for" }, 3, 1, 10, 0, " s" },
    { "thRuhe", "z", { "danach Ruhe", "then quiet for" }, 30, 10, 300, 0, " s", 5 },
  } },
  { { "Grenzwerte (0 = aus)", "Limits (0 = off)" }, {
    { "hWarn", "z", { "Höhe Warnung über", "Altitude warning above" }, 0, 0, 2000, 0, " m", 10 },
    { "hAlarm", "z", { "Höhe Alarm über", "Altitude alarm above" }, 0, 0, 2000, 0, " m", 10 },
    { "pWarn", "z", { "Antrieb % Warn. unter", "Motor % warning below" }, 30, 0, 100, 0, " %" },
    { "pAlarm", "z", { "Antrieb % Alarm unter", "Motor % alarm below" }, 20, 0, 100, 0, " %" },
    { "rssiWarn", "z", { "Empfang Warnung unter", "Link warning below" }, 0, 0, 100, 0 },
    { "rssiAlarm", "z", { "Empfang Alarm unter", "Link alarm below" }, 0, 0, 100, 0 },
    { "vfrW", "z", { "VFR Warnung unter (je Band)", "VFR warning below (per band)" }, 70, 0, 100, 0, " %" },
    { "vfrA", "z", { "RX VFR Alarm unter", "RX VFR alarm below" }, 50, 0, 100, 0, " %" },
  } },
  { { "Warnungen", "Warnings" }, {
    { "ansage", "b", { "Ton und Ansage bei Alarm", "Sound and voice on alarm" }, true },
    { "warnAnsage", "b", { "Warnung auch ansagen", "Announce warnings too" }, false },
    { "zahl", "b", { "Wert mit ansagen", "Announce value" }, true },
    { "vibration", "b", { "Vibration bei Alarm", "Vibration on alarm" }, true },
    { "pause", "z", { "Wiederholung alle", "Repeat every" }, 30, 5, 600, 0, " s", 5 },
    { "sperre", "z", { "Startsperre", "Start delay" }, 10, 0, 120, 0, " s" },
    { "stumm", "q", { "Stumm (Schalter)", "Mute (switch)" } },
  } },
  -- 0.4.0: je Grenzwert-Alarm, ob er auch kommt, solange «Motor aus (Schalter)» auf «Motor aus bei» steht. Standard ja
  -- (Regel «Alarme trotz Motor-aus-Schalter», Lua-Studio-Format 2, 3.5). Aus = Ton, Ansage, Vibration und Meldung
  -- schweigen nur, solange der Motor aus ist; die Farbe zeigt den Wert weiter.
  { { "Alarm auch bei Motor aus", "Alarm also with motor off" }, {
    { "hMot", "b", { "Höhe", "Altitude" }, true },
    { "pMot", "b", { "Antrieb %", "Motor %" }, true },
    { "rMot", "b", { "Empfang", "Link" }, true },
    { "z1Mot", "b", { "Akku 1 Zelle", "Battery 1 cell" }, true },
    { "z2Mot", "b", { "Akku 2 Zelle", "Battery 2 cell" }, true },
    { "z3Mot", "b", { "Akku 3 Zelle", "Battery 3 cell" }, true },
    { "dMot", "b", { "Zellenunterschied", "Cell difference" }, true },
  } },
  { { "Schalter", "Switches" }, {
    { "sw1", "q", { "Schalter 1", "Switch 1" } },
    { "sw1Name", "t", { "Schalter 1 Name", "Switch 1 name" }, "" },
    { "sw1Inv", "b", { "Schalter 1 umkehren", "Switch 1 invert" }, false },
    { "sw2", "q", { "Schalter 2", "Switch 2" } },
    { "sw2Name", "t", { "Schalter 2 Name", "Switch 2 name" }, "" },
    { "sw2Inv", "b", { "Schalter 2 umkehren", "Switch 2 invert" }, false },
  } },
  { { "Ansagen", "Announcements" }, {
    { "ansAk", "b", { "Ausklinkhöhe ansagen", "Announce release height" }, true },
    { "ansTh", "b", { "Thermik ansagen", "Announce thermal" }, true },
    { "swHoehe", "q", { "Höhe ansagen (Schalter)", "Announce alt. (switch)" } },
    { "hoeheAlle", "z", { "Höhe ansagen alle", "Announce alt. every" }, 0, 0, 600, 0, " s", 10 },
    { "zeitAlle", "z", { "Flugzeit ansagen alle", "Announce time every" }, 0, 0, 30, 0, " min" },
  } },
  -- Linie (Konzept Abschnitt 6): Startseite, Kacheln, Verlauf, Leiste unten und Vario-Skala in eigener Gruppe vor Anzeige
  { { "Felder und Skalen", "Fields and scales" }, {
    { "startSeite", "w", { "Startseite", "Start page" }, 1, { { "1", 1 }, { "2", 2 }, { "3", 3 } } },
    { "k1", "w", { "Kachel 1", "Tile 1" }, 1, KACHEL },
    { "k2", "w", { "Kachel 2", "Tile 2" }, 2, KACHEL },
    { "k3", "w", { "Kachel 3", "Tile 3" }, 3, KACHEL },
    { "verlauf", "w", { "Verlauf", "History" }, 1,
      { { { "aus", "off" }, 0 }, { "Vario", 1 }, { { "Höhe", "Altitude" }, 2 } } },
    { "verlaufMin", "w", { "Verlauf Dauer", "History length" }, 2,
      { { "1 min", 1 }, { "2 min", 2 }, { "5 min", 5 } } },
    { "l1", "w", { "Leiste unten Feld 1", "Bottom bar field 1" }, 5, LEISTE },
    { "l2", "w", { "Leiste unten Feld 2", "Bottom bar field 2" }, 4, LEISTE },
    { "l3", "w", { "Leiste unten Feld 3", "Bottom bar field 3" }, 6, LEISTE },
    { "skala", "z", { "Vario-Skala ±", "Vario scale ±" }, 5, 2, 10, 0, " m/s" },
  } },
  { { "Anzeige", "Display" }, {
    { "sprache", "w", "Sprache / Language", 0,
      { { { "wie der Sender", "as the radio" }, 0 }, { "Deutsch", 1 }, { "English", 2 } } },
    { "design", "w", { "Design", "Theme" }, 0,
      { { { "Wie Funke", "Like radio" }, 0 }, { { "Hell", "Light" }, 1 }, { { "Dunkel", "Dark" }, 2 } } },
    -- Kopfleiste (0.10.0): links bis 3 Pillen, rechts bis 3 Felder, Seitenzähler immer (kopf.lua)
    { "kp1", "w", { "Kopfleiste Pille 1", "Header pill 1" }, 1, KOPF_P },
    { "kp2", "w", { "Kopfleiste Pille 2", "Header pill 2" }, 2, KOPF_P },
    { "kp3", "w", { "Kopfleiste Pille 3", "Header pill 3" }, 3, KOPF_P },
    { "kf1", "w", { "Kopfleiste Feld 1", "Header field 1" }, 1, KOPF_F },
    { "kf2", "w", { "Kopfleiste Feld 2", "Header field 2" }, 7, KOPF_F },
    { "kf3", "w", { "Kopfleiste Feld 3", "Header field 3" }, 0, KOPF_F },
  } },
}

-- Text in der Sprache sp (1 = Deutsch, 2 = English).
function M.text(t, sp)
  if type(t) == "table" then return t[sp] or t[1] end
  return t
end

-- Reihenfolge im Speicher. Ethos speichert Quellen nach Reihenfolge, nicht nach Namen:
-- neue Einstellungen kommen immer ANS ENDE dieser Liste, nie dazwischen. Jede Einstellung aus M.gruppen steht hier.
M.folge = {
  "hoehe", "vario", "rssi", "speed", "a1", "a2", "a3", "aProz", "aMah", "aStrom",
  "swSchlepp", "swMotor", "gas", "sw1", "sw2", "swHoehe", "stumm",
  "modell", "a1Rolle", "a1S", "a1Typ", "z1Warn", "z1Alarm", "a2Rolle", "a2S", "a2Typ", "z2Warn", "z2Alarm",
  "a3Rolle", "a3S", "a3Typ", "z3Warn", "z3Alarm", "zDiff", "pQuelle", "kap",
  "hWarn", "hAlarm", "pWarn", "pAlarm", "rssiWarn", "rssiAlarm",
  "akQuelle", "schleppPos", "motorPos", "gasAb", "sinkS", "startH", "endH", "ruhigS", "minS",
  "thAb", "thS", "thRuhe", "sw1Name", "sw1Inv", "sw2Name", "sw2Inv",
  "ansAk", "ansTh", "hoeheAlle", "zeitAlle",
  "ansage", "warnAnsage", "zahl", "vibration", "pause", "sperre",
  "sprache", "startSeite", "k1", "k2", "k3", "verlauf", "verlaufMin", "l1", "l2", "l3", "skala",
  "hMot", "pMot", "rMot", "z1Mot", "z2Mot", "z3Mot", "dMot",                     -- 0.4.0, Speicher-FORMAT 2
  "gasInv",                                                                         -- 0.7.1 (nur Datei, Speicher unverändert)
  "rssi2", "vfr", "vfr2", "rxvfr", "vfrW", "vfrA",   -- 0.7.2: Quellen ans Ende (Speicher-FORMAT 4), Schwellen in der Datei
  "design",                                                                         -- 0.8.0 (nur Datei, Speicher unverändert)
  "kp1", "kp2", "kp3", "kf1", "kf2", "kf3",                                         -- 0.10.0 Kopfleiste (nur Datei)
}

-- Kennung des Speicherformats: erhöhen, wenn sich die Reihenfolge der Quellen in M.folge doch einmal ändert.
-- 2 (0.4.0): «Alarm auch bei Motor aus» am Ende von M.folge. Die Quellen im Widget-Speicher sind unverändert, darum
-- liest das Lua FORMAT 1 (0.3.x) weiter ohne Verlust; die neuen Ja/Nein-Werte stehen mit Namen in daten/ (fehlen = ja).
-- 3 (0.6.0): Wahl «Studio-Layout» als Text NACH «ende» (Pfad oder ""). FORMAT 1/2 lesen weiter ohne Verlust, Wahl = auto.
-- 4 (0.7.2): vier Quellen (RSSI 900, VFR 2.4, VFR 900, RX VFR) nach den bisherigen 17. FORMAT 1–3 liest das Lua mit
-- 17 Quellen weiter ohne Verlust; die neuen sind danach leer.
-- 5 (0.10.2): Merker «RSSI wurde von der Suche eingetragen» (Zahl 0 bis 3: 1 = RSSI, 2 = RSSI 900) als letzter Wert NACH
-- «studio». FORMAT 1–4 lesen weiter ohne Verlust; der Merker gilt dort als gesetzt (beim Einrichten und bei «Suchen» darf VFR eingetragen werden).
-- 6 (0.11.0, Speicher-Linie 20.12.2026): im Widget-Speicher nur noch fmt, die 14 Sensorfelder (Reihenfolge wie bisher,
-- ohne die Kanal- und Schalterfelder) und ende. Kanal- und Schalterfelder (Q_DATEI), Studio-Wahl und Merker stehen in
-- der Datei des Modells. FORMAT 1–5 lesen weiter ohne Verlust (17 bzw. 21 Quellen, studio, auto).
M.FORMAT = 6
local FORMAT_ALT = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }
local Q_ALT = 17

-- Kanal- und Schalterfelder: in der Datei als q_<name>=<category>,<member>,<options>, ein Telemetriesensor ausnahmsweise
-- als q_<name>=n:<Name>, nicht gewählt q_<name>= (leer). Gelesen über system.getSource (Speicher-Linie 20.12.2026).
local Q_DATEI = { swSchlepp = true, swMotor = true, gas = true, sw1 = true, sw2 = true, swHoehe = true, stumm = true }
M.Q_DATEI = Q_DATEI

-- Feld zu einem Namen (Verzeichnis einmal aufbauen: Ethos begrenzt die Befehle je Aufruf).
local INDEX = nil
function M.feld(name)
  if INDEX == nil then
    INDEX = {}
    for _, g in ipairs(M.gruppen) do
      for _, f in ipairs(g[2]) do INDEX[f[1]] = f end
    end
  end
  return INDEX[name]
end

function M.standard()
  local c = {}
  for _, g in ipairs(M.gruppen) do
    for _, f in ipairs(g[2]) do
      if f[2] ~= "q" then c[f[1]] = f[4] end
    end
  end
  return c
end

local function istQuelle(v)
  local t = type(v)
  if not (t == "userdata" or (t == "table" and type(v.value) == "function")) then return false end
  if CATEGORY_NONE then
    local ok, k = pcall(v.category, v)
    if ok and k == CATEGORY_NONE then return false end
  end
  return true
end
M.istQuelle = istQuelle

-- Freitext (Schalternamen): nur Buchstaben, Ziffern, Leerzeichen, Punkt, Bindestrich, Umlaute; höchstens 12 Zeichen.
function M.textWert(v)
  if type(v) ~= "string" then return "" end
  v = v:gsub("[^%w %.%-\128-\255]", ""):gsub("^%s+", ""):gsub("%s+$", "")
  if #v > 12 then
    local n = 12
    while n > 0 and v:byte(n + 1) and v:byte(n + 1) >= 128 and v:byte(n + 1) < 192 do n = n - 1 end
    v = v:sub(1, n)
  end
  return v
end

-- Gespeicherten Wert prüfen; passt er nicht, gilt der Wert ab Werk.
local function pruefe(f, v)
  local art = f[2]
  if art == "q" then
    if istQuelle(v) then return v end
    return nil
  elseif art == "b" then
    if type(v) == "boolean" then return v end
  elseif art == "t" then
    if type(v) == "string" then return M.textWert(v) end
  elseif art == "z" then
    if type(v) == "number" and v == v and v >= f[5] and v <= f[6] then return math.floor(v) end
  elseif art == "w" then
    if type(v) == "number" then
      for _, a in ipairs(f[5]) do
        if a[2] == v then return v end
      end
    end
  end
  return f[4]
end

-- Speicher (gemessen 26.1.2): der Widget-Speicher fasst rund 256 Byte und arbeitet nach Reihenfolge. Darum nur die
-- Sensorfelder dorthin (mit Rahmen fmt/ende), alles andere in die Datei daten/<Modell>.txt nach Namen.
-- quellen(true): alle Quellen wie bis FORMAT 5 (21, zum Lesen alter Speicher); quellen(): nur Sensorfelder (FORMAT 6).
local QUELLEN, Q_ALLE   -- einmal gebaut (M.folge ändert sich nie), spart je Lesen/Schreiben rund 1'000 Befehle (0.9.2)
local function quellen(alle)
  if alle and Q_ALLE then return Q_ALLE end
  if not alle and QUELLEN then return QUELLEN end
  local r = {}
  for _, name in ipairs(M.folge) do
    local f = M.feld(name)
    if f and f[2] == "q" and (alle or not Q_DATEI[name]) then r[#r + 1] = name end
  end
  if alle then Q_ALLE = r else QUELLEN = r end
  return r
end

-- Kanal-/Schalterfeld als Text für die Datei ("" = nicht gewählt oder nicht lesbar).
local function ganz(x)
  return type(x) == "number" and x == x and x == math.floor(x) and x > -1e9 and x < 1e10
end
local function quelleText(q)
  if not istQuelle(q) then return "" end
  local okC, cat = pcall(q.category, q)
  if not okC then return "" end
  if CATEGORY_TELEMETRY_SENSOR ~= nil and cat == CATEGORY_TELEMETRY_SENSOR then
    local okN, n = pcall(q.name, q)
    if okN and type(n) == "string" and n ~= "" and n ~= "---" then return "n:" .. (n:gsub("[\r\n]", "")) end
    return ""
  end
  local okM, m = pcall(q.member, q)
  local okO, o = pcall(q.options, q)
  if not (okM and okO) then return "" end
  if o == nil then o = 0 end
  if not (ganz(cat) and ganz(m) and ganz(o)) then return "" end
  return string.format("%.0f,%.0f,%.0f", cat, m, o)
end

-- Kanal-/Schalterfeld aus der Datei: Quelle oder nil. Ein Fehlgriff liefert in Ethos nie nil, sondern eine Quelle mit
-- Namen «---» (Sensoren, Schalter) oder leerem Namen (Kanäle): dann gilt das Feld als nicht gewählt.
local function quelleLies(v)
  if type(v) ~= "string" or v == "" or not (system and system.getSource) then return nil end
  local arg
  local n = v:match("^n:(.+)$")
  if n then
    arg = n
  else
    local c, m, o = v:match("^(%-?%d+),(%-?%d+),(%-?%d+)$")
    if not c then return nil end
    arg = { category = tonumber(c), member = tonumber(m), options = tonumber(o) }
  end
  local ok, q = pcall(system.getSource, arg)
  if not ok or not istQuelle(q) then return nil end
  local okN, nm = pcall(q.name, q)
  if not okN or type(nm) ~= "string" or nm == "" or nm == "---" then return nil end
  return q
end
M.quelleText, M.quelleLies = quelleText, quelleLies

-- Dateiname zum aktuellen Modell (Ordner und Name, nur Buchstaben, Ziffern, _ und -).
function M.datei()
  local ok, p = pcall(model.path)
  if not ok or type(p) ~= "string" or p == "" then
    local ok2, n = pcall(model.name)
    p = (ok2 and type(n) == "string" and n ~= "") and n or "modell"
  end
  p = p:gsub("%.bin$", ""):gsub("[^%w%-]", "_")
  return "daten/" .. p .. ".txt"
end

-- Datei ganz lesen (Ethos liest nur in Stücken), höchstens 24 KB (Flugliste bis 40 Flüge).
local function liesDatei(pfad)
  local ok, f = pcall(io.open, pfad, "r")
  if not ok or not f then return nil end
  local teile, n = {}, 0
  while n < 24576 do
    local ok2, s = pcall(f.read, f, 512)
    if not ok2 or type(s) ~= "string" or s == "" then break end
    teile[#teile + 1] = s
    n = n + #s
  end
  pcall(f.close, f)
  return table.concat(teile)
end

-- Ein Flug als Text: t,art,ak,hmax,vmax,vmin,mot,rxmin;Phase:s|Phase:s
-- art: 0 unbekannt, 1 Schlepp, 2 Motor, 3 Hand/Winde. Fehlende Werte als leeres Feld.
local function zz(x, d)
  if type(x) ~= "number" or x ~= x then return "" end
  return string.format("%." .. (d or 0) .. "f", x)
end
function M.flugText(f)
  local t = table.concat({ zz(f.t), zz(f.art), zz(f.ak, 1), zz(f.hmax, 1), zz(f.vmax, 2), zz(f.vmin, 2), zz(f.mot),
    zz(f.rxmin, 2) }, ",")
  local ph = {}
  for _, p in ipairs(f.ph or {}) do
    if type(p[1]) == "string" and type(p[2]) == "number" then
      ph[#ph + 1] = M.textWert(p[1]):gsub("[,;|:]", "") .. ":" .. zz(p[2])
    end
  end
  return t .. ";" .. table.concat(ph, "|")
end

local function zahlOder(s, lo, hi)
  local x = tonumber(s)
  if x and x == x and x >= lo and x <= hi then return x end
  return nil
end
function M.flugLies(s)
  if type(s) ~= "string" then return nil end
  local a, b = s:match("^([^;]*);?(.*)$")
  local f = {}
  local teile = {}
  for x in (a .. ","):gmatch("([^,]*),") do teile[#teile + 1] = x end
  f.t = zahlOder(teile[1], 0, 360000)
  if f.t == nil then return nil end
  f.art = zahlOder(teile[2], 0, 3) or 0
  f.ak = zahlOder(teile[3], -500, 10000)
  f.hmax = zahlOder(teile[4], -500, 10000)
  f.vmax = zahlOder(teile[5], -100, 100)
  f.vmin = zahlOder(teile[6], -100, 100)
  f.mot = zahlOder(teile[7], 0, 360000)
  f.rxmin = zahlOder(teile[8], 0, 100)
  f.ph = {}
  for n, sek in (b or ""):gmatch("([^|:]+):([%d%.]+)") do
    local x = zahlOder(sek, 0, 360000)
    if x and #f.ph < 8 then f.ph[#f.ph + 1] = { n, x } end
  end
  return f
end

-- Einstellungen lesen. Gibt true zurück, wenn schon etwas gespeichert war (sonst läuft die automatische Suche).
function M.lies(w, nurDatei)
  local c = M.standard()
  w.cfg = c
  local gefunden = false
  local altSp = false                               -- älteres Format im Widget-Speicher: es gilt vor der Datei
  if not nurDatei and storage and storage.read then
    local function hol(name)
      local ok, v = pcall(storage.read, name)
      if ok then return v end
      return nil
    end
    local fmt = hol("fmt")
    if FORMAT_ALT[fmt] then
      -- bis FORMAT 5 alle 21 Quellen (FORMAT 1–3: die ersten 17), ab FORMAT 6 nur die Sensorfelder
      local q = quellen(fmt <= 5)
      local werte = {}
      local nq = fmt <= 3 and Q_ALT or #q
      for i = 1, nq do werte[i] = hol("q" .. i) end
      if hol("ende") == fmt then
        gefunden = true
        for i, name in ipairs(q) do c[name] = istQuelle(werte[i]) and werte[i] or nil end
        w.fmtGelesen = fmt                        -- Test: Speicherformat der Vorversion (Update-Beweis)
        -- Update-Absicherung (Nachtrag 1 A): bis die Datei im neuen Aufbau sicher geschrieben ist, schreibt
        -- M.schreibe weiter FORMAT 5 mit allen Quellen, Studio-Wahl und Merker (w.speicherAlt)
        w.speicherAlt = fmt <= 5 or nil
        if fmt <= 5 then
          altSp = true
          local wahl = fmt >= 3 and hol("studio") or nil
          w.studioWahl = (type(wahl) == "string" and #wahl < 128) and wahl or ""
          -- Merker «RSSI automatisch eingetragen» (ab FORMAT 5, nach «studio»); ältere Formate: gesetzt
          local m = 3
          if fmt >= 5 then m = hol("auto") end
          if type(m) ~= "number" or m ~= m or m < 0 or m > 3 then m = 0 end
          m = math.floor(m)
          w.autoR1, w.autoR2 = m % 2 == 1, m >= 2
        else
          -- ab FORMAT 6 stehen Studio-Wahl und Merker in der Datei (fehlt die Zeile: automatisch bzw. nicht gesetzt)
          w.studioWahl, w.autoR1, w.autoR2 = "", false, false
        end
      else
        print(tostring(w.name) .. ": gespeicherte Sensoren unlesbar, bitte neu zuweisen")
      end
    end
  end
  -- .neu: Rest eines Speicherns, das zwischen Löschen und Umbenennen abbrach (sicheres Speichern, 0.9.2)
  local text = liesDatei(M.datei()) or liesDatei(M.datei() .. ".neu")
  if text then
    gefunden = true
    -- ein zweites Lesen darf nichts doppelt anhängen. Flüge nur als Rohtext merken; der Kern zerlegt sie in
    -- Häppchen über mehrere wakeup (M.flugHappen, Befehlsgrenze 0.9.2)
    w.dauer, w.liste, w.flug, w.listeRoh = {}, {}, nil, {}
    local roh, dauer, floor = w.listeRoh, w.dauer, math.floor
    local IX = INDEX or (M.feld("modell") and INDEX)
    -- Einstellungen zuerst und ohne Umweg über M.feld/pruefe (häufigste Zeilen; Befehlsgrenze read < 5'000, 0.9.2)
    for zeile in text:gmatch("[^\r\n]+") do
      local k, v = zeile:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
      if k then
        local f = IX[k]
        if f then
          local art = f[2]
          if art == "z" then
            local x = tonumber(v)
            if x and x == x and x >= f[5] and x <= f[6] then c[k] = floor(x) else c[k] = f[4] end
          elseif art == "b" then
            c[k] = v == "1"
          elseif art == "t" then
            c[k] = pruefe(f, v)
          elseif art == "w" then
            c[k] = pruefe(f, tonumber(v))
          end
        elseif k == "f" then
          if #roh < 40 then roh[#roh + 1] = v end
        elseif k == "o" then
          w.flug = M.flugLies(v)
          if w.flug then w.flug.offen = true end
        elseif k:sub(1, 2) == "d_" then
          local x = tonumber(v)
          if x and x == x and x > -1e7 and x < 1e7 then dauer[k:sub(3)] = x end
        elseif altSp then
          -- älteres Format im Widget-Speicher (Nachtrag 1 B): dessen Kanäle, Schalter, Studio-Wahl und Merker gelten,
          -- q_/studio/auto der Datei nicht (nach einem Rückweg können sie veraltet sein)
        elseif k:sub(1, 2) == "q_" then
          -- Kanal-/Schalterfeld (ab FORMAT 6)
          local name = k:sub(3)
          if Q_DATEI[name] then c[name] = quelleLies(v) end
        elseif k == "studio" then
          w.studioWahl = (#v < 128) and v or ""
        elseif k == "auto" then
          local m = tonumber(v)
          if m and m == m and m >= 0 and m <= 3 then
            m = math.floor(m)
            w.autoR1, w.autoR2 = m % 2 == 1, m >= 2
          end
        end
      end
    end
  end
  return gefunden
end

-- Sensorfelder in den Widget-Speicher (Ethos ruft das beim Speichern des Modells auf). Sonst nichts (FORMAT 6).
-- Nach dem Lesen eines älteren Formats (w.speicherAlt), bis die Datei im neuen Aufbau sicher geschrieben ist,
-- weiter FORMAT 5 wie bisher: alle 21 Quellen, ende, Studio-Wahl, Merker (Update ohne Verlust, Nachtrag 1 A).
function M.schreibe(w)
  if not (storage and storage.write) then return end
  local c = w.cfg
  local alt = w.speicherAlt == true
  local q = quellen(alt)
  local f = alt and 5 or M.FORMAT
  pcall(storage.write, "fmt", f)
  for i, name in ipairs(q) do
    local v = c[name]
    pcall(storage.write, "q" .. i, istQuelle(v) and v or 0)
  end
  pcall(storage.write, "ende", f)
  if alt then
    pcall(storage.write, "studio", type(w.studioWahl) == "string" and w.studioWahl or "")
    pcall(storage.write, "auto", (w.autoR1 and 1 or 0) + (w.autoR2 and 2 or 0))
  end
end

-- Zahlen, Texte, dauerhafte Werte, Flugliste und laufender Flug in die Datei. Gibt true zurück, wenn geschrieben.
-- Text der Datei in Teilen (Befehlsgrenze): teil 1 und 2 je die Hälfte der Einstellungen (Tabelle z), teil 3 Zähler
-- und Flüge (fertiger Text). Ohne teil alles in einem Aufruf.
function M.zeilen(w, teil, z)
  if teil == 3 then return M.zeilen2(w, z) end
  local c = w.cfg
  local n = #M.folge
  local von, bis = 1, n
  if teil == 1 then bis = n // 3 elseif teil == 2 then von, bis = n // 3 + 1, 2 * n // 3
  elseif teil == 5 then von = 2 * n // 3 + 1 end
  if teil ~= 2 and teil ~= 5 then z = { "# " .. tostring(w.name) .. ": Einstellungen, Flugliste und laufender Flug dieses Modells" } end
  local e = w.cfgEigen                              -- mit Studio-Datei: eigene Werte statt der Studio-Werte
  local folge, IX, n, floor = M.folge, INDEX or (M.feld("modell") and INDEX), #z, math.floor
  for i = von, bis do
    local name = folge[i]
    local f = IX[name]
    if f then
      local art = f[2]
      if art == "q" then
        if Q_DATEI[name] then n = n + 1; z[n] = "q_" .. name .. "=" .. quelleText(c[name]) end
      else
        local v = c[name]
        if e then local x = e[name]; if x ~= nil then v = x end end
        if art == "b" then
          n = n + 1; z[n] = name .. (v and "=1" or "=0")
        elseif art == "t" then
          n = n + 1; z[n] = name .. "=" .. M.textWert(v)
        elseif type(v) == "number" then
          n = n + 1; z[n] = name .. "=" .. string.format("%d", floor(v))
        end
      end
    end
  end
  if teil then return z end
  return M.zeilen2(w, z)
end

function M.zeilen2(w, z)
  -- Studio-Wahl und Merker «RSSI von der Suche eingetragen» (bis FORMAT 5 im Widget-Speicher)
  local wahl = w.studioWahl
  if type(wahl) ~= "string" or #wahl >= 128 then wahl = "" end
  z[#z + 1] = "studio=" .. (wahl:gsub("[\r\n]", ""))
  z[#z + 1] = "auto=" .. ((w.autoR1 and 1 or 0) + (w.autoR2 and 2 or 0))
  local namen = {}
  for k, x in pairs(w.dauer or {}) do
    if type(k) == "string" and type(x) == "number" and x == x then namen[#namen + 1] = k end
  end
  table.sort(namen)
  for _, k in ipairs(namen) do z[#z + 1] = "d_" .. k .. "=" .. string.format("%.2f", w.dauer[k]) end
  -- fertige Flüge ändern sich nicht mehr: Text einmal bauen und am Flug merken (fl.txt, Befehlsgrenze 0.9.2)
  for _, fl in ipairs(w.liste or {}) do
    local t = fl.txt
    if not t then t = M.flugText(fl); fl.txt = t end
    z[#z + 1] = "f=" .. t
  end
  for _, s in ipairs(w.listeRoh or {}) do z[#z + 1] = "f=" .. s end   -- noch nicht zerlegte Flüge unverändert
  if w.flug then z[#z + 1] = "o=" .. M.flugText(w.flug) end
  return table.concat(z, "\n") .. "\n"
end

-- Bis zu n Flüge aus dem Rohtext zerlegen (je wakeup ein Häppchen). Gibt true zurück, wenn alle zerlegt sind.
function M.flugHappen(w, n)
  local roh, L = w.listeRoh, w.liste
  if not roh then return true end
  local i = 0
  while i < n and #roh > 0 do
    local s = table.remove(roh, 1)
    local fl = M.flugLies(s)
    if fl and #L < 40 then fl.txt = s; L[#L + 1] = fl end
    i = i + 1
  end
  if #roh == 0 then w.listeRoh = nil return true end
  return false
end

-- Fertigen Text sicher in die Datei des Modells schreiben (0.9.2): erst <datei>.neu, dann altes löschen und
-- umbenennen (am X18RS überschreibt os.rename nicht). Gibt true zurück, wenn geschrieben.
function M.schreibeText(text)
  if os and os.mkdir then pcall(os.mkdir, "daten") end
  local ziel = M.datei()
  local neu = ziel .. ".neu"
  local ok, f = pcall(io.open, neu, "w")
  if not ok or not f then return false end
  local okw = pcall(f.write, f, text)
  local okc = pcall(f.close, f)
  if not (okw and okc) then pcall(os.remove, neu) return false end
  -- nur löschen, was da ist: Ethos schreibt sonst «f_unlink … failed» ins Log (erstes Speichern)
  local okz, g0 = pcall(io.open, ziel, "r")
  if okz and g0 then pcall(g0.close, g0); pcall(os.remove, ziel) end
  pcall(os.rename, neu, ziel)
  -- Rückgabewert von os.rename ist je Ethos-Version anders: Erfolg daran erkennen, dass die Zieldatei da ist
  local oko, g = pcall(io.open, ziel, "r")
  if not (oko and g) then return false end
  pcall(g.close, g)
  return true
end

-- in einem Aufruf (Mac-Tests und Rückfall); der Kern nimmt die drei Schritte
function M.schreibeDatei(w)
  return M.schreibeText(M.zeilen(w))
end

return M
