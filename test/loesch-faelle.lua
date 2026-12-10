-- Gelöschter Sensor -> Feld im Lua leer (Korrektur 3). Ohne Simulator.
-- Gemessen im Ethos-Simulator 26.2.0: eine gemerkte Quelle eines gelöschten Sensors meldet name() == "---",
-- appId() == nil, value() == 0; fehlt nur das Signal, bleibt name() erhalten.
-- Aufruf im Skriptordner: cd src/glider && lua ../../test/loesch-faelle.lua
UNIT_PERCENT, UNIT_MILLIAMPERE_HOUR, UNIT_AMPERE, UNIT_VOLT, UNIT_METER, UNIT_METER_PER_SECOND, UNIT_DB = 13, 14, 2, 1, 9, 10, 20
CATEGORY_TELEMETRY_SENSOR = 1
local QUELLEN = {}
system = { getSources = function() return QUELLEN end, getSource = function() return nil end,
  playFile = function() end, playNumber = function() end, playTone = function() end, playHaptic = function() end,
  getLocale = function() return "de" end }
local function sensor(name, id, phys, einheit, wert)
  return { _n = name, _id = id, _p = phys, _e = einheit, _w = wert,
    name = function(s) return s._n end, appId = function(s) return s._id end, subId = function() return 0 end,
    physId = function(s) return s._p end, unit = function(s) return s._e end, value = function(s) return s._w end }
end
local function loesche(s) s._n, s._id, s._w = "---", nil, 0 end        -- so meldet Ethos eine gelöschte Quelle
local RSSI = sensor("RSSI", 0xF101, 0, UNIT_DB, 80)
local VFR = sensor("VFR", 0xF010, 0, UNIT_PERCENT, 97)
local HOEHE = sensor("Alt", 0x0100, 4, UNIT_METER, 10)
local SCHALTER = sensor("SF", nil, nil, nil, 0)                        -- Schalter: appId nil, Name «SF»

local K = assert(loadfile("kern.lua"))()
local suche = assert(loadfile("suche.lua"))()
local pruefe = assert(K._loeschPruefung)
local fehler = 0
local function fall(titel, gut, info)
  print((gut and "OK      " or "FEHLER  ") .. titel .. (info and ("  (" .. info .. ")") or ""))
  if not gut then fehler = fehler + 1 end
end
local function neu(cfg)
  local w = { cfg = { a1Rolle = 1, a2Rolle = 2, a3Rolle = 3 } }
  for k, v in pairs(cfg or {}) do w.cfg[k] = v end
  return w
end
local function alle(w) for _ = 1, 30 do pruefe(w) end end             -- ein Feld je Aufruf: ganze Runde
local function sucheLauf(w, quelle, sensoren)
  QUELLEN = sensoren
  w.sucheQuelle = quelle
  local n, k = nil, 0
  repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
  return n
end

-- 1. Gelöschter Telemetriesensor: Feld leer, Merker gelöscht, speichern angefordert
local w = neu({ rssi = RSSI, vfr = VFR, hoehe = HOEHE })
w.autoR1 = true
loesche(RSSI)
alle(w)
fall("gelöschter RSSI: Feld leer", w.cfg.rssi == nil)
fall("gelöschter RSSI: Merker gelöscht", w.autoR1 == false)
fall("gelöschter RSSI: wird gespeichert, Hintergrundsuche darf füllen", w.dateiOffen == true and w.autoOffen == true)
fall("andere Felder bleiben (VFR, Höhe)", w.cfg.vfr == VFR and w.cfg.hoehe == HOEHE)
RSSI._n, RSSI._id, RSSI._w = "RSSI", 0xF101, 80

-- 2. Ein Feld je Prüfung (gedrosselt)
w = neu({ rssi = RSSI, vfr = VFR, hoehe = HOEHE })
loesche(RSSI) loesche(VFR) loesche(HOEHE)
pruefe(w)
local leer = (w.cfg.hoehe == nil and 1 or 0) + (w.cfg.rssi == nil and 1 or 0) + (w.cfg.vfr == nil and 1 or 0)
fall("je Prüfung höchstens ein Feld", leer <= 1, "leer=" .. leer)
alle(w)
fall("nach einer Runde alle drei leer", w.cfg.hoehe == nil and w.cfg.rssi == nil and w.cfg.vfr == nil)
RSSI._n, RSSI._id, RSSI._w = "RSSI", 0xF101, 80
VFR._n, VFR._id, VFR._w = "VFR", 0xF010, 97
HOEHE._n, HOEHE._id, HOEHE._w = "Alt", 0x0100, 10

-- 3. Telemetrieverlust im Flug leert NIE ein Feld (Name bleibt, Wert 0 oder nil, Daten fehlen)
w = neu({ rssi = RSSI, vfr = VFR, hoehe = HOEHE })
RSSI._w, VFR._w, HOEHE._w = 0, nil, nil
alle(w)
fall("Telemetrieverlust: alle Felder bleiben", w.cfg.rssi == RSSI and w.cfg.vfr == VFR and w.cfg.hoehe == HOEHE)
fall("Telemetrieverlust: nichts zu speichern", w.dateiOffen == nil)
RSSI._w, VFR._w, HOEHE._w = 80, 97, 10

-- 4. Schalter, Geber und Kanäle bleiben unangetastet (auch wenn sie «---» melden)
w = neu({ swMotor = SCHALTER, gas = SCHALTER, sw1 = SCHALTER, swSchlepp = SCHALTER, stumm = SCHALTER, swHoehe = SCHALTER })
loesche(SCHALTER)
alle(w)
fall("Schalter/Geber nicht angefasst", w.cfg.swMotor == SCHALTER and w.cfg.gas == SCHALTER and w.cfg.sw1 == SCHALTER
  and w.cfg.swSchlepp == SCHALTER and w.cfg.stumm == SCHALTER and w.cfg.swHoehe == SCHALTER)
SCHALTER._n = "SF"

-- 5. Alte Quelle zeigt nicht auf einen neu angelegten gleichnamigen Sensor: bleibt gelöscht, Feld leer
w = neu({ hoehe = HOEHE })
loesche(HOEHE)
alle(w)
local NEU = sensor("Alt", 0x0100, 4, UNIT_METER, 12)               -- gleichnamiger neuer Sensor
fall("Höhe gelöscht: Feld leer, alte Quelle nicht der neue Sensor", w.cfg.hoehe == nil)

-- 6. Danach darf die Suche das leere Feld wieder füllen
sucheLauf(w, "hinter", { NEU, RSSI })
fall("Suche füllt das leere Feld wieder (neuer Sensor)", w.cfg.hoehe == NEU)

-- 7. Quelle ohne name()/appId(): kein Fehler
w = neu({ hoehe = {} , vario = { name = function() error("x") end } })
alle(w)
fall("unvollständige Quelle: kein Absturz, Feld bleibt", w.cfg.hoehe ~= nil and w.cfg.vario ~= nil)

print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
