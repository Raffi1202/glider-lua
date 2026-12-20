-- Glider: Seite 1 «Flug» nach der Linie (eigene Aufteilung, Konzept Abschnitt 5 «Glider»). Oben drei Kacheln
-- 38 / 31 / 31 % (im Menü wählbar: Vario, Höhe, Flugzeit, Antriebsakku, Empfängerakku, Empfang, Geschwindigkeit,
-- Thermik-Gewinn), in der Mitte der Verlauf (Vario oder Höhe, im Menü abschaltbar), unten eine Leiste mit bis zu
-- drei Werten. Kachel: Radius 8, Rand 1, Titel 14 links oben, Wert 42 (passt er nicht: 34) rechts, Balken links in
-- der Zustandsfarbe (überwachter Wert) bzw. in Akzent (Entscheid 2 A), zwei Zusatzzeilen unten. Rand und Abstand 6,
-- Inhalt ab y 82. Zeichnet nur: Werte aus w.v, w.flug, w.ak, w.ueb, Texte aus w.T.
local S = {}
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

-- Steigen als Text mit Vorzeichen, z. B. «+2,4»
local function steig(Z, x)
  if x == nil then return nil end
  return (x >= 0 and "+" or "-") .. Z.zahl(abs(x), 1)
end

local function einh(t, sonst)
  if t == nil or t == "" then return sonst end
  return t
end

-- Höhengewinn der aktuellen oder letzten Thermik als Text, z. B. «+85 m»; nil = keine Thermik in diesem Flug.
local function gewinn(w, Z)
  local th = w.th
  if not (th and th.gew) then return nil end
  return (th.gew >= 0 and "+" or "-") .. Z.tausend(abs(th.gew)) .. " " .. einh(w.eh.h, "m")
end
S.gewinn = gewinn

-- Zeit in der aktuellen Flugphase
local function phasenZeit(w)
  local f, pn = w.flug, w.phaseName
  if not (f and pn) then return nil end
  for _, p in ipairs(f.ph or {}) do
    if p[1] == pn then return p[2] end
  end
  return nil
end

-- Kachelrahmen der Linie: Kachel (Alarm: roter Rahmen 3 px), Balken links, Titel 14 links oben
local function rahmen(w, L, Z, x, y, b, h, titel, st, ueb)
  local C, s = Z.C, L.s
  local alarm = st == 2
  Z.kachel(L, x, y, b, h, alarm and C.rot or nil)
  Z.rechteck(x + 4 * s, y + 10 * s, max(2, floor(4 * s + 0.5)), h - 20 * s, Z.stufenFarbe(st, ueb and C.gruen or C.akzent))
  Z.text(L, x + 16 * s, y + 19 * s, titel, 14, alarm and C.titelAlarm or C.titel, LEFT, b - 28 * s)
end

-- Wert im Grossfeld: Grösse 42, passt der Text nicht, Grösse 34 (darin schrumpft er weiter, wenn nötig)
local function grosswert(L, Z, x, ym, t, farbe, maxB)
  local gr = 42
  if t and Z.breite(L, t, 42) > maxB then gr = 34 end
  Z.wert(L, x, ym, t, gr, farbe, RIGHT, maxB, true)
end

-- Zusatzzeile unten in der Kachel: Beschriftung 12 grau links, Wert 14 rechts
local function zeile(L, Z, x, ym, b, label, wert, lf)
  local C, s = Z.C, L.s
  local lb = 0
  if label and label ~= "" then lb = Z.text(L, x + 16 * s, ym, label, 12, lf or C.titel, LEFT, b * 0.6) end
  if wert ~= false then Z.wert(L, x + b - 12 * s, ym, wert, 14, C.weiss, RIGHT, max(20, b - lb - 36 * s)) end
end

