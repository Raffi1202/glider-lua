-- Korrekturen aus dem Live-Test (Ethos-Simulator 26.2.0). Ohne Simulator.
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/live-faelle.lua
--  1  Empfang Alarm unter gilt auch für VFR (angezeigter Wert)         2  Gelöschter Sensor: sofort «kein Wert»
--  3  Nach Neuanlage: erste Werte 0 lösen keinen Alarm aus             4  Nachlauf nach Alarm-Ende: kein Ton, keine Ansage
--  5  Mehrere Meldungen auf Englisch                                   6  VFR-Sensor (AppID 0xF010/0xF011) im Feld RSSI
--  7  Suche weist einen schon belegten Sensor nicht ein zweites Mal zu 8  Einzahl-Hinweis nach der Suche
--  9  Thermik-Gewinn nie negativ                                       10 Max/Min eines geleerten Feldes werden zurückgesetzt
UNIT_METER, UNIT_PERCENT, UNIT_DB, UNIT_VOLT, UNIT_SECOND, UNIT_MINUTE = 9, 13, 20, 1, 3, 4
CATEGORY_TELEMETRY_SENSOR = 1
local QUELLEN = {}
local toene, ansagen, vibs = 0, 0, 0
system = { getSources = function() return QUELLEN end, getSource = function() return nil end,
  playFile = function() ansagen = ansagen + 1 end, playNumber = function() end,
  playTone = function() toene = toene + 1 end, playHaptic = function() vibs = vibs + 1 end,
  getLocale = function() return "de" end }
local function sensor(name, id, phys, einheit, wert)
  return { _n = name, _id = id, _p = phys, _e = einheit, _w = wert,
    name = function(s) return s._n end, appId = function(s) return s._id end, subId = function() return 0 end,
    physId = function(s) return s._p end, unit = function(s) return s._e end, value = function(s) return s._w end }
end
local function loesche(s) s._n, s._id, s._w = "---", nil, 0 end        -- so meldet Ethos eine gelöschte Quelle

local K = assert(loadfile("kern.lua"))()
local W, A = assert(K._warnungen), assert(K._ansagen)
local lesen, zahl, NEUQ = assert(K._lesen), assert(K._zahl), assert(K._neuQ)
local pruefe = assert(K._loeschPruefung)
local suche = assert(loadfile("suche.lua"))()
local fehler = 0
local function fall(titel, gut, info)
  print((gut and "OK      " or "FEHLER  ") .. titel .. (info and ("  (" .. info .. ")") or ""))
  if not gut then fehler = fehler + 1 end
end

local function neu(cfg, T)
  local c = { ansage = true, vibration = true, zahl = false, warnAnsage = false, sperre = 0,
    a1Rolle = 2, a2Rolle = 1, a3Rolle = 3 }
  for k, v in pairs(cfg or {}) do c[k] = v end
  return { cfg = c, g = { hAlarm = 2000, rssiAlarm = 80, rssiWarn = 90, vfrA = 50, pAlarm = 20, pWarn = 30, pause = 30,
      z1Alarm = 3.3, z1Warn = 3.5, z2Alarm = 3.3, z2Warn = 3.5, z3Alarm = 3.3, z3Warn = 3.5, thAb = 1.0 },
    T = T or setmetatable({}, { __index = function(_, k) return k end }), v = {}, ak = { {}, {}, {} }, akMin = {},
    meld = {}, aktiv = {}, gst = {}, anQ = {}, sp = 1, un = {}, eh = {}, dz = {}, liste = {} }
end
local function lauf(w, sek, ansage)
  local t = w.t or 0
  for _ = 1, (sek or 3) * 10 do t = t + 0.1 lesen(w) W(w, t) end
  w.t = t
  toene, ansagen, vibs = 0, 0, 0
  if ansage ~= false then A(w, t + 100) end
  return w
end
local function laut() return toene + ansagen + vibs > 0 end

-- 1. Empfang Alarm unter gilt für VFR (angezeigter Wert in %), ohne die Korrektur kam kein roter Alarm
local RSSI = sensor("RSSI", 0xF101, 0, UNIT_DB, 90)
local VFR = sensor("VFR", 0xF010, 0, UNIT_PERCENT, 75)
local w = neu({ rssi = RSSI, vfr = VFR })
lauf(w)
fall("1a) VFR 75 unter Empfang-Alarm 80: roter Alarm, Ton", w.v.st.rssi == 2 and w.stufe == 2 and laut())
VFR._w = 85
w = neu({ rssi = RSSI, vfr = VFR })
lauf(w)
fall("1b) VFR 85 unter Warnung 90, über Alarm 80: nur Warnung", w.v.st.rssi == 1 and w.stufe == 1)
VFR._w = 40
w = neu({ rssi = RSSI, vfr = VFR })
lauf(w)
fall("1c) VFR 40 unter Empfang-Alarm und RX-VFR-Alarm 50: ein Alarm, nicht doppelt",
  w.v.st.rssi == 2 and w.nAktiv == 1, "nAktiv " .. tostring(w.nAktiv))

