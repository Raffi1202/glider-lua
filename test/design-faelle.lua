-- Design hell/dunkel (0.8.0, Linie 0.11.0): Farbtabellen aus linie.lua und Regel für Studio-Farben im hellen Design,
-- auf dem Mac ohne Simulator.
-- Aufruf im Skriptordner: cd src/glider && lua ../../test/design-faelle.lua
local fehler = 0
local function pruefe(ok, was)
  print((ok and "OK      " or "FEHLER  ") .. was)
  if not ok then fehler = fehler + 1 end
end
lcd = setmetatable({ RGB = function(r, g, b, a) return { r, g, b, a } end }, { __index = function() return function() end end })
local function gleich(c, r, g, b, a) return c[1] == r and c[2] == g and c[3] == b and c[4] == a end

local Z = assert(loadfile("zeichnen.lua"))()
-- Z.design schreibt in dieselbe Tabelle Z.C (Verweise bleiben): je Design eine Kopie nehmen
local function kopie(t) local k = {} for a, b in pairs(t) do k[a] = b end return k end
Z.design(false)
local D, DSF = kopie(Z.C), kopie(Z.sf())
local C0 = Z.C
Z.design(true)
local H, HSF = kopie(Z.C), kopie(Z.sf())
pruefe(Z.hell == true and Z.C == C0, "Z.design(true) setzt Z.hell und behält die Tabelle Z.C")
local n = 0
for k in pairs(D) do n = n + 1 pruefe(H[k] ~= nil, "Schlüssel " .. k .. " auch hell") end
for k in pairs(H) do pruefe(D[k] ~= nil, "Schlüssel " .. k .. " auch dunkel") end
-- dunkel genau wie bis 0.7.4
-- Ethos 26.2 (Auftrag Einheitliches Erscheinungsbild, 30.11.2026): beide Tabellen fest nach Rolle
local DT = { bg = { 16, 16, 16 }, panel = { 24, 32, 41 }, spur = { 41, 48, 57 }, rand = { 65, 76, 82 }, text = { 255, 255, 255 },
  dim = { 180, 178, 180 }, grau = { 148, 145, 148 }, blau = { 255, 178, 57 }, hblau = { 255, 178, 57 }, gruen = { 139, 194, 24 },
  orange = { 238, 93, 0 }, rot = { 230, 32, 24 }, dunkel = { 0, 0, 0 }, aufRot = { 0, 0, 0 }, weiss = { 255, 255, 255 },
  sGruen = { 139, 194, 24 }, sOrange = { 238, 93, 0 }, sRot = { 230, 32, 24 } }
local HT = { bg = { 238, 238, 246 }, panel = { 213, 214, 213 }, spur = { 205, 202, 205 }, rand = { 164, 161, 164 }, text = { 90, 85, 90 },
  dim = { 115, 117, 115 }, grau = { 148, 145, 148 }, blau = { 238, 93, 0 }, hblau = { 238, 93, 0 }, gruen = { 139, 194, 24 },
  orange = { 238, 93, 0 }, rot = { 230, 32, 24 }, dunkel = { 0, 0, 0 }, aufRot = { 255, 255, 255 }, weiss = { 90, 85, 90 },
  sGruen = { 22, 101, 52 }, sOrange = { 154, 52, 18 }, sRot = { 153, 27, 27 } }
for k, v in pairs(DT) do pruefe(gleich(D[k], v[1], v[2], v[3]), "dunkel " .. k .. " wie Ethos 26.2") end
for k, v in pairs(HT) do pruefe(gleich(H[k], v[1], v[2], v[3]), "hell " .. k .. " wie Ethos 26.2") end
pruefe(gleich(D.abdunkeln, 0, 0, 0, 0.6) and gleich(H.abdunkeln, 90, 85, 90, 0.35), "abdunkeln dunkel 0,6 / hell 0,35")
pruefe(DSF[D.orange] == D.sOrange and HSF[H.gruen] == H.sGruen and HSF[H.rot] == H.sRot, "Schriftfarbe zur Flächenfarbe (Z.sf)")

-- Studio-Farben im hellen Design (gemeinsame Regel)
local S = assert(loadfile("studio.lua"))()
local f = S.hellRGB
pruefe(gleich(f(255, 255, 255), 24, 29, 36), "weiss -> Textfarbe")
pruefe(gleich(f(230, 237, 243), 24, 29, 36), "fast weiss -> Textfarbe")
pruefe(gleich(f(200, 200, 200), 115, 115, 115), "hellgrau (L 0,78) -> abgedunkelt auf 0,45")
pruefe(gleich(f(255, 220, 0), 142, 123, 0), "gelb (L 0,81) -> gleicher Farbton abgedunkelt")
pruefe(gleich(f(96, 165, 250), 72, 123, 186), "hellblau (L 0,604) -> abgedunkelt")
pruefe(gleich(f(59, 130, 246), 59, 130, 246), "blau (L 0,46) bleibt")
pruefe(gleich(f(29, 98, 216), 29, 98, 216), "dunkelblau bleibt")
pruefe(gleich(f(0, 0, 0), 0, 0, 0), "schwarz bleibt")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
