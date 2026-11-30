-- Lasttest (Pflicht seit 0.9.2): volle Flugliste (40 Flüge × 8 Phasen) und alle Einstellungen.
-- Misst die Befehle jedes Aufrufs, der die Liste liest, schreibt oder zeichnet, und endet mit Exit-Code 1,
-- wenn ein Aufruf 10'000 Befehle erreicht (einheitliche Grenze für alle Aufrufe, Entscheid des Users 30.11.2026)
-- (Entscheid 30.11.2026; am X18RS liefen bis ~13'000 sicher).
-- Gezählt werden nur Befehle aus den Lua-Dateien des Widgets (debug.sethook, wie platz-befehle.lua).
-- Aufruf im Skriptordner: cd src/glider && /opt/homebrew/opt/lua@5.4/bin/lua ../../test/last-test.lua
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
local function nichts() end
local HOEHE = { 12, 14, 16, 20, 26, 34, 46 }
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
local schrift = 4
lcd = setmetatable({
  RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  font = function(f) schrift = f end,
  getTextSize = function(t) return #tostring(t) * HOEHE[schrift] * 0.55, HOEHE[schrift] end,
  darkMode = function() return true end,
}, { __index = function() return nichts end })
CENTERED, LEFT, RIGHT = 1, 0, 2
model = { name = function() return "Last" end, path = function() return TMP .. "/Last.bin" end }
system = { getSource = function() return nil end, getSources = function() return {} end, getVersion = function() return {} end }
os.mkdir = function() return true end

local F = assert(loadfile("felder.lua"))()
-- Datei in daten/ unter dem Modellpfad: M.datei() baut "daten/<name>.txt" relativ; darum im TMP arbeiten
local ALT = F.datei
F.datei = function() return TMP .. "/daten/Last.txt" end

local fehler = 0
local function zaehle(name, grenze, f, ...)
  local n = 0
  debug.sethook(function()
    local i = debug.getinfo(2, "S")
    if i and i.source and i.source:sub(1, 1) == "@" and not i.source:find("last%-test") then n = n + 1 end
  end, "", 1)
  local r = table.pack(pcall(f, ...))
  debug.sethook()
  if not r[1] then print("FEHLER  " .. name .. ": " .. tostring(r[2])) fehler = fehler + 1 end
  local ok = n < grenze
  if not ok then fehler = fehler + 1 end
  print(string.format("%-7s %-46s %6d Befehle (Ziel < %d)", ok and "ok" or "FEHLER", name, n, grenze))
  return table.unpack(r, 2, r.n)
end

-- Ausgangsdatei: alle Einstellungen, Zähler, 40 Flüge mit je 8 Phasen, laufender Flug
local w = { name = "Last", cfg = F.standard(), dauer = {}, liste = {} }
-- d_-Zähler schreibt Glider selbst nicht mehr, sie kommen nur aus alten Dateien zurück: 5 als reichlicher Höchstfall
for i = 1, 5 do w.dauer["z" .. i] = i * 1.5 end
for i = 1, 40 do
  local ph = {}
  for p = 1, 8 do ph[p] = { "Phase " .. p, p * 11 } end
  w.liste[i] = { t = 600 + i, art = i % 4, ak = 250.5, hmax = 412.3, vmax = 4.12, vmin = -3.55, mot = 30, rxmin = 4.81, ph = ph }
end
w.flug = { t = 100, art = 1, ak = 200, hmax = 300, vmax = 2, vmin = -1, mot = 0, rxmin = 5, ph = { { "Thermik", 50 } } }
assert(F.schreibeText(F.zeilen(w)), "Ausgangsdatei nicht geschrieben")
-- Widget-Speicher im Arbeitsspeicher (nach Schlüssel), damit read auch den Quellen-Teil liest
local SP = {}
storage = { write = function(k, v) SP[k] = v end, read = function(k) return SP[k] end }
F.schreibe(w)

-- 1 Lesen (Modellwahl / Menü zu): Einstellungen und Zähler, Flüge nur als Rohtext
local r = { name = "Last", cfg = F.standard(), ziele = {} }
zaehle("read (F.lies)", 10000, F.lies, r, true)
assert(#(r.listeRoh or {}) == 40, "Rohliste nicht 40")
-- 2 Häppchen je wakeup
local hoechst, schritte = 0, 0
repeat
  schritte = schritte + 1
  local fertig = zaehle("Flüge zerlegen, Häppchen " .. schritte, 10000, F.flugHappen, r, 4)
until fertig or schritte > 20
assert(#r.liste == 40 and r.listeRoh == nil, "Flugliste nach dem Zerlegen nicht vollständig")
assert(#r.liste[40].ph == 8, "Phasen fehlen")
-- 3 Schreiben in Schritten wie der Kern (schreibeDatei), ein neuer Flug ohne gemerkten Text
r.liste[#r.liste + 1] = w.liste[1]
table.remove(r.liste, 1)
r.liste[40] = { t = 999, art = 2, ak = 1, hmax = 2, vmax = 1, vmin = -1, mot = 0, rxmin = 5, ph = w.liste[2].ph }
local z = zaehle("schreiben Schritt 2 (Einstellungen 1/3)", 10000, F.zeilen, r, 1)
zaehle("schreiben Schritt 3 (Einstellungen 2/3)", 10000, F.zeilen, r, 2, z)
zaehle("schreiben Schritt 4 (Einstellungen 3/3)", 10000, F.zeilen, r, 5, z)
local text = zaehle("schreiben Schritt 6 (Zähler + 40 Flüge)", 10000, F.zeilen, r, 3, z)
local ok = zaehle("schreiben Schritt 7 (Datei sicher)", 10000, F.schreibeText, text)
assert(ok, "sicheres Speichern fehlgeschlagen")
-- 4 Ethos speichert das Modell (write): Widget-Speicher + Datei in einem Aufruf (wie K.schreibe)
zaehle("write (F.schreibe + F.schreibeDatei)", 10000, function() F.schreibe(r) return F.schreibeDatei(r) end)
-- 5 Rundlauf: wieder lesen, alles gleich
local r2 = { name = "Last", cfg = F.standard() }
F.lies(r2, true)
repeat until F.flugHappen(r2, 40)
assert(#r2.liste == 40 and r2.liste[40].t == 999 and #r2.liste[1].ph == 8, "Rundlauf: Liste anders")
local a = io.open(TMP .. "/daten/Last.txt.neu", "r")
assert(a == nil, ".neu bleibt liegen")
-- 6 paint der Seite Flüge mit voller Liste (Vollbild 800 x 480, beide Designs)
local Z = assert(loadfile("zeichnen.lua"))()
local S3 = assert(loadfile("seite3.lua"))()
r.T = assert(loadfile("texte.lua"))()(1)
for _, hell in ipairs({ false, true }) do
  Z.farben(hell)
  local L = Z.layout(800, 480)
  zaehle("paint Seite Flüge " .. (hell and "hell" or "dunkel"), 10000, S3.zeichne, r, L, Z)
  r.detailNr = 40
  zaehle("paint Detail Flug 40 " .. (hell and "hell" or "dunkel"), 10000, S3.detail, r, L, Z)
end

-- 7 configure (Ethos baut das Widget-Menü): volle Liste, DE und EN. Jedes form-Feld ist eine Attrappe.
local feld = setmetatable({}, { __index = function() return nichts end })
form = setmetatable({}, { __index = function() return function() return feld end end })
local A = setmetatable({}, { __index = function() return nichts end })
for sp, name in ipairs({ "DE", "EN" }) do
  r.sp, r.T = sp, assert(loadfile("texte.lua"))()(sp)
  -- wie K.menue: felder.lua und menue.lua werden dabei frisch geladen, das zählt mit
  zaehle("configure Menü " .. name .. " (40 Flüge)", 10000, function()
    local F2 = assert(loadfile("felder.lua"))()
    F2.datei = F.datei
    return assert(loadfile("menue.lua"))()(r, F2, A)
  end)
end

-- 8 Ganzes Widget (0.10.0): paint jeder Seite MIT Kopfleiste (kopf.lua) und Meldezeile, beide Designs, mehrere
-- Kopfleisten-Einstellungen (Werk und die teuersten gemessenen), dazu jeder wakeup, während die Flugliste auf der
-- sichtbaren Seite Flüge in Häppchen gelesen wird (Summe GESAMT rechnet der wakeup, nicht der paint).
form = nil
local uhr = 100
local echteUhr = os.clock
os.clock = function() return uhr end
rawset(lcd, "getWindowSize", function() return 800, 480 end)
rawset(lcd, "isVisible", function() return true end)
CATEGORY_SYSTEM, MAIN_VOLTAGE = 5, 1
local function q(x) return { value = function() return x end, physId = function() return 7 end, appId = function() return 256 end,
  subId = function() return 0 end, name = function() return "S" end, unit = function() return 1 end,
  decimals = function() return 1 end, category = function() return 2 end, state = function() return true end } end
system.getSource = function() return q(7.9) end
system.listFiles = function() return {} end
system.playFile, system.playNumber, system.playHaptic = nichts, nichts, nichts
local K = assert(loadfile("kern.lua"))()
K.VERSION, K.NAME = "x", "Last"
local KOPF_FALL = {
  { "Werk", { 1, 2, 3 }, { 1, 7, 0 } },
  { "Zustand+Schalter 1+2 | RSSI LQ VFR", { 1, 10, 11 }, { 2, 3, 1 } },
  { "Phase Motor Zustand | Senderakku Balken Modell", { 2, 3, 1 }, { 5, 6, 9 } },
  { "Werk | Empfängerakku Uhrzeit Flugnummer", { 1, 2, 3 }, { 4, 8, 10 } },
}
for _, fall in ipairs(KOPF_FALL) do
  local k = K.neu()
  local c = k.cfg
  c.hoehe, c.vario, c.rssi, c.speed, c.a1, c.a2, c.vfr, c.rxvfr = q(312), q(1.4), q(88), q(54), q(4.95), q(23.1), q(97), q(95)
  c.a1Rolle, c.a2Rolle, c.modell = 1, 2, 2
  c.sw1, c.sw2, c.sw1Name, c.sw2Name = q(1024), q(1024), "Klappen", "Butterfly"
  for i = 1, 3 do c["kp" .. i], c["kf" .. i] = fall[2][i], fall[3][i] end
  k.sdAuf = false
  for i = 1, 40 do k.liste[i] = r.liste[i] end
  for _, hell in ipairs({ false, true }) do
    c.design = hell and 1 or 2
    for s = 1, 3 do
      k.seite = s
      for _ = 1, 12 do uhr = uhr + 0.21 K.wecke(k) end
      k.flug = k.flug or { t = 3725, art = 1, ph = { { "THERMIK SEHR LANG", 50 } } }
      k.phaseAnz = "THERMIK SEHR LANG"
      k.nAktiv, k.meldText, k.stufe, k.zustand = 1, "Empfang schwach 35 %", 2, "alarm"
      -- erstes Bild: Pillentexte noch nicht gekürzt gemerkt (kopf.lua sucht die Breiten einmal, 0.10.1)
      zaehle("paint Seite " .. s .. " + Kopf erstes Bild " .. (hell and "hell " or "dunkel ") .. fall[1], 10000, K.zeichne, k)
      uhr = uhr + 0.21 K.wecke(k)
      zaehle("paint Seite " .. s .. " + Kopf " .. (hell and "hell " or "dunkel ") .. fall[1], 10000, K.zeichne, k)
    end
  end
end
-- wakeup: Seite Flüge sichtbar, 40 Flüge werden in Häppchen gelesen
local k = K.neu()
k.sdAuf, k.seite = false, 3
local roh = {}
for i = 1, 40 do roh[i] = F.flugText(r.liste[i]) end
k.listeRoh, k.liste = roh, {}
for i = 1, 16 do
  uhr = uhr + 0.21
  zaehle("wakeup " .. i .. (k.listeRoh and " (Häppchen, Seite Flüge)" or " (Seite Flüge)"), 10000, K.wecke, k)
end
assert(#k.liste == 40 and k.s3Summe and k.s3Summe[5] == 40, "Summe GESAMT nach dem Lesen nicht 40 Flüge")
os.clock = echteUhr

F.datei = ALT
os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