-- 2. Gelöschter Sensor: sofort kein Wert, kein Alarm, keine Ansage (Feld noch nicht geleert)
VFR._w = 97
local AKKU = sensor("Fuel", 0x0600, 0, UNIT_PERCENT, 80)
w = neu({ rssi = RSSI, vfr = VFR, aProz = AKKU, a1 = sensor("ESC", 0x0B50, 0, UNIT_VOLT, 12.6) })
lauf(w, 2)
fall("2a) vor dem Löschen: kein Alarm", w.stufe == 0)
loesche(VFR) loesche(AKKU)
fall("2b) zahl() einer gelöschten Quelle: nil", zahl(VFR) == nil and zahl(AKKU) == nil)
lauf(w, 3)
fall("2c) gelöscht, Feld noch gesetzt: kein Alarm, keine Ansage, keine Haptik",
  w.stufe == 0 and not laut() and w.v.st.rssi == nil, "stufe " .. tostring(w.stufe))
fall("2d) gelöschter VFR: Empfang fällt auf RSSI zurück (90 dB)", w.v.link == 90 and w.v.linkVfr == false)
local echt = sensor("Alt", 0x0100, 0, UNIT_METER, 0)
fall("2e) echte 0 eines vorhandenen Sensors bleibt 0", zahl(echt) == 0)
local ohneName = { value = function() return 0 end }
fall("2f) Quelle ohne name() (Kanal, Geber): 0 bleibt 0", zahl(ohneName) == 0)

-- 3. Neuer Sensor: erste Werte 0 vor dem ersten Rahmen gelten 3 s lang nicht
local NEU = sensor("VFR", 0xF010, 0, UNIT_PERCENT, 0)
QUELLEN = { NEU }
w = neu({})
w.neuQ, w.sucheQuelle = NEUQ, "hinter"
local n, k = nil, 0
repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
fall("3a) Suche trägt den neuen Sensor ein", w.cfg.vfr == NEU or w.cfg.rxvfr == NEU)
fall("3b) erster Wert 0 gilt nicht", zahl(NEU) == nil)
lauf(w, 3)
fall("3c) kein Alarm auf den ersten 0-Wert", w.stufe == 0 and not laut())
NEUQ[NEU] = os.clock() - 4
fall("3d) nach 3 s gilt 0 wieder (Messwert)", zahl(NEU) == 0)
NEU._w = 60
fall("3e) echter Wert zählt sofort", zahl(NEU) == 60)

-- 4. Nachlauf nach Alarm-Ende (AUS_S = 3 s): Anzeige bleibt, kein Ton/Ansage/Haptik mehr
local H = sensor("Alt", 0x0100, 0, UNIT_METER, 2100)
w = neu({ hoehe = H })
lauf(w)
fall("4a) Höhenalarm: Ansage kommt", w.stufe == 2 and laut())
H._w = 1500
lauf(w, 1, false)
fall("4b) Ursache weg: Meldung läuft noch nach (Anzeige)", w.stufe == 2)
toene, ansagen, vibs = 0, 0, 0
w.g.pause = 0                                                           -- Pause wäre sonst schon der Grund für die Stille
A(w, w.t + 500)
fall("4c) im Nachlauf: keine Ansage, kein Ton, keine Haptik", not laut() and w.stufe == 2)
lauf(w, 4, false)
fall("4d) danach: Meldung weg", w.stufe == 0)
-- Empfang wie beobachtet: «Empfang schwach, 100 %» nach dem Ende
RSSI._w, VFR._w = 90, 70
w = neu({ rssi = RSSI, vfr = VFR }) w.cfg.warnAnsage = true
lauf(w)
VFR._w = 100
lauf(w, 1, false)
toene, ansagen, vibs = 0, 0, 0
w.g.pause = 0
A(w, w.t + 500)
fall("4e) Empfang wieder 100 %: keine Warn-Ansage im Nachlauf", not laut())

-- 5. Englisch: mehrere Meldungen gleichzeitig, jede in der gewählten Sprache
local Ten = assert(loadfile("texte.lua"))()(2)
VFR._w, RSSI._w, H._w = 20, 90, 2100
w = neu({ rssi = RSSI, vfr = VFR, hoehe = H }, Ten)
lauf(w, 3, false)
local mt = w.meldText or ""
fall("5a) Sammelzeile auf Englisch", mt:find("ALTITUDE", 1, true) and mt:find("WEAK SIGNAL", 1, true)
  and not mt:find("HÖHE") and not mt:find("EMPFANG") and not mt:find("SCHWACH"), mt)
local Tde = assert(loadfile("texte.lua"))()(1)
w = neu({ rssi = RSSI, vfr = VFR, hoehe = H }, Tde)
lauf(w, 3, false)
fall("5b) Sammelzeile auf Deutsch", (w.meldText or ""):find("EMPFANG SCHWACH", 1, true) ~= nil, w.meldText)

