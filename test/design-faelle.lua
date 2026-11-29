-- Design hell/dunkel (0.8.0): Farbtabellen und Regel für Studio-Farben im hellen Design, auf dem Mac ohne Simulator.
-- Aufruf im Skriptordner: cd src/glider && lua ../../test/design-faelle.lua
local fehler = 0
local function pruefe(ok, was)
  print((ok and "OK      " or "FEHLER  ") .. was)
  if not ok then fehler = fehler + 1 end
end
lcd = setmetatable({ RGB = function(r, g, b, a) return { r, g, b, a } end }, { __index = function() return function() end end })
local function gleich(c, r, g, b, a) return c[1] == r and c[2] == g and c[3] == b and c[4] == a end

local Z = assert(loadfile("zeichnen.lua"))()
local D, H = Z.farben(false), Z.farben(true)
pruefe(Z.hell == true and Z.C == H, "Z.farben(true) setzt Z.C und Z.hell")
local n = 0
for k in pairs(D) do n = n + 1 pruefe(H[k] ~= nil, "Schlüssel " .. k .. " auch hell") end
for k in pairs(H) do pruefe(D[k] ~= nil, "Schlüssel " .. k .. " auch dunkel") end
-- dunkel genau wie bis 0.7.4
local ALT = { bg = { 14, 17, 22 }, panel = { 22, 27, 34 }, rand = { 48, 54, 61 }, text = { 230, 237, 243 }, dim = { 139, 148, 158 },
  grau = { 75, 85, 99 }, blau = { 59, 130, 246 }, gruen = { 34, 197, 94 }, orange = { 245, 158, 11 }, rot = { 239, 68, 68 },
  dunkel = { 11, 13, 16 }, hblau = { 96, 165, 250 }, weiss = { 255, 255, 255 }, leer = { 11, 13, 16 } }
for k, v in pairs(ALT) do pruefe(gleich(D[k], v[1], v[2], v[3]), "dunkel " .. k .. " unverändert") end
pruefe(gleich(D.abdunkeln, 0, 0, 0, 0.6) and gleich(H.abdunkeln, 24, 29, 36, 0.35), "abdunkeln dunkel 0,6 / hell 0,35")
pruefe(gleich(H.bg, 236, 240, 244) and gleich(H.panel, 255, 255, 255) and gleich(H.text, 24, 29, 36), "hell bg/panel/text")
pruefe(gleich(D.aufRot, 11, 13, 16) and gleich(H.aufRot, 255, 255, 255), "aufRot dunkel wie bisher, hell weiss")
pruefe(gleich(H.leer, 228, 233, 239) and gleich(H.weiss, 255, 255, 255) and gleich(H.dunkel, 11, 13, 16), "hell leer/weiss/dunkel")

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
