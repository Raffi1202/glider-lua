-- Glider: Wahl im Widget-Menü «Studio-Layout» darf Sensoren, Kanäle und Schalter nicht leeren (Fehler bis 0.10.1/main:
-- nach der Wahl waren alle Sensoren leer und kamen beim nächsten Speichern leer in den Widget-Speicher).
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/studiowahl-test.lua
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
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
model = { name = function() return "Wahl" end, path = function() return TMP .. "/Wahl.bin" end, dirty = nichts }
local function q(name, cat, mem)
  return { value = function() return 1 end, name = function() return name end, category = function() return cat end,
    member = function() return mem end, options = function() return 0 end, physId = function() return 7 end,
    appId = function() return 256 end, subId = function() return 0 end, unit = function() return 1 end,
    decimals = function() return 1 end, state = function() return true end }
end
system = {
  getSource = function(t)
    if type(t) == "table" and t.category and t.member then return q("Q" .. t.member, t.category, t.member) end
    return nil
  end,
  getSources = function() return {} end, getVersion = function() return {} end,
  listFiles = function(p) if p == "SD:/scripts/studio/" then return { "Kunstflug.glider.lua" } end return {} end,
  playFile = nichts, playNumber = nichts, playHaptic = nichts,
}
os.mkdir = function() return true end

local F = assert(loadfile("felder.lua"))()
local K = assert(loadfile("kern.lua"))()
K.VERSION, K.NAME = "x", "Wahl"

-- Menü-Attrappe: merkt sich jede Auswahl samt Setter
local wahlFelder = {}
local feld = setmetatable({}, { __index = function() return nichts end })
form = setmetatable({
  addChoiceField = function(_, _, liste, get, set) wahlFelder[#wahlFelder + 1] = { liste = liste, get = get, set = set } return feld end,
}, { __index = function() return function() return feld end end })

local k = K.neu()
-- alle Quellenfelder belegen (Sensoren und Kanäle/Schalter)
local belegt = {}
for _, g in ipairs(F.gruppen) do
  for _, f in ipairs(g[2]) do
    if f[2] == "q" then k.cfg[f[1]] = q("S_" .. f[1], 10, 15); belegt[#belegt + 1] = f[1] end
  end
end
k.sdAuf = false

pcall(K.menue, k)
local studio
for _, f in ipairs(wahlFelder) do
  for _, e in ipairs(f.liste) do if type(e[1]) == "string" and e[1]:find("Kunstflug", 1, true) then studio = { f, e[2] } end end
end
local fehler = 0
local function pruefe(ok, text) print((ok and "ok     " or "FEHLER ") .. text) if not ok then fehler = fehler + 1 end end
pruefe(studio ~= nil, "Menü zeigt «Kunstflug (SD)» unter Studio-Layout")
if studio then
  studio[1].set(studio[2])
  pruefe(k.studioWahl == "SD:/scripts/studio/Kunstflug.glider.lua", "Wahl übernommen")
  local leer = {}
  for _, n in ipairs(belegt) do if k.cfg[n] == nil then leer[#leer + 1] = n end end
  pruefe(#leer == 0, "nach der Wahl alle " .. #belegt .. " Quellenfelder noch belegt" .. (#leer > 0 and (" (leer: " .. table.concat(leer, ", ") .. ")") or ""))
end
os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