-- 6. VFR-Sensor (AppID 0xF010/0xF011) im Feld RSSI: Anzeige VFR in %, auch ohne Einheit %
local V6 = sensor("Link", 0xF010, 0, UNIT_DB, 3)                       -- Einheit dB statt %
w = neu({ rssi = V6 })
lesen(w)
fall("6a) AppID 0xF010 im Feld RSSI: als VFR in % (3 %)", w.v.linkVfr == true and w.v.link == 3 and w.v.rssi == nil)
V6._w = -1
lesen(w)
fall("6b) Wert -1 ausserhalb 0 bis 100 %: Strich (nil), nicht «-1 %»", w.v.link == nil and w.v.vfr == nil)
V6._w, V6._id = 250, 0xF011
lesen(w)
fall("6c) Wert 250: Strich", w.v.link == nil)
local R6 = sensor("RSSI", 0xF101, 0, UNIT_DB, 70)
w = neu({ rssi = R6 })
lesen(w)
fall("6d) normales RSSI bleibt dB", w.v.linkVfr == false and w.v.link == 70)

-- 7. Suche: ein Sensor, der schon im Feld RSSI steht, wird nicht noch Akku-% (Befund 3)
local LINK = sensor("RSSI Link", nil, 0, UNIT_PERCENT, 72)            -- DIY-Sensor ohne Kennung, Einheit %
QUELLEN = { LINK }
w = neu({ rssi = LINK })
w.sucheQuelle = "hinter"
n, k = nil, 0
repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
fall("7a) bereits als RSSI gesetzt: nicht zusätzlich Antrieb-Akku-%", w.cfg.aProz == nil, tostring(w.cfg.aProz))
local LINK2 = sensor("RSSI Link", nil, 0, UNIT_PERCENT, 72)           -- anderes Objekt, gleiche Kennung
QUELLEN = { LINK2 }
w = neu({ rssi = LINK })
w.sucheQuelle = "hinter"
n, k = nil, 0
repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
fall("7b) gleiche Kennung (anderes Objekt): ebenfalls nicht doppelt", w.cfg.aProz == nil)
QUELLEN = { LINK }
w = neu({})
w.sucheQuelle = "hinter"
n, k = nil, 0
repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
fall("7c) Sensor in keinem Feld: wird einmal zugewiesen", n == 1, tostring(n))

-- 8. Einzahl
local T = assert(loadfile("texte.lua"))()(1)
fall("8) Einzahl-Texte vorhanden", T.autoSuche1 and T.neuSuche1 and string.format(T.autoSuche1, "1") == "1 Sensor automatisch zugewiesen")

-- 9. Thermik-Gewinn nie negativ (Höhe fällt kurz nach Thermikbeginn)
w = neu({}) w.v.laeuft = false
local th = assert(K._thermik)
local now, h = 0, 100
for i = 1, 60 do
  now, h = now + 0.1, h - 0.5                                           -- Höhe fällt, Vario steigt (Schwelle 1 m/s)
  w.v.vs = 1.5
  th(w, w.cfg, w.v, h, now, 0.1)
end
fall("9a) fallende Höhe nach Thermikbeginn: Gewinn nicht negativ", w.th and w.th.gew ~= nil and w.th.gew >= 0,
  w.th and tostring(w.th.gew))
for i = 1, 30 do now, h = now + 0.1, h + 1 th(w, w.cfg, w.v, h, now, 0.1) end
fall("9b) danach steigend: Gewinn zählt vom Anfang", w.th and w.th.gew and w.th.gew > 0)

-- 10. Max/Min zurücksetzen, wenn das Feld geleert wird; 11. neues Widget ohne Sensoren
local SP = sensor("GSpd", 0x0830, 0, 5, 90)
w = neu({ speed = SP, a1 = sensor("ESC", 0x0B50, 0, UNIT_VOLT, 12.6), rssi = RSSI, vfr = VFR })
w.speedMax, w.rssiMin, w.akMin[1] = 200, 10, 11
loesche(SP)
for _ = 1, 20 do pruefe(w) end
fall("10a) Speed geleert: Maximum zurückgesetzt", w.cfg.speed == nil and w.speedMax == nil)
loesche(VFR) loesche(RSSI)
for _ = 1, 20 do pruefe(w) end
fall("10b) Empfang geleert: Tiefstwert zurückgesetzt", w.rssiMin == nil)
local ESC = w.cfg.a1
loesche(ESC)
for _ = 1, 20 do pruefe(w) end
fall("10c) Akku geleert: Tiefstwert zurückgesetzt", w.cfg.a1 == nil and w.akMin[1] == nil)

io.stdout:write(fehler == 0 and "ERGEBNIS: kein Fehler\n" or ("ERGEBNIS: " .. fehler .. " Fehler\n"))
os.exit(fehler == 0 and 0 or 1)
