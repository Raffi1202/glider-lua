-- Glider: Plätze einer Studio-Ansicht (Lua-Studio-Format v1, Abschnitte 6.3 und 7). Darstellungen: zahl, ring,
-- balken_w, balken_s, kurve, status. Nach dem Grundsatz «der PC denkt, die Funke zeigt» in zwei Teilen:
--   P.vorbereiten (im wakeup, je Aufruf einige Plätze): Wert, Text, Schrift, Farbe und Lage in eine Liste fertiger
--     Zeichenbefehle p.ops legen. Das kostet die meisten Befehle und wird auf mehrere Aufrufe verteilt.
--   P.zeichne (in paint): nur die Befehle ausführen. So bleibt paint auch mit 16 Plätzen unter der Befehlsgrenze.
-- Befehle: { "r", x, y, b, h, Farbe } Rechteck, { "t", Schrift, Farbe, x, y, Text, Ausrichtung },
--          { "b", cx, cy, r1, r2, a0, a1, Farbe } Bogen, { "k", gx, gy, gb, gh, Farbe } Kurve aus p.buf,
--          { "q", x, y, b, h, Radius, Randfarbe, Randbreite, Fläche } Kachel der Linie (Rand mit runden Ecken,
--          Innenfläche mit abgeschrägten Ecken), alles in einem Befehl (Befehlsgrenze im paint).
-- Linie (Etappe 2): Kachel Radius 8 mit Rand 1 (Alarm 3 in Rot), Balken links bzw. Streifen oben (Ring, Säule) in
-- der Zustandsfarbe, wenn der Wert überwacht wird, sonst im Akzent (Entscheid 2); Ring nur in den zwei Grössen der
-- Linie (66/12 oder 48/9), passt keine, zeigt der Platz den Wert als Zahl.
-- Spätere Plätze liegen oben. Werte, Zustände, Verläufe und Min/Max/Mittel liefert der Kern (w.wert, w.zustandVon,
-- p.buf, w.zs).
local P = {}
local floor, max, min = math.floor, math.max, math.min

-- Entwurfsgrösse für die Schriftwahl aus einer Höhe in Pixeln (Z rechnet gr * 1,25 * L.s)
local function gr(L, px) return px / (1.25 * L.s) end

local function anteil(p, x)
  if x == nil then return 0 end
  return max(0, min(1, (x - p.min) / (p.max - p.min)))
end
P.anteil = anteil          -- für den Kern beim Sammeln der Kurvenpunkte

local function text(Z, p, x)
  local a = p.a
  if x == nil then return nil end
  if a.zst then
    local z = a.zst[floor(x + 0.5)]
    return z and z[1] or tostring(x)
  end
  if a.zeit then return Z.zeit(x) end
  local t = Z.zahl(x, a.stellen)
  local ein = (a.dyn and Z.linkDb) and "dB" or a.einheit
  if ein ~= "" then t = t .. " " .. ein end
  return t
end

-- Farbe nach 6.3: Grenze erreicht (Alarm/Warnung) vor Stufen vor Normalfarbe
-- HELL: helles Design; Studio-Farben haben dann eine aufgehellte Fassung (…H, Stufen und Zustände an Stelle 3), beim Laden gerechnet
local HELL = false
local SF = {}      -- Flächenfarbe -> Schriftfarbe der Tabelle, mit der der Platz gerade zeichnet
local GRAU = 0     -- Farbe des Strichs «kein Wert» für den Platz, der gerade vorbereitet wird
local UEB = false  -- Platz, der gerade vorbereitet wird: Wert überwacht (eingebaute oder Studio-Grenze)
local function farbe(p, x, st, normal, C)
  if st == 2 then return (HELL and p.farbeAlarmH or p.farbeAlarm) or C.rot end
  if st == 1 then return (HELL and p.farbeWarnH or p.farbeWarn) or C.orange end
  if p.stufen and x then
    local c, j = nil, HELL and 3 or 2
    for _, s in ipairs(p.stufen) do if x >= s[1] then c = s[j] end end
    if c then return c end
  end
  return (HELL and p.farbeH or p.farbe) or normal
end

local function titel(w, p)
  if p.titel then return p.titel end
  if p.a.lauf and w.phaseName then return w.phaseName end
  return p.a.name
end

