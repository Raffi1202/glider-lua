-- Flugwahl auf Seite 3 (Linie 0.11.0, Entscheide 3 A, 5 A und 7 A), ohne Simulator: nach dem Flug ist der beendete
-- Flug gewählt; Löschen und Zurücksetzen führen die Wahl nach; Knöpfe GESAMT, FLUG n LÖSCHEN (mit Rückfrage);
-- Drehrad auf Seite 3 wählt den Flug, vor dem ersten Flug GESAMT, dann Seite 2; Seitenzähler antippen = nächste Seite.
-- Aufruf im Skriptordner: cd src/glider && lua ../../test/wahl-faelle.lua
local function nichts() end
lcd = setmetatable({ RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  getTextSize = function(t) return #tostring(t) * 9, 16 end, darkMode = function() return true end },
  { __index = function() return nichts end })
CENTERED, LEFT, RIGHT = 1, 0, 2
EVT_KEY, KEY_ROTARY_RIGHT, KEY_ROTARY_LEFT = 1, 101, 102
model = { name = function() return "Wahl" end, path = function() return "/nicht/da/Wahl.bin" end }
system = { getSource = function() return nil end, getSources = function() return {} end, getVersion = function() return {} end,
  playFile = nichts, playNumber = nichts, playHaptic = nichts, playTone = nichts, listFiles = function() return {} end,
  getLocale = function() return "de" end }
os.mkdir = function() return true end
storage = { write = nichts, read = function() return nil end }
local K = assert(loadfile("kern.lua"))()
local Wf = K._wahl
local fehler = 0
local function fall(titel, gut, info)
  print((gut and "OK      " or "FEHLER  ") .. titel .. (info and ("  (" .. tostring(info) .. ")") or ""))
  if not gut then fehler = fehler + 1 end
end
local function flug(t) return { t = t, art = 1, ph = {} } end
local w = K.neu()
w.T = assert(loadfile("texte.lua"))()(1)
w.cfg.minS = 30

-- 1 Entscheid 7: nach dem Flug ist der beendete Flug gewählt
w.flug = flug(120)
Wf.flugEnde(w, 1)
fall("gespeicherter Flug ist gewählt", w.wahl == 1 and #w.liste == 1, w.wahl)
w.flug = flug(200)
w.wahl = 0
Wf.flugEnde(w, 2)
fall("laufender Flug gewählt, nach dem Ende der gespeicherte", w.wahl == 2 and #w.liste == 2, w.wahl)
w.flug, w.wahl = flug(5), 0
Wf.flugEnde(w, 3)
fall("zu kurzer Flug (nicht gespeichert), war gewählt: GESAMT", w.wahl == nil and #w.liste == 2, w.wahl)
w.flug, w.wahl = flug(5), 1
Wf.flugEnde(w, 4)
fall("zu kurzer Flug, anderer Flug gewählt: Wahl bleibt", w.wahl == 1, w.wahl)
-- volle Liste (40): der älteste fällt weg, gewählt ist der neue (Nummer 40)
w.liste = {}
for i = 1, 40 do w.liste[i] = flug(100 + i) end
w.flug, w.wahl = flug(999), 3
Wf.flugEnde(w, 5)
fall("volle Liste: neuer Flug Nummer 40 gewählt", #w.liste == 40 and w.wahl == 40 and w.liste[40].t == 999, w.wahl)

-- 2 Löschen führt die Wahl nach (Nummern rücken nach)
w.liste = { flug(101), flug(102), flug(103), flug(104) }
w.wahl = 3
Wf.loesche(w, 2, 6)
fall("späterer Flug gewählt: Nummer rückt mit (3 -> 2)", w.wahl == 2 and w.liste[2].t == 103, w.wahl)
w.wahl = 1
Wf.loesche(w, 2, 7)
fall("früherer Flug gewählt: bleibt", w.wahl == 1, w.wahl)
w.wahl = 2
Wf.loesche(w, 2, 8)
fall("gewählter Flug gelöscht: GESAMT", w.wahl == nil and #w.liste == 1, w.wahl)
w.flug, w.wahl = flug(60), 0
Wf.loesche(w, 0, 9)
fall("laufender Flug gewählt und gelöscht: GESAMT", w.wahl == nil and w.flug == nil, w.wahl)
w.wahl = 1
Wf.zurueck(w, 10)
fall("Übersicht zurückgesetzt: GESAMT", w.wahl == nil and #w.liste == 0, w.wahl)

-- 3 Knöpfe
w.liste = { flug(101), flug(102), flug(103) }
w.dialog, w.dlg = nil, nil
Wf.knopf(w, "wahl", 2, 11)
fall("Zeile antippen wählt den Flug", w.wahl == 2, w.wahl)
Wf.knopf(w, "gesamt", nil, 12)
fall("Knopf GESAMT: keine Wahl", w.wahl == nil, w.wahl)
Wf.knopf(w, "loeschen", nil, 13)
fall("FLUG LÖSCHEN ohne Wahl tut nichts", w.dialog == nil)
Wf.knopf(w, "wahl", 3, 14)
Wf.knopf(w, "loeschen", nil, 15)
fall("FLUG 3 LÖSCHEN öffnet die Rückfrage", w.dialog == "frage" and w.loeschNr == 3 and w.dlg[4] == "ja_loesch")
Wf.knopf(w, "abbrechen", nil, 16)
fall("ABBRECHEN: nichts gelöscht", w.dialog == nil and #w.liste == 3 and w.wahl == 3)
Wf.knopf(w, "loeschen", nil, 17)
w.wahl = 1                                                   -- Wahl ändert sich während der Rückfrage (Drehrad gesperrt, trotzdem)
Wf.knopf(w, "ja_loesch", nil, 18)
fall("JA, LÖSCHEN löscht den Flug aus der Rückfrage (3)", #w.liste == 2 and w.liste[2].t == 102 and w.dialog == nil)

-- 4 Drehrad und Seitenzähler
w.liste = { flug(101), flug(102), flug(103) }
w.flug, w.wahl, w.seite = flug(50), nil, 3
local function dreh(r) K.ereignis(w, EVT_KEY, r and KEY_ROTARY_RIGHT or KEY_ROTARY_LEFT) end
dreh(true)
fall("Drehrad rechts aus GESAMT: laufender Flug", w.wahl == 0, w.wahl)
dreh(true) dreh(true) dreh(true)
fall("Drehrad rechts: neuester zuerst bis Flug 1", w.wahl == 1, w.wahl)
dreh(true)
fall("Drehrad rechts am Ende bleibt", w.wahl == 1 and w.seite == 3, w.wahl)
dreh(false) dreh(false) dreh(false)
fall("Drehrad links zurück zum laufenden Flug", w.wahl == 0, w.wahl)
dreh(false)
fall("vor dem ersten Flug: GESAMT", w.wahl == nil and w.seite == 3, w.wahl)
dreh(false)
fall("noch einmal links: Seite 2", w.seite == 2)
dreh(false)
fall("Seite 2 links: Seite 1", w.seite == 1)
Wf.knopf(w, "weiter", nil, 19)
fall("Seitenzähler antippen: 1 -> 2", w.seite == 2)
Wf.knopf(w, "weiter", nil, 20)
Wf.knopf(w, "weiter", nil, 21)
fall("Seitenzähler antippen: 3 -> 1", w.seite == 1)
w.dialog = "frage"
dreh(true)
fall("Drehrad bei offener Rückfrage: nichts", w.seite == 1)

print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
