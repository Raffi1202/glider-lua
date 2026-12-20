-- Glider: Zeichen-Baukasten. Die gemeinsamen Bausteine der Linie (Raster, Farben, Ring, Kachel, Feld, Balken, Pille,
-- Knopf, Rückfrage, Zahl und Zeit …) kommen aus linie.lua (wörtliche Kopie, nie ändern); hier steht nur, was Glider
-- allein braucht: Studio-«!», Empfangstext, Schriftwahl für die Studio-Plätze und die Rückfrage aus w.dlg.
-- Kompaktleiste und Vario-Ring stehen in kompakt.lua (nur im Kompaktfenster geladen, spart Speicher im Vollbild).
-- Zeichnet nur, rechnet nichts aus.
local f, e = loadfile("linie.lua")
if not f then error(e, 0) end
local Z = f()
local floor, max, min = math.floor, math.max, math.min

-- Farbiger Text: im hellen Design sind Grün/Orange/Rot als Schrift zu blass (Kontrast). Diese Tabelle setzt eine
-- Flächenfarbe in die passende Schriftfarbe um (sGruen/sOrange/sRot). Gebaut je Designwechsel (Z.gen).
local SFG, SFT = -1, {}
function Z.sf()
  if SFG ~= Z.gen then
    local C = Z.C
    SFT = { [C.gruen] = C.sGruen, [C.orange] = C.sOrange, [C.rot] = C.sRot }
    SFG = Z.gen
  end
  return SFT
end

-- Pille mit Rand: Schrift in der Schriftfarbe der Randfarbe (im Hellen dunkleres Grün/Orange wie bisher bei Glider),
-- sonst wie linie.lua. Vorschlag für linie.lua (Bericht Etappe 2).
local pille0 = Z.pille
function Z.pille(L, x, y, b, h, t, farbe, voll, gr, tf)
  if not voll and tf == nil then tf = Z.sf()[farbe] or farbe end
  return pille0(L, x, y, b, h, t, farbe, voll, gr, tf)
end

-- Schriftwahl für Studio-Plätze (platz.lua legt fertige Zeichenbefehle mit Schrift-Handle an): dieselben Schriften
-- in derselben Reihenfolge wie linie.lua (gleiche Auswahl), Stufe über Z.stufe. Rückgabe: Schrift, Höhe, Breite.
-- Vorschlag für linie.lua: diese Funktion dort anbieten (die Schrifttabelle ist dort lokal).
local SCH
local function schriften()
  SCH = {}
  local kand = { FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL }
  for i = 1, 7 do
    local s = kand[i]
    if s ~= nil then
      lcd.font(s)
      local _, h = lcd.getTextSize("0")
      local n = #SCH
      if n == 0 or h > SCH[n][2] then SCH[n + 1] = { s, h } end
    end
  end
end
function Z.waehle(L, t, gr, maxB)
  if not SCH then schriften() end
  local i = min(Z.stufe(L, gr), #SCH)
  lcd.font(SCH[i][1])
  local b = lcd.getTextSize(t)
  if maxB then
    while b > maxB and i > 1 do
      i = i - 1
      lcd.font(SCH[i][1])
      b = lcd.getTextSize(t)
    end
  end
  return SCH[i][1], SCH[i][2], b
end

-- Ganze Zahl mit Tausendertrennung ab 10 000 (deutsch «12'400», englisch ohne). nil bleibt nil.
function Z.tausend(x)
  if x == nil then return nil end
  return Z.tsd(Z.zahl(x, 0))
end

-- Empfangswert als Text (Entscheid 10.12.2026): VFR in % («VFR 97 %»), sonst RSSI in dB («RSSI 80 dB»).
-- vfr = true, wenn der Wert VFR ist (v.linkVfr). mitName = false lässt «VFR»/«RSSI» weg. nil bleibt nil.
function Z.link(x, vfr, mitName)
  if x == nil then return nil end
  local t = string.format("%.0f", x) .. (vfr and " %" or " dB")
  if mitName ~= false then t = (vfr and "VFR " or "RSSI ") .. t end
  return t
end

-- Hinweis, wenn das Feld für die Anzeige zu klein ist.
function Z.zuKlein(w, L)
  local C = Z.C
  Z.text(L, L.W / 2, L.H / 2 - 12, tostring(w.name), 26, C.weiss, CENTERED, L.W - 8)
  Z.text(L, L.W / 2, L.H / 2 + 12, w.T.zuKlein, 20, C.titel, CENTERED, L.W - 8)
end

-- Studio-Hinweis «!»: orangener Punkt mit schwarzem «!» (Konzept: rechts in der Meldezeile, in allen Luas gleich)
function Z.ausruf(L, x, ym)
  local r = max(7, floor(9 * L.s + 0.5))
  lcd.color(Z.C.orange)
  lcd.drawFilledCircle(floor(x), floor(ym), r)
  Z.text(L, x, ym, "!", 14, Z.C.dunkel, CENTERED, nil, true)
  return 2 * r
end

-- Rückfrage über der Seite nach der Linie: w.dlg = { Titel, Zeile, Text Ja, Ziel Ja }. Links ABBRECHEN, rechts Ja.
function Z.dialog(w, L)
  local d = w.dlg
  if d == nil then return end
  Z.rueckfrage(w, L, d[1], d[2], w.T.abbrechen, "abbrechen", d[3], d[4])
end

return Z