local function kachel(w, L, Z, typ, x, y, b, h)
  local C, s, T, v, f = Z.C, L.s, w.T, w.v, w.flug
  local st, ueb = v.st or {}, w.ueb or {}
  local z1, z2 = y + h - 38 * s, y + h - 16 * s
  local vy = y + (30 * s + h - 46 * s) / 2               -- Mitte zwischen Titel und Zusatzzeilen
  local mb = b - 28 * s
  local kl = L.klein
  if typ == 1 then                                         -- Vario mit Säule rechts
    rahmen(w, L, Z, x, y, b, h, T.vario, nil, false)
    local bb = max(8, floor(16 * s))
    local bx, by = x + b - 14 * s - bb, y + 14 * s
    local bh = z1 - 14 * s - by
    local sk = (w.cfg.skala or 5)
    local mitte = by + bh / 2
    Z.rund(bx, by, bb, bh, 3 * s, C.spur)
    if v.vs then
      local a = max(-1, min(1, v.vs / sk))
      local hh = abs(a) * (bh / 2 - 2)
      if hh >= 1 then Z.rechteck(bx + 2, a >= 0 and mitte - hh or mitte, bb - 4, hh, a >= 0 and C.gruen or C.akzent) end
    end
    Z.rechteck(bx - 3 * s, mitte - 1, bb + 6 * s, 2, C.weiss)
    local t = v.vs and (steig(Z, v.vs) .. " m/s") or nil
    grosswert(L, Z, bx - 10 * s, vy, t, (v.vs and v.vs > 0.2) and C.sGruen or C.weiss, bx - x - 26 * s)
    zeile(L, Z, x, z1, b, kl and T.mittelK or T.mittel, w.vMittel and (steig(Z, w.vMittel) .. " m/s"))
    zeile(L, Z, x, z2, b, T.hoechst, f and f.vmax and (steig(Z, f.vmax) .. " m/s"))
  elseif typ == 2 then                                     -- Höhe
    rahmen(w, L, Z, x, y, b, h, T.hoehe, st.h, ueb.h)
    local e = " " .. einh(w.eh.h, "m")
    grosswert(L, Z, x + b - 12 * s, vy, v.h and (Z.tausend(v.h) .. e), Z.stufenSchrift(st.h, C.weiss), mb)
    zeile(L, Z, x, z1, b, T.hoechst, f and f.hmax and (Z.tausend(f.hmax) .. e))
    zeile(L, Z, x, z2, b, kl and T.ausklinkK or T.ausklink, f and f.ak and (Z.tausend(f.ak) .. e))
  elseif typ == 3 then                                     -- Flugzeit mit Flugphase
    rahmen(w, L, Z, x, y, b, h, T.flugzeit, nil, false)
    grosswert(L, Z, x + b - 12 * s, vy, Z.zeit(f and f.t or 0), C.weiss, mb)
    local pn = w.phaseName or w.phaseText
    zeile(L, Z, x, z1, b, pn and (kl and Z.kurz(pn, 9) or (L.klasse == "M" and Z.kurz(pn, 13) or Z.kurz(pn, 20))) or T.phase,
      Z.zeit(phasenZeit(w)), pn and (Z.sf()[C.akzent] or C.akzent) or nil)
    if w.cfg.modell == 2 then
      zeile(L, Z, x, z2, b, T.motor, Z.zeit(f and f.mot or 0))
    else
      zeile(L, Z, x, z2, b, T.flugNr, tostring(#w.liste + 1))
    end
  elseif typ == 4 then                                     -- Antriebsakku
    local i = v.antrieb
    local a = i and w.ak[i] or {}
    local sa = i and st["a" .. i]
    rahmen(w, L, Z, x, y, b, h, T.antrieb, sa, i and ueb["a" .. i])
    grosswert(L, Z, x + b - 12 * s, vy, a.p and string.format("%.0f %%", a.p), Z.stufenSchrift(sa, C.weiss), mb)
    zeile(L, Z, x, z1, b, T.spannung, a.summe and (Z.zahl(a.summe, 1) .. " V"))
    zeile(L, Z, x, z2, b, T.zelleMittel, a.tief and (Z.zahl(a.tief, 2) .. " V"))
  elseif typ == 5 then                                     -- Empfängerakku (1 Nachkommastelle wie überall)
    local i = v.empf
    local a = i and w.ak[i] or {}
    local sa = i and st["a" .. i]
    rahmen(w, L, Z, x, y, b, h, T.empfAkku, sa, i and ueb["a" .. i])
    grosswert(L, Z, x + b - 12 * s, vy, a.summe and (Z.zahl(a.summe, 1) .. " V"), Z.stufenSchrift(sa, C.weiss), mb)
    zeile(L, Z, x, z1, b, T.akkuProz, a.p and string.format("%.0f %%", a.p))
    zeile(L, Z, x, z2, b, T.tiefst, i and w.akMin[i] and (Z.zahl(w.akMin[i], 1) .. " V"))
  elseif typ == 6 then                                     -- Empfang
    rahmen(w, L, Z, x, y, b, h, T.link, st.rssi, ueb.rssi)
    grosswert(L, Z, x + b - 12 * s, vy, Z.link(v.link, v.linkVfr), Z.stufenSchrift(st.rssi, C.weiss), mb)
    if v.zweiBand then                                     -- 0.7.2: beide Bänder (besseres Band gross)
      local b24, b9 = v.rssi24, v.rssi900
      if v.linkVfr then b24, b9 = v.vfr24, v.vfr900 end
      zeile(L, Z, x, z1, b, T.zweiBand, (b24 and string.format("%.0f", b24) or "-") .. " / " ..
        (b9 and string.format("%.0f", b9) or "-") .. (v.linkVfr and " %" or " dB"))
    end
    zeile(L, Z, x, z2, b, T.tiefst, Z.link(w.rssiMin, v.linkVfr, false))
  elseif typ == 8 then                                     -- Höhengewinn Thermik
    local th = w.th
    rahmen(w, L, Z, x, y, b, h, T.thermikT, nil, false)
    grosswert(L, Z, x + b - 12 * s, vy, gewinn(w, Z), (th and th.an) and C.sGruen or C.weiss, mb)
    zeile(L, Z, x, z1, b, T.thDauer, th and th.dauer and Z.zeit(th.dauer))
    zeile(L, Z, x, z2, b, th and (th.an and T.thJetzt or T.thLetzte) or "", false)
  else                                                     -- Geschwindigkeit
    rahmen(w, L, Z, x, y, b, h, T.speed, nil, false)
    local e = " " .. einh(w.eh.speed, "km/h")
    grosswert(L, Z, x + b - 12 * s, vy, v.speed and (Z.tausend(v.speed) .. e), C.weiss, mb)
    zeile(L, Z, x, z2, b, T.hoechst, w.speedMax and (Z.tausend(w.speedMax) .. e))
  end
end

-- Verlauf als durchgehende Linie, 2 px dick (zwei Linien übereinander). y(v) rechnet den Wert in die Bildzeile um.
-- Mit Nulllinie pm: über null Farbe fo, darunter fu; ein Abschnitt, der die Null kreuzt, wird dort geteilt.
-- false/fehlende Werte unterbrechen die Linie.
local function linie(vl, px, sw, y, pm, fo, fu)
  local dl, col = lcd.drawLine, lcd.color
  local akt
  local function seg(x1, y1, x2, y2, fb)
    if fb ~= akt then col(fb); akt = fb end
    dl(x1, y1, x2, y2)
    dl(x1, y1 + 1, x2, y2 + 1)
  end
  local lx, ly, lo
  for i, v in ipairs(vl) do
    if v then
      local xx, yy = floor(px + (i - 0.5) * sw), floor(y(v))
      local o = pm == nil or yy <= pm
      if lx then
        if o == lo then
          seg(lx, ly, xx, yy, o and fo or fu)
        else
          local xm = floor(lx + (xx - lx) * (pm - ly) / (yy - ly))
          seg(lx, ly, xm, pm, lo and fo or fu)
          seg(xm, pm, xx, yy, o and fo or fu)
        end
      end
      lx, ly, lo = xx, yy, o
    else
      lx = nil
    end
  end
end

-- Verlauf: Kachel ohne Balken, Titel 14 links oben, rechts die Thermik-Schwelle (Vario)
local function verlauf(w, L, Z, x, y, b, h)
  local C, s, T, c = Z.C, L.s, w.T, w.cfg
  local art = c.verlauf or 1
  local titel = string.format(art == 1 and T.verlaufV or T.verlaufH, tostring(c.verlaufMin or 2))
  Z.kachel(L, x, y, b, h)
  Z.text(L, x + 16 * s, y + 19 * s, titel, 14, C.titel, LEFT, b * 0.5)
  local th = w.g.thAb or 1
  if art == 1 and not L.klein then
    Z.text(L, x + b - 12 * s, y + 19 * s, string.format(T.thLinie, Z.zahl(th, 1)), 12, C.titel, RIGHT, b * 0.45)
  end
  local px, pw = x + 44 * s, b - 56 * s
  local py, ph = y + 34 * s, h - 42 * s
  if ph < 10 then return end
  local vl = w.vl or {}
  local n = 60
  local sw = pw / n
  local fl = 12
  if art == 1 then
    local sk = c.skala or 5
    local pm = py + ph / 2
    local f = ph / 2 / sk
    Z.text(L, px - 8 * s, py + 4, "+" .. sk, fl, C.titel, RIGHT)
    Z.text(L, px - 8 * s, pm, "0", fl, C.titel, RIGHT)
    Z.text(L, px - 8 * s, py + ph - 4, "-" .. sk, fl, C.titel, RIGHT)
    Z.rechteck(px, pm, pw, 1, C.grau)
    -- Thermik-Schwelle: dünne durchgehende Linie in Nebentext-Farbe (0.9.1), unter der Kurve
    if th < sk then Z.rechteck(px, floor(pm - th * f), pw, 1, C.titel) end
    -- Verlauf als Linie (0.9.1): über null grün, darunter Akzent; am Nulldurchgang geteilt
    linie(vl, px, sw, function(v) return pm - max(-sk, min(sk, v)) * f end, pm, C.gruen, C.akzent)
  else
    local hm = 10
    for _, v in ipairs(vl) do if v and v > hm then hm = v end end
    hm = math.ceil(hm / 50) * 50
    Z.text(L, px - 8 * s, py + 4, Z.tausend(hm), fl, C.titel, RIGHT)
    Z.text(L, px - 8 * s, py + ph - 4, "0", fl, C.titel, RIGHT)
    Z.rechteck(px, py + ph, pw, 1, C.grau)
    local unten = py + ph
    linie(vl, px, sw, function(v) return unten - max(0, v) / hm * ph end, nil, C.akzent, C.akzent)
  end
  if #vl == 0 then Z.strich(L, px + pw / 2, py + ph / 2 - 14 * s, 30, C.grau, CENTERED) end
end

-- Ein Eintrag der Leiste unten: Beschriftung, Text, Stufe. nil = Eintrag weglassen.
local function leistenWert(w, L, Z, typ)
  local T, v, f = w.T, w.v, w.flug
  local st = v.st or {}
  if typ == 1 then return T.lVario, v.vs and (steig(Z, v.vs) .. " m/s"), nil
  elseif typ == 2 then return T.lHoehe, v.h and (Z.tausend(v.h) .. " " .. einh(w.eh.h, "m")), st.h
  elseif typ == 3 then return T.lZeit, Z.zeit(f and f.t or 0), nil
  elseif typ == 4 then
    local i = v.antrieb
    if w.cfg.modell ~= 2 and not i then return nil end
    local a = i and w.ak[i] or {}
    local t = a.p and string.format("%.0f %%", a.p)
    if t and a.summe and not L.klein then t = t .. " " .. Z.zahl(a.summe, 1) .. " V" end
    return T.lAntrieb, t, i and st["a" .. i]
  elseif typ == 5 then
    local i = v.empf
    local a = i and w.ak[i] or {}
    local t = a.summe and (Z.zahl(a.summe, 1) .. " V")
    if t and a.p and w.cfg.modell ~= 2 and not L.klein then t = t .. " " .. string.format("%.0f %%", a.p) end
    return T.lEmpf, t, i and st["a" .. i]
  elseif typ == 6 then return T.lLink, Z.link(v.link, v.linkVfr), st.rssi
  elseif typ == 7 then return T.lSpeed, v.speed and (Z.tausend(v.speed) .. " " .. einh(w.eh.speed, "km/h")), nil
  elseif typ == 8 then return T.lThermik, gewinn(w, Z), nil
  end
  return nil
end

function S.zeichne(w, L, Z)
  local C, W, H, gp, s = Z.C, L.W, L.H, L.gp, L.s
  local c = w.cfg
  local y0 = L.y0
  local hu = max(floor(52 * s), 30)
  local yu = H - gp - hu
  local mitV = (c.verlauf or 1) ~= 0
  local frei = yu - y0 - (mitV and 2 or 1) * gp
  local ha = mitV and floor(frei * 0.6) or frei
  local hv = frei - ha
  local b1 = (W - 4 * gp) * 0.38
  local b2 = (W - 4 * gp) * 0.31
  kachel(w, L, Z, c.k1 or 1, gp, y0, b1, ha)
  kachel(w, L, Z, c.k2 or 2, 2 * gp + b1, y0, b2, ha)
  kachel(w, L, Z, c.k3 or 3, 3 * gp + b1 + b2, y0, b2, ha)
  if mitV then verlauf(w, L, Z, gp, y0 + ha + gp, W - 2 * gp, hv) end

  -- Leiste unten: je Wert Beschriftung links (grau), Wert rechts, dünne Trennlinien
  local e = {}
  for i = 1, 3 do
    local typ = c["l" .. i]
    if typ and typ > 0 then
      local l, t, st = leistenWert(w, L, Z, typ)
      if l then e[#e + 1] = { l, t, st } end
    end
  end
  local st0
  for _, x in ipairs(e) do if x[3] == 2 then st0 = 2 end end
  Z.kachel(L, gp, yu, W - 2 * gp, hu, st0 == 2 and C.rot or nil)
  if #e == 0 then return end
  local cb = (W - 2 * gp) / #e
  for i, x in ipairs(e) do
    local x0 = gp + cb * (i - 1)
    if i > 1 then Z.rechteck(x0, yu + 10 * s, 1, hu - 20 * s, C.linie) end
    local lb = Z.text(L, x0 + 14 * s, yu + hu / 2, x[1], 13, C.titel, LEFT, cb * 0.45)
    Z.wert(L, x0 + cb - 14 * s, yu + hu / 2, x[2], 24, Z.stufenSchrift(x[3], C.weiss), RIGHT, cb - lb - 36 * s, true)
  end
end

return S
