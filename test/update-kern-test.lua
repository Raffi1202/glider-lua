-- Glider: Update-Absicherung und Vorrang über den echten Weg des Kerns (K.neu, K.lies, K.wecke, K.schreibe).
-- A1 Ethos speichert (write) ohne vorherigen wakeup, Datei schreibbar: zuerst Datei, dann Widget-Speicher FORMAT 6.
-- A2 Datei nicht schreibbar: write schreibt weiter FORMAT 5 mit allen Quellen, Studio-Wahl und Merker; nichts geht
--    verloren. Wird die Datei wieder schreibbar, folgt FORMAT 6.
-- A3 wakeup schreibt die Datei sicher: erst danach FORMAT 6.
-- B  alter Widget-Speicher (Schalter B, Studio Y) und Datei mit q_-Zeilen (Schalter A, Studio X): B und Y gelten.
-- Widget-Speicher wie Ethos nach Reihenfolge der Aufrufe. Gegenprobe: ohne Absicherung schlägt der Test an.
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/update-kern-test.lua
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
local DATEI = TMP .. "/daten/Upd.txt"
local function nichts() end
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
lcd = setmetatable({
  RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  getTextSize = function(t) return #tostring(t) * 8, 16 end,
  darkMode = function() return true end,
  getWindowSize = function() return 800, 480 end,
  isVisible = function() return true end,
}, { __index = function() return nichts end })
CENTERED, LEFT, RIGHT = 1, 0, 2
CATEGORY_NONE, CATEGORY_SWITCH, CATEGORY_SWITCH_POSITION, CATEGORY_CHANNEL, CATEGORY_TELEMETRY_SENSOR = 0, 9, 10, 16, 22
local band, pos = {}, 0
storage = { write = function(_, v) band[#band + 1] = v end, read = function() pos = pos + 1 return band[pos] end }
local dirty = 0
model = { name = function() return "Upd" end, path = function() return "Upd.bin" end, dirty = function() dirty = dirty + 1 end }
local REG = {}
local function q(name, cat, mem)
  local o = { n = name, value = function() return 0 end, name = function() return name end,
    category = function() return cat end, member = function() return mem end, options = function() return 0 end,
    physId = function() return 7 end, appId = function() return 0x100 end, subId = function() return 0 end,
    unit = function() return 1 end, decimals = function() return 1 end, state = function() return true end }
  REG[cat .. "," .. mem .. ",0"] = o
  return o
end
system = setmetatable({
  getSource = function(t)
    if type(t) == "table" and t.category then
      return REG[tostring(t.category) .. "," .. tostring(t.member) .. "," .. tostring(t.options or 0)] or q("---", t.category, 999)
    end
    return nil
  end,
  getSources = function() return {} end, getVersion = function() return {} end, listFiles = function() return {} end,
}, { __index = function() return nichts end })
os.mkdir = function() return true end
-- felder.lua: Datei im TMP (der Kern lädt felder.lua jedes Mal neu); Datei schreibbar ein/aus
local schreibbar = true
local echtLoad, echtOpen = loadfile, io.open
loadfile = function(d, ...)
  local f, e = echtLoad(d, ...)
  if f and d == "felder.lua" then return function() local M = f() M.datei = function() return DATEI end return M end end
  return f, e
end
io.open = function(p, m)
  if m and m:find("w") and not schreibbar then return nil, "gesperrt" end
  return echtOpen(p, m)
end

local F = assert(loadfile("felder.lua"))()
local K = assert(loadfile("kern.lua"))()
K.VERSION, K.NAME = "x", "Upd"
local fehler = 0
local function pruefe(ok, text) print((ok and "ok      " or "FEHLER  ") .. text) if not ok then fehler = fehler + 1 end end

-- alle Quellen wie bis FORMAT 5 (Reihenfolge M.folge), Sensoren und Kanäle/Schalter
local ALLE = {}
for _, name in ipairs(F.folge) do local f = F.feld(name) if f and f[2] == "q" then ALLE[#ALLE + 1] = name end end
local SOLL = {}
for i, name in ipairs(ALLE) do
  if F.Q_DATEI[name] then SOLL[name] = q("B_" .. name, CATEGORY_SWITCH_POSITION, 40 + i)
  else SOLL[name] = q("S_" .. name, CATEGORY_TELEMETRY_SENSOR, i) end
end
SOLL.swSchlepp = q("SF\u{2191}", CATEGORY_SWITCH_POSITION, 15)
local STUDIO_ALT = "SD:/scripts/studio/Y.glider.lua"
-- Widget-Speicher FORMAT 5 wie die Vorversion (Reihenfolge der Aufrufe)
local function speicherAlt()
  band = { 5 }
  for _, name in ipairs(ALLE) do band[#band + 1] = SOLL[name] end
  band[#band + 1] = 5
  band[#band + 1] = STUDIO_ALT
  band[#band + 1] = 3
end
-- Datei der Vorversion: Zahlen ohne q_-Zeilen
local function dateiAlt(zusatz)
  local f = echtOpen(DATEI, "w")
  f:write("# Upd\nkap=2200\nsw1Name=Klappen\n" .. (zusatz or ""))
  f:close()
end
local function neu()
  local w = K.neu()
  pos = 0
  K.lies(w)
  return w
end
local function alleDa(w, wo)
  local weg = {}
  for _, name in ipairs(ALLE) do if w.cfg[name] ~= SOLL[name] then weg[#weg + 1] = name end end
  pruefe(#weg == 0, wo .. ": alle " .. #ALLE .. " Quellen gleich" .. (#weg > 0 and (" (anders: " .. table.concat(weg, " ") .. ")") or ""))
  pruefe(w.studioWahl == STUDIO_ALT and w.autoR1 == true and w.autoR2 == true, wo .. ": Studio-Wahl und Merker gleich")
  pruefe(w.cfg.kap == 2200 and w.cfg.sw1Name == "Klappen", wo .. ": Zahlen und Texte gleich")
end
local function dateiText() local f = echtOpen(DATEI, "r") if not f then return "" end local t = f:read("a") f:close() return t end

-- A1: write ohne vorherigen wakeup, Datei schreibbar
speicherAlt(); dateiAlt(); schreibbar = true
local w = neu()
pruefe(w.fmtGelesen == 5 and w.speicherAlt == true, "A1 FORMAT 5 gelesen, Absicherung aktiv")
band = {}
K.schreibe(w)
pruefe(dateiText():find("q_swSchlepp=10,15,0", 1, true) ~= nil, "A1 Datei mit q_swSchlepp=10,15,0 geschrieben")
pruefe(band[1] == 6 and #band == 16, "A1 danach Widget-Speicher FORMAT 6 (" .. #band .. " Werte)")
alleDa(neu(), "A1 nach Neustart")

-- A2: Datei nicht schreibbar (z. B. Karte voll); Ethos speichert trotzdem
speicherAlt(); dateiAlt(); schreibbar = false
w = neu()
band = {}
K.schreibe(w)
pruefe(band[1] == 5 and #band == 25 and band[25] == 3, "A2 Datei gesperrt: Widget-Speicher bleibt FORMAT 5 mit allem (" .. #band .. " Werte)")
pruefe(dateiText():find("q_", 1, true) == nil, "A2 Datei unverändert (keine q_-Zeilen)")
local w2 = neu()
alleDa(w2, "A2 nach Neustart")
band = {}
K.schreibe(w2)                                       -- noch immer gesperrt: weiter FORMAT 5
pruefe(band[1] == 5 and #band == 25, "A2 zweites Speichern gesperrt: weiter FORMAT 5")
schreibbar = true
w2 = neu()
band = {}
K.schreibe(w2)                                       -- Datei wieder schreibbar
pruefe(band[1] == 6 and #band == 16, "A2 Datei wieder schreibbar: FORMAT 6")
alleDa(neu(), "A2 nach zweitem Neustart")

-- A3: wakeup schreibt die Datei (in Schritten), erst danach FORMAT 6
speicherAlt(); dateiAlt(); schreibbar = true
w = neu()
w.sdAuf = false
local uhr, echtUhr = 100, os.clock
os.clock = function() return uhr end
dirty = 0
for _ = 1, 40 do uhr = uhr + 0.5 pcall(K.wecke, w) if not w.speicherAlt then break end end
os.clock = echtUhr
pruefe(w.speicherAlt == nil and dirty > 0, "A3 wakeup hat die Datei geschrieben, Absicherung aus, Modell zum Speichern markiert")
pruefe(dateiText():find("q_swSchlepp=10,15,0", 1, true) ~= nil, "A3 Datei mit q_-Zeilen")
band = {}
K.schreibe(w)
pruefe(band[1] == 6 and #band == 16, "A3 danach Widget-Speicher FORMAT 6")
alleDa(neu(), "A3 nach Neustart")

-- B: alter Widget-Speicher gilt vor q_/studio/auto der Datei (nach einem Rückweg kann die Datei veraltet sein)
q("A_sw1", CATEGORY_SWITCH, 3)
speicherAlt()
dateiAlt("q_sw1=" .. CATEGORY_SWITCH .. ",3,0\nq_swSchlepp=\nstudio=SD:/scripts/studio/X.glider.lua\nauto=0\n")
w = neu()
pruefe(w.cfg.sw1 == SOLL.sw1 and w.cfg.swSchlepp == SOLL.swSchlepp, "B Schalter aus dem alten Widget-Speicher gelten (nicht die Datei)")
pruefe(w.studioWahl == STUDIO_ALT and w.autoR1 == true and w.autoR2 == true, "B Studio-Wahl und Merker aus dem Widget-Speicher")

loadfile, io.open = echtLoad, echtOpen
os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
