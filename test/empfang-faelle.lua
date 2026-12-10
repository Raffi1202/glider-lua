-- Empfang (Entscheid 2026-12-10): VFR in % wenn vorhanden, sonst RSSI in dB; die Suche trägt RSSI mit Merker ein und
-- nimmt beim Einrichten und bei «Suchen» VFR (0xF010, sonst 0xF011); im Betrieb wechselt die Quelle nie; von Hand gewählte Quellen bleiben. Ohne Simulator.
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/empfang-faelle.lua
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
local RSSI = sensor("RSSI", 0xF101, 0, UNIT_DB, 80)
local VFR = sensor("VFR", 0xF010, 0, UNIT_PERCENT, 97)
local RXVFR = sensor("RX VFR", 0xF011, 0, UNIT_PERCENT, 96)
local HOEHE = sensor("Alt", 0x0100, 4, UNIT_METER, 10)

local K = assert(loadfile("kern.lua"))()
local suche = assert(loadfile("suche.lua"))()
local lesen = assert(K._lesen)
local fehler = 0
local function fall(titel, gut, info)
  print((gut and "OK      " or "FEHLER  ") .. titel .. (info and ("  (" .. info .. ")") or ""))
  if not gut then fehler = fehler + 1 end
end
local function sucheLauf(w, quelle, sensoren)
  QUELLEN = sensoren
  w.sucheQuelle = quelle
  local n, k = nil, 0
  repeat n = suche(w) k = k + 1 until n ~= nil or k > 1000
  return n
end
local function neu(cfg)
  local w = { cfg = { a1Rolle = 1, a2Rolle = 2, a3Rolle = 3 } }
  for k, v in pairs(cfg or {}) do w.cfg[k] = v end
  return w
end

-- 1. Erste Suche findet RSSI und VFR: beides eingetragen, Merker gesetzt
local w = neu()
sucheLauf(w, "auto", { RSSI, VFR, HOEHE })
fall("erste Suche: RSSI und VFR eingetragen, Merker gesetzt", w.cfg.rssi == RSSI and w.cfg.vfr == VFR and w.autoR1 == true)

-- 2. Im Betrieb wechselt die Quelle nie: die Hintergrundsuche («hinter») füllt nur leere Felder und ersetzt kein RSSI
w = neu()
sucheLauf(w, "auto", { RSSI, HOEHE })
fall("erste Suche ohne VFR: nur RSSI, Merker gesetzt", w.cfg.rssi == RSSI and w.cfg.vfr == nil and w.autoR1 == true)
local hohe = w.cfg.hoehe
w.cfg.hoehe = nil                                     -- die Hintergrundsuche füllt leere Felder (Höhe) ...
local n = sucheLauf(w, "hinter", { RSSI, VFR, RXVFR, HOEHE })
fall("Hintergrundsuche, RSSI mit Merker, VFR erscheint: Feld bleibt RSSI, VFR nicht eingetragen",
  w.cfg.rssi == RSSI and w.cfg.vfr == nil and w.cfg.rxvfr == nil and w.autoR1 == true)
fall("Hintergrundsuche füllt dennoch leere Felder (Höhe)", w.cfg.hoehe == HOEHE and hohe == HOEHE)
n = sucheLauf(w, "menue", { RSSI, VFR, RXVFR, HOEHE })
fall("«Suchen» im Menü: VFR (0xF010) und RX VFR werden eingetragen", w.cfg.vfr == VFR and w.cfg.rxvfr == RXVFR and n == 2, "n=" .. tostring(n))
w = neu({ rssi = RSSI }) w.autoR1 = true
n = sucheLauf(w, "menue", { RSSI, RXVFR })
fall("«Suchen», nur RX VFR (0xF011) da: RX VFR wird eingetragen", w.cfg.rxvfr == RXVFR and w.cfg.vfr == nil)
-- leeres RSSI-Feld: die Hintergrundsuche trägt RSSI und VFR ein (Füllen ist erlaubt)
w = neu()
sucheLauf(w, "hinter", { RSSI, VFR, HOEHE })
fall("Hintergrundsuche bei leerem RSSI-Feld: RSSI und VFR eingetragen", w.cfg.rssi == RSSI and w.cfg.vfr == VFR)
-- Hintergrundsuche belegt nie eine belegte Quelle
w = neu({ hoehe = HOEHE, vfr = VFR }) w.autoR1 = false
local V2 = sensor("VFR", 0xF010, 3, UNIT_PERCENT, 50)
sucheLauf(w, "hinter", { HOEHE, VFR, V2, RSSI })
fall("Hintergrundsuche ersetzt keine belegte Quelle (VFR bleibt)", w.cfg.vfr == VFR and w.cfg.hoehe == HOEHE)