local function zusatz(w, Z, p)
  if p.zusatz == "keine" then return nil end
  local s = w.zs and w.zs[p.key]
  if not s or s.n == 0 then return nil end
  local T = w.T
  if p.zusatz == "min" then return T.zMin .. " " .. (text(Z, p, s.min) or "")
  elseif p.zusatz == "max" then return T.zMax .. " " .. (text(Z, p, s.max) or "") end
  return T.zMittel .. " " .. (text(Z, p, s.sum / s.n) or "")
end

-- Text (oder Strich für «kein Wert») als Zeichenbefehl; ym = senkrechte Mitte, px = Schrifthöhe in Pixeln
local function tx(o, L, Z, x, ym, t, px, fb, ausr, maxB)
  if t == nil then
    local b = floor(px * 0.7)
    local d = max(2, floor(px * 0.09))
    if ausr == CENTERED then x = x - b / 2 elseif ausr == RIGHT then x = x - b end
    o[#o + 1] = { "r", floor(x), floor(ym - d / 2), b, d, GRAU }
    return
  end
  local f, h = Z.waehle(L, t, gr(L, px), maxB)
  o[#o + 1] = { "t", f, SF[fb] or fb, floor(x), floor(ym - h / 2), t, ausr or LEFT }
end

local function rechteck(o, x, y, b, h, fb)
  if b >= 1 and h >= 1 then o[#o + 1] = { "r", floor(x), floor(y), floor(b + 0.5), floor(h + 0.5), fb } end
end

-- Balken links (Kachel) bzw. Streifen oben (Ring, Säule): Zustandsfarbe, wenn überwacht, sonst Akzent
local function markeFarbe(Z, st, C)
  if UEB then return Z.stufenFarbe(st, C.gruen) end
  return C.akzent
end
local function balkenLinks(o, L, Z, p, st, C)
  local s = L.s
  if L.kompakt then rechteck(o, p.x + 3 * s, p.y + 8 * s, max(2, floor(3 * s + 0.5)), p.h - 16 * s, markeFarbe(Z, st, C))
  else rechteck(o, p.x + 4 * s, p.y + 10 * s, max(2, floor(4 * s + 0.5)), p.h - 20 * s, markeFarbe(Z, st, C)) end
end
local function streifenOben(o, L, Z, p, st, C, gross)
  local s = L.s
  rechteck(o, p.x + 10 * s, p.y + 3 * s, p.b - 20 * s, max(2, floor((gross and 4 or 3) * s + 0.5)), markeFarbe(Z, st, C))
end

-- Ringgrösse der Linie: { Aussenradius, Strich, Raum oben, Raum unten } oder nil (keine passt)
local RINGE = { { 66, 12, 32, 28 }, { 48, 9, 24, 22 } }
local function ringGroesse(L, b, h)
  local s = L.s
  for _, r in ipairs(RINGE) do
    local ra = r[1] * s
    if h - (r[3] + r[4]) * s >= ra * 1.71 and b >= 2 * ra + 12 * s then return ra, r[2] * s, r[3] * s, r[4] * s end
  end
  return nil
end

local VORB = {}

function VORB.zahl(o, w, L, Z, p, x, st, C)
  local tg = min(16, max(11, p.h * 0.2))
  balkenLinks(o, L, Z, p, st, C)
  tx(o, L, Z, p.x + 14 * L.s, p.y + tg * 0.75 + 4, titel(w, p), tg, C.titel, LEFT, p.b - 22 * L.s)
  local zt = zusatz(w, Z, p)
  local unten = zt and p.h >= 70 and tg or 0
  local vh = min(64, (p.h - tg - unten) * 0.62)
  tx(o, L, Z, p.x + p.b / 2, p.y + tg + 4 + (p.h - tg - unten - 4) / 2, text(Z, p, x), vh, farbe(p, x, st, C.weiss, C),
    CENTERED, p.b - 10)
  if unten > 0 then tx(o, L, Z, p.x + p.b / 2, p.y + p.h - tg * 0.7, zt, tg * 0.85, C.titel, CENTERED, p.b - 8) end
end

function VORB.ring(o, w, L, Z, p, x, st, C)
  local ra, sw, ob, un = ringGroesse(L, p.b, p.h)
  if not ra then return VORB.zahl(o, w, L, Z, p, x, st, C) end   -- keine Ringgrösse der Linie passt: als Zahl
  local s = L.s
  local gross = ra > 60 * s
  streifenOben(o, L, Z, p, st, C, gross)
  tx(o, L, Z, p.x + p.b / 2, p.y + (gross and 19 or 14) * s, titel(w, p), (gross and 14 or 12) * 1.25 * s,
    st == 2 and C.titelAlarm or C.titel, CENTERED, p.b - 16 * s)
  local cx, cy = p.x + p.b / 2, p.y + ob + ra + (p.h - ob - un - ra * 1.71) / 2
  local fb = farbe(p, x, st, C.akzent, C)
  o[#o + 1] = { "b", cx, cy, ra - sw, ra, 225, 495, C.spur }
  local a = anteil(p, x)
  if a > 0 then o[#o + 1] = { "b", cx, cy, ra - sw, ra, 225, 225 + 270 * a, fb } end
  local t = text(Z, p, x)
  local zg = gross and ((t and #t > 6) and 34 or 42) or ((t and #t > 6) and 20 or 24)
  tx(o, L, Z, cx, cy - 4 * s, t, zg * 1.25 * s, st and fb or C.weiss, CENTERED, 2 * (ra - sw) - 6 * s)
  local zt = zusatz(w, Z, p)
  if zt then tx(o, L, Z, cx, p.y + p.h - (gross and 16 or 12) * s, zt, (gross and 12 or 10) * 1.25 * s, C.titel, CENTERED, p.b - 16 * s) end
end

function VORB.balken_w(o, w, L, Z, p, x, st, C)
  local tg = min(16, max(11, p.h * 0.28))
  local fb = farbe(p, x, st, C.akzent, C)
  local l = 14 * L.s
  balkenLinks(o, L, Z, p, st, C)
  tx(o, L, Z, p.x + l, p.y + tg * 0.75 + 4, titel(w, p), tg, C.titel, LEFT, p.b * 0.5 - l)
  tx(o, L, Z, p.x + p.b - 8, p.y + tg * 0.75 + 4, text(Z, p, x), tg * 1.15, st and fb or C.weiss, RIGHT, p.b * 0.48)
  local by = p.y + tg + 8
  local bh = max(6, p.y + p.h - by - 8)
  rechteck(o, p.x + l, by, p.b - l - 8, bh, C.spur)
  local a = anteil(p, x)
  if a > 0 then rechteck(o, p.x + l + 2, by + 2, max(2, (p.b - l - 12) * a), bh - 4, fb) end   -- Spur als Rahmen
end

function VORB.balken_s(o, w, L, Z, p, x, st, C)
  local tg = min(16, max(11, p.b * 0.14))
  local fb = farbe(p, x, st, C.akzent, C)
  streifenOben(o, L, Z, p, st, C, false)
  tx(o, L, Z, p.x + p.b / 2, p.y + tg * 0.75 + 6, titel(w, p), tg, C.titel, CENTERED, p.b - 6)
  local vt = tg * 1.2
  local by = p.y + tg + 10
  local bh = max(10, p.y + p.h - by - vt - 6)
  local bb = min(p.b - 12, max(14, p.b * 0.4))
  local bx = p.x + (p.b - bb) / 2
  rechteck(o, bx, by, bb, bh, C.spur)
  local a = anteil(p, x)
  if a > 0 then rechteck(o, bx + 2, by + 2 + (bh - 4) * (1 - a), bb - 4, max(2, (bh - 4) * a), fb) end   -- Spur als Rahmen
  tx(o, L, Z, p.x + p.b / 2, p.y + p.h - vt * 0.6 - 2, text(Z, p, x), vt, st and fb or C.weiss, CENTERED, p.b - 6)
end

function VORB.kurve(o, w, L, Z, p, x, st, C)
  local tg = min(16, max(11, p.h * 0.16))
  local fb = farbe(p, x, st, C.akzent, C)
  local l = 14 * L.s
  balkenLinks(o, L, Z, p, st, C)
  tx(o, L, Z, p.x + l, p.y + tg * 0.75 + 4, titel(w, p), tg, C.titel, LEFT, p.b * 0.5 - l)
  tx(o, L, Z, p.x + p.b - 8, p.y + tg * 0.75 + 4, text(Z, p, x), tg * 1.15, st and fb or C.weiss, RIGHT, p.b * 0.48)
  local gx, gy = p.x + l, p.y + tg + 10
  local gb, gh = p.b - l - 8, p.y + p.h - gy - 8
  if gh < 8 then return end
  rechteck(o, gx, gy + gh, gb, 1, C.linie)
  o[#o + 1] = { "k", gx, gy, gb, gh, fb }
end

function VORB.status(o, w, L, Z, p, x, st, C)
  local tg = min(16, max(11, p.h * 0.22))
  balkenLinks(o, L, Z, p, st, C)
  tx(o, L, Z, p.x + 14 * L.s, p.y + tg * 0.75 + 4, titel(w, p), tg, C.titel, LEFT, p.b - 22 * L.s)
  local zst = p.a.zst
  local z = zst and x and zst[floor(x + 0.5)]
  tx(o, L, Z, p.x + p.b / 2, p.y + tg + 4 + (p.h - tg - 4) / 2, z and z[1] or text(Z, p, x), min(40, (p.h - tg) * 0.55),
    z and z[HELL and 3 or 2] or ((HELL and p.farbeH or p.farbe) or C.weiss), CENTERED, p.b - 10)
end

-- Wird der Wert überwacht? Eingebaute Grenze (w.ueb aus dem Kern) oder Grenze aus der Studio-Datei (sd.mon)
local LEER = {}
local EIGEN = { hoehe = "h", empfang = "rssi", akku1_zelle = "a1", akku2_zelle = "a2", akku3_zelle = "a3" }
local function ueberwacht(w, p)
  local sd, u = w.sd, w.ueb or LEER
  if sd and sd.mon then
    if not sd.monSet then
      sd.monSet = {}
      for _, m in ipairs(sd.mon) do sd.monSet[m.key] = true end
    end
    if sd.monSet[p.key] then return true end
  end
  local d = p.d
  if d.art ~= "lua" then return false end
  if d.s == "antrieb_proz" then
    local ia = (w.v or LEER).antrieb
    return ia ~= nil and u["a" .. ia] == true
  end
  local k = EIGEN[d.s]
  return k ~= nil and u[k] == true
end

-- Im wakeup: n Plätze ab w.pVorb vorbereiten (reihum). L und Z wie beim Zeichnen.
function P.vorbereiten(w, L, Z, A, n)
  local C0, hell = Z.C, Z.hell
  local pl = A.plaetze
  if #pl == 0 then return end
  Z.punkt = w.sp == 2
  Z.linkDb = w.v ~= nil and w.v.linkVfr == false
  for _ = 1, min(n, #pl) do
    local i = (w.pVorb or 0) % #pl + 1
    w.pVorb = i
    local p = pl[i]
    local o = {}
    -- Helles Design: Studio-Farben nur auf Plätzen ohne eigenen Hintergrund umrechnen. Mit eigenem Hintergrund bleiben
    -- die Schriftfarben der Datei; ist er dunkel, zeichnet der Platz mit der dunklen Tabelle (Titel, Nebentext, Werte).
    local C = C0
    HELL = hell
    if hell and p.hintergrund then
      HELL = false
      if p.hintergrundDunkel then C = Z.CD end
    end
    GRAU, SF = C.grau, (C == Z.C) and Z.sf() or LEER
    local st = p.d.art ~= "leer" and w.zustandVon(w, p.key, p.d) or nil
    UEB = p.d.art ~= "leer" and ueberwacht(w, p) or false
    -- Kachel der Linie: Radius 8, Rand 1 (Alarm 3 in Rot), Innenfläche mit abgeschrägten Ecken
    local d = st == 2 and max(2, floor(3 * L.s + 0.5)) or 1
    local rr = floor(8 * L.s)
    if rr * 2 + 1 > p.h then rr = floor((p.h - 1) / 2) end
    if rr * 2 + 1 > p.b then rr = floor((p.b - 1) / 2) end
    o[#o + 1] = { "q", floor(p.x), floor(p.y), floor(p.b), floor(p.h), rr,
      st == 2 and ((HELL and p.farbeAlarmH or p.farbeAlarm) or C.rot) or C.rand, d, p.hintergrund or C.kachel }
    if p.d.art ~= "leer" then
      local x = w.wert(w, p.d, p.key)
      VORB[p.dar](o, w, L, Z, p, x, st, C)
    end
    p.ops = o
  end
end

-- In paint: nur die vorbereiteten Befehle ausführen. Noch nicht vorbereitete Plätze bleiben leer.
local function kurve(p, o)
  local buf = p.buf
  if not buf or #buf < 2 then return end
  local gx, gy, gb, gh = o[2], o[3], o[4], o[5]
  lcd.color(o[6])
  local n, sp = #buf, gb / 119
  local x00, yu = gx + (119 - n) * sp, gy + gh
  local x0, y0 = nil, nil
  for i = 1, n, 3 do                                     -- jeder dritte Punkt: 40 Linien (Befehlsgrenze)
    local a = buf[i]
    if a then
      local xi, yi = floor(x00 + i * sp), floor(yu - a * gh)
      if x0 then lcd.drawLine(x0, y0, xi, yi) end
      x0, y0 = xi, yi
    else
      x0 = nil
    end
  end
end

function P.zeichne(w, L, Z, A)
  local font, color, rect, txt, kreis = lcd.font, lcd.color, lcd.drawFilledRectangle, lcd.drawText, lcd.drawFilledCircle
  for _, p in ipairs(A.plaetze) do
    local ops = p.ops
    if ops then
      for _, o in ipairs(ops) do
        local k = o[1]
        if k == "r" then color(o[6]) rect(o[2], o[3], o[4], o[5])
        elseif k == "t" then font(o[2]) color(o[3]) txt(o[4], o[5], o[6], o[7])
        elseif k == "q" then
          -- Kachel: Rand als Rechteck mit runden Ecken (zwei Rechtecke, vier Kreise), dann die Innenfläche
          local x, y, b, h, r, d = o[2], o[3], o[4], o[5], o[6], o[8]
          color(o[7])
          if r < 2 then rect(x, y, b, h)
          else
            rect(x + r, y, b - 2 * r, h)
            rect(x, y + r, b, h - 2 * r)
            local x2, y2 = x + b - r - 1, y + h - r - 1
            kreis(x + r, y + r, r) kreis(x2, y + r, r) kreis(x + r, y2, r) kreis(x2, y2, r)
          end
          if b - 2 * d >= 5 and h - 2 * d >= 5 then
            color(o[9])
            rect(x + d + 2, y + d, b - 2 * d - 4, h - 2 * d)
            rect(x + d, y + d + 2, b - 2 * d, h - 2 * d - 4)
          end
        elseif k == "b" then Z.bogen(o[2], o[3], o[4], o[5], o[6], o[7], o[8])
        else kurve(p, o) end
      end
    end
  end
end

-- R3: Ansicht a (andere Grösse) einmal auf W x H umrechnen. Die Fläche unter der eigenen Kopfzeile bzw. Leiste
-- (Kompakt 36 px, Vollbild Statusleiste, je skaliert) wird proportional auf die Fläche unter der Kopfzeile des echten
-- Fensters abgebildet. Zu kleine Plätze werden Zahl, sind sie auch dafür zu klein, fallen sie weg (gezählt).
local MIN = { zahl = { 90, 50 }, ring = { 110, 110 }, balken_w = { 140, 40 }, balken_s = { 50, 110 }, kurve = { 180, 90 },
  status = { 120, 40 } }
-- wie Z.layout: kompakt = flacher als 0,5; s = Massstab; Vollbild L.sb = floor(44 * s), Kompakt-Leiste floor(36 * s)
local function oben(W, H)
  if H < W * 0.5 then return floor(36 * min(W / 784, H / 316)) end
  return floor(44 * min(W / 800, H / 480))
end
function P.umrechnen(a, W, H)
  local ts, tz = oben(a.breite, a.hoehe), oben(W, H)
  local fx, fy = W / a.breite, (H - tz) / max(1, a.hoehe - ts)
  local neu, weg = { breite = a.breite, hoehe = a.hoehe, plaetze = {}, angepasst = true }, 0
  local function passt(d, b, h)
    local m = MIN[d]
    return m and b >= floor(m[1] * W / 800 + 0.5) and h >= floor(m[2] * W / 800 + 0.5)
  end
  for _, p in ipairs(a.plaetze) do
    local x0, x1 = floor(p.x * fx + 0.5), floor((p.x + p.b) * fx + 0.5)
    local y0 = tz + floor((max(p.y, ts) - ts) * fy + 0.5)
    local y1 = tz + floor((max(p.y + p.h, ts) - ts) * fy + 0.5)
    x0, x1, y0, y1 = max(0, x0), min(W, x1), max(tz, y0), min(H, y1)
    local b, h, d = x1 - x0, y1 - y0, p.dar
    if not passt(d, b, h) then d = "zahl" end
    if passt(d, b, h) then
      local q = setmetatable({ x = x0, y = y0, b = b, h = h, dar = d }, { __index = p })
      neu.plaetze[#neu.plaetze + 1] = q
    else
      weg = weg + 1
    end
  end
  return neu, weg
end

return P
