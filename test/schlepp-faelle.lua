-- Schleppkupplung (Ausklinken per Schalter) und «Höhe auf Schalter»: false darf nie zu nil werden (Fehler bis 0.10.1,
-- «x and (a == b) or nil»). Prüft lesen(), flugLogik() und hoeheSchalter() aus kern.lua ohne Simulator.
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/schlepp-faelle.lua
local K = assert(loadfile("kern.lua"))()
local lesen, flug, hoeheSchalter = assert(K._lesen, "K._lesen fehlt"), assert(K._flugLogik), assert(K._hoeheSchalter)
UNIT_METER, UNIT_PERCENT, UNIT_SECOND, UNIT_MINUTE = 1, 2, 3, 4
system = { playFile = function() end, playNumber = function() end, playTone = function() end, playHaptic = function() end,
  getLocale = function() return "de" end }
local fehler = 0
local function fall(titel, gut, info)
  print((gut and "OK      " or "FEHLER  ") .. titel .. (info and ("  (" .. info .. ")") or ""))
  if not gut then fehler = fehler + 1 end
end

-- Quelle mit einstellbarem Wert (Bereich -1024..1024: oben = -1024 = Stellung 1, unten = +1024 = Stellung 3)
local function quelle(wert)
  local q = { wert = wert }
  q.value = function(s) return s.wert end
  q.minimum = function() return -1024 end
  q.maximum = function() return 1024 end
  return q
end
local OBEN, MITTE, UNTEN = -1024, 0, 1024

local function neu(cfg)
  local c = { ansAk = true, swSchlepp = quelle(OBEN), schleppPos = 3, akQuelle = 1, startH = 10, endH = 5, ruhigS = 10, sinkS = 3, sperre = 0 }
  for k, x in pairs(cfg or {}) do c[k] = x end
  c.hoehe = c.hoehe or quelle(0)
  return { cfg = c, g = { thAb = 1.0 }, v = { }, ak = { {}, {}, {} }, akMin = {}, anQ = {}, meld = {}, aktiv = {}, gst = {}, liste = {}, sp = 1,
    T = setmetatable({}, { __index = function(_, k) return k end }), un = {}, eh = {}, dz = {} }
end

-- ein Takt: Höhe setzen, lesen(), flugLogik() (0,1 s)
local function takt(w, h, now)
  w.cfg.hoehe.wert = h
  lesen(w)
  w.v.h = h
  flug(w, now, 0.1)
end

-- 1. Eingeklinkt bleibt false (nicht nil), ausgeklinkt wird true
local w = neu()
lesen(w)
fall("eingeklinkt: v.ausgeklinkt == false (nicht nil)", w.v.ausgeklinkt == false, tostring(w.v.ausgeklinkt))
w.cfg.swSchlepp.wert = UNTEN
lesen(w)
fall("ausgeklinkt: v.ausgeklinkt == true", w.v.ausgeklinkt == true)
w = neu({ swSchlepp = false })
lesen(w)
fall("ohne Schalter: v.ausgeklinkt == nil", w.v.ausgeklinkt == nil)

-- 2. Flug: Schlepp bis 97 m, dann Schalter nach unten; die Ausklinkhöhe ist die Höhe beim Ausklinken
local function schlepp(mode, hAus)
  local x = neu({ akQuelle = mode })
  local now, h = 0, 0
  for _ = 1, 20 do now = now + 0.1 takt(x, h, now) end                 -- am Boden
  while h < hAus do h = h + 0.8 now = now + 0.1 takt(x, h, now) end      -- 8 m/s steigen, eingeklinkt
  x.cfg.swSchlepp.wert = UNTEN
  now = now + 0.1 takt(x, h, now)                                       -- Ausklinken
  local hAk = h
  for _ = 1, 60 do h = h + 0.8 now = now + 0.1 takt(x, h, now) end       -- Steigflug geht noch weiter (Thermik)
  for _ = 1, 80 do h = h - 0.3 now = now + 0.1 takt(x, h, now) end       -- dann Sinken: «höchster Punkt» würde greifen
  return x, hAk
end
local x, hAk = schlepp(1, 97)
fall("automatisch: Flug läuft", x.flug ~= nil)
fall("automatisch: Ausklinkhöhe = Höhe beim Ausklinken (Schlepp, art 1)", x.flug and x.flug.art == 1 and x.flug.ak == hAk,
  "ak " .. tostring(x.flug and x.flug.ak) .. ", soll " .. tostring(hAk) .. ", art " .. tostring(x.flug and x.flug.art))
local angesagt = false
for _, a in ipairs(x.anQ) do if a.wav == "ausklinkhoehe" then angesagt = true end end
fall("Ansage «ausklinkhoehe» ausgelöst", angesagt)
x = schlepp(2, 97)
fall("nur Schleppkupplung (Modus 2): Höhe beim Ausklinken", x.flug and x.flug.art == 1 and x.flug.ak ~= nil)
x = schlepp(1, 200)
fall("200 m Schlepp: Ausklinkhöhe nicht höher als beim Ausklinken", x.flug and x.flug.ak and math.abs(x.flug.ak - 200) < 1,
  "ak " .. tostring(x.flug and x.flug.ak))

-- 3. Höhe auf Schalter: Flanke false -> true sagt die Höhe an (dieselbe Fehlerklasse: v.swH)
w = neu({ swHoehe = quelle(OBEN) })
w.v.h, w.un.h = 123, UNIT_METER
lesen(w) hoeheSchalter(w)
fall("Höhenschalter aus: v.swH == false", w.v.swH == false, tostring(w.v.swH))
w.cfg.swHoehe.wert = UNTEN
lesen(w) w.v.h = 123 hoeheSchalter(w)
local n = 0
for _, a in ipairs(w.anQ) do if a.wav == "hoehe" and a.wert == 123 then n = n + 1 end end
fall("Höhenschalter ein: Höhe wird einmal angesagt", n == 1, n .. " Ansagen")
lesen(w) w.v.h = 123 hoeheSchalter(w)
n = 0
for _, a in ipairs(w.anQ) do if a.wav == "hoehe" then n = n + 1 end end
fall("Schalter bleibt ein: keine zweite Ansage", n == 1)

print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