-- 3. Von Hand gewählte RSSI-Quelle (Merker gelöscht): auch «Sensoren suchen» trägt kein VFR ein
w = neu({ rssi = RSSI }) w.autoR1 = false
n = sucheLauf(w, "menue", { RSSI, VFR, RXVFR })
fall("RSSI von Hand: kein VFR eingetragen (Menüsuche)", w.cfg.vfr == nil and w.cfg.rxvfr == nil)
n = sucheLauf(w, "hinter", { RSSI, VFR })
fall("RSSI von Hand: Hintergrundsuche trägt nichts ein", w.cfg.vfr == nil)

-- 4. Kein RSSI vorhanden, nur VFR: VFR wird eingetragen
w = neu()
sucheLauf(w, "auto", { VFR })
fall("nur VFR vorhanden: eingetragen", w.cfg.vfr == VFR and w.cfg.rssi == nil)

-- 5. Zwei Felder je für sich: RSSI 900 von Hand, RSSI 2.4 automatisch
local R9 = sensor("RSSI", 0xF101, 1, UNIT_DB, 70)
local V9 = sensor("VFR", 0xF010, 1, UNIT_PERCENT, 95)
w = neu({ rssi = RSSI, rssi2 = R9 }) w.autoR1, w.autoR2 = true, false
for _, s in ipairs({ R9, V9 }) do s.band = function(x) return x == R9 or x == V9 and 1 or 0 end end
sucheLauf(w, "menue", { RSSI, VFR, R9, V9 })
fall("zwei Felder: 2.4 automatisch -> VFR 2.4 ja, 900 von Hand -> VFR 900 nein", w.cfg.vfr ~= nil and w.cfg.vfr2 == nil,
  "vfr=" .. tostring(w.cfg.vfr and w.cfg.vfr._n) .. " vfr2=" .. tostring(w.cfg.vfr2 and w.cfg.vfr2._n))

-- 6. Angezeigter Wert: VFR in %, ohne VFR RSSI in dB
local Z = assert(loadfile("zeichnen.lua"))()
fall("Text VFR: «VFR 97 %»", Z.link(97, true) == "VFR 97 %", tostring(Z.link(97, true)))
fall("Text RSSI: «RSSI 80 dB»", Z.link(80, false) == "RSSI 80 dB", tostring(Z.link(80, false)))
fall("Text ohne Namen: «97 %» / «80 dB»", Z.link(97, true, false) == "97 %" and Z.link(80, false, false) == "80 dB")
fall("Text ohne Wert: nil", Z.link(nil, true) == nil)

local function lies(cfg)
  local x = { cfg = cfg, v = {}, ak = { {}, {}, {} }, akMin = {}, liste = {} }
  lesen(x)
  return x
end
local x = lies({ rssi = RSSI })
fall("lesen ohne VFR: link = RSSI 80, nicht VFR", x.v.link == 80 and x.v.linkVfr == false)
x = lies({ rssi = RSSI, vfr = VFR })
fall("lesen mit VFR: link = VFR 97 (nicht RSSI)", x.v.link == 97 and x.v.linkVfr == true, tostring(x.v.link))
fall("Tiefstwert zählt den angezeigten Wert", x.rssiMin == 97)
x.cfg.vfr = nil lesen(x)
fall("VFR fällt weg: Anzeige und Tiefstwert wieder RSSI", x.v.link == 80 and x.rssiMin == 80 and x.v.linkVfr == false)

print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
