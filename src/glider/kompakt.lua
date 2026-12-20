-- Glider: Seite 1 im Kompaktfenster (Ethos-Layout mit Kopf- und Fussleiste: 784 x 316 bei X20/X18RS, 630 x 258 bei
-- X14, 472 x 210 bei X18 und Twin X Lite). Raster der Linie: Leiste 36 (K.leiste, der Kern ruft sie auf allen drei Seiten), vier Ringe
-- 48/9 (y 41, 144 hoch: Vario mit Nullmarke oben, Höhe, Antriebsakku bzw. beim reinen Segler Empfang, RX-Akku),
-- darunter zwei Reihen mit je vier Feldern (Phase und Zeit, Ausklinkhöhe, Max. Höhe, Ø Steigen 20 s, Speed, Strom,
-- Verbrauch, Thermik-Gewinn). Seiten 2 und 3 zeichnen seite2.lua und seite3.lua auch im Kompaktfenster.
-- Zeichnet nur: Werte aus w.v, w.flug, w.ak, w.th, w.ueb, Texte aus w.T.
local K = {}
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

-- Kompaktleiste nach der Linie (784 × 316): y 0–36, links die Flugzeit, dann die Pillen (26 hoch: Zustand mindestens
-- 90 breit und blinkend bei Alarm, Motor nur beim E-Segler, Flugphase), rechts der Empfang. Eine Warnung, ein Alarm
-- oder ein Hinweis ersetzt die Pillen durch eine breite Pille mit dem Grund; w.sdLeiste (Studio-Hinweis) ebenso, wenn
-- nichts anderes ansteht. w.sdAusruf: «!» links neben dem Empfang. Kein Seitenzähler (Wischen und Drehrad).
local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }
-- Feldtitel: passt er nicht in die Feldbreite b, die Kurzform (gemerkt je Fenster)
local function titelPasst(L, Z, t, kurz, b)
  local c = L.kpT
  if not c then c = {} L.kpT = c end
  local r = c[t]
  if not r then
    r = (Z.breite(L, t, 12) > b - 24 * L.s) and kurz or t
    c[t] = r
  end
  return r
end

-- Name der Flugphase so kürzen, dass «Name 00:00» in Wertgrösse in das Feld passt (gemerkt je Fenster und Name)
local function phasenName(L, Z, pn, b)
  local c = L.kpN
  if not c then c = {} L.kpN = c end
  local r = c[pn]
  if not r then
    local m, rz, n = b - 22 * L.s, Z.breite(L, " 00:00", 22), #pn
    r = pn
    while n > 4 and Z.breite(L, r, 22) + rz > m do
      n = n - 1
      r = Z.kurz(pn, n)
    end
    c[pn] = r
  end
  return r
end

function K.leiste(w, L, Z)
  local C, s, W, T, v, fl = Z.C, L.s, L.W, w.T, w.v, w.flug
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local zt = Z.zeit(fl and fl.t or 0)
  Z.text(L, x, sb / 2, zt, 18, C.weiss, LEFT, nil, true)
  x = x + Z.breite(L, zt, 18) + 12 * s
  local rt = Z.link(v.link, v.linkVfr)                  -- «VFR 97 %», sonst «RSSI 80 dB», immer beschriftet
  local rb = 0
  if rt then
    rb = Z.breite(L, rt, 15)
    Z.text(L, W - 8 * s, sb / 2, rt, 15, Z.stufenSchrift((v.st or {}).rssi, C.weiss), RIGHT)
  end
  local rest = W - 8 * s - rb - 12 * s
  if w.sdAusruf then
    local r = max(7, floor(9 * s + 0.5))
    Z.ausruf(L, rest - r, sb / 2)
    rest = rest - 2 * r - 8 * s
  end
  local ph = max(18, floor(26 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local mt, mf, tf
  if (w.nAktiv or 0) > 0 and w.meldText then
    mt, mf, tf = w.meldText, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.auf or C.dunkel
  elseif w.hinweis then
    mt, mf, tf = w.hinweis, C.akzent, C.dunkel
  elseif w.sdLeiste then
    mt, mf, tf = w.sdLeiste, C.grundHinweis, C.hinweisSchrift
  end
  if mt and rest - x > 40 then
    Z.rund(x, py, rest - x, ph, ph / 2, mf)
    Z.text(L, x + (rest - x) / 2, sb / 2, mt, 16, tf, CENTERED, rest - x - 12 * s)
    return
  end
  local ab = max(4, floor(6 * s))
  local function pille(t, fb, voll, mind, tf2)
    local b = max(mind or 0, Z.breite(L, t, gr) + ph * 0.8)
    if x + b > rest then b = rest - x end
    if b < ph * 1.5 then return end
    Z.pille(L, x, py, b, ph, t, fb, voll, gr, tf2)
    x = x + b + ab
  end
  pille(T[w.zustand] or "", C[ZUSTAND_FARBE[w.zustand] or "grau"], not (w.stufe == 2 and w.blink), 90 * s)
  if v.motor then
    local k = L.klasse ~= "L" and "K" or ""
    if v.motor == "laeuft" then pille(T["motorLaeuft" .. k], C.akzent, true)
    elseif v.motor == "aus" then pille(T["motorAus" .. k], C.gruen, false)
    else pille(T["motorEin" .. k], C.orange, false) end
  end
  local pn = w.phaseAnz or w.phaseName
  if pn then pille(Z.kurz(pn, L.klasse == "L" and 18 or 10), C.akzent, false, nil, C.weiss) end
end

-- Vario-Ring (Glider): Ring der Linie ohne Füllbogen, dazu der Bogen von der Null oben nach rechts (steigen, grün)
-- bzw. links (sinken, Akzent) und die Nullmarke oben. mitte = -1 … 1. Geometrie wie Z.ring in linie.lua; passt
-- keine Ringgrösse, zeigt Z.ring den Wert als Kachel und hier wird nichts dazugezeichnet.
local function varioRing(Z, L, x, y, b, h, k, mitte)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  local oben, unten = (komp and 24 or 32) * s, (komp and 22 or 28) * s
  local frei = h - oben - unten
  local ra, st = (komp and 48 or 66) * s, (komp and 9 or 12) * s
  if frei < ra * 1.71 or b < 2 * ra + 12 * s then
    ra, st = 48 * s, 9 * s
    if frei < ra * 1.71 or b < 2 * ra + 12 * s then return Z.ring(L, x, y, b, h, k) end
  end
  k.anteil = nil
  Z.ring(L, x, y, b, h, k)
  local cx, cy = x + b / 2, y + oben + ra + (frei - ra * 1.71) / 2
  local a = max(-1, min(1, mitte or 0)) * 135
  if a > 0 then Z.bogen(cx, cy, ra - st, ra, 360, 360 + a, k.farbe or C.gruen)
  elseif a < 0 then Z.bogen(cx, cy, ra - st, ra, 360 + a, 360, k.farbe or C.akzent) end
  Z.rechteck(cx - 1, cy - ra - 2 * s, 2, st + 4 * s, C.weiss)   -- Nullmarke oben
end

local function einh(t, sonst)
  if t == nil or t == "" then return sonst end
  return t
end

local function steig(Z, x)
  if x == nil then return nil end
  return (x >= 0 and "+" or "-") .. Z.zahl(abs(x), 1)
end

-- Zeit in der aktuellen Flugphase
local function phasenZeit(w)
  local f, pn = w.flug, w.phaseName
  if not (f and pn) then return nil end
  for _, p in ipairs(f.ph or {}) do
    if p[1] == pn then return p[2] end
  end
  return nil
end

function K.zeichne(w, L, Z)
  local C, H, g, T, v, f, c = Z.C, L.H, L.gp, w.T, w.v, w.flug, w.cfg
  local st, ueb = v.st or {}, w.ueb or {}
  local y1, b, hr = L.y0, L.spB, L.ringH
  local eh = einh(w.eh.h, "m")
  -- 1 Vario um die Null oben
  local sk = c.skala or 5
  varioRing(Z, L, Z.spalte(L, 1), y1, b, hr, { titel = T.kVario, wert = steig(Z, v.vs), einheit = "m/s",
    farbe = (v.vs and v.vs >= 0) and C.gruen or C.akzent }, v.vs and v.vs / sk or 0)
  -- 2 Höhe: Bogen bis zum Höhenalarm, sonst bis zum nächsten Hunderter über der höchsten Höhe
  local ref = w.g and w.g.hAlarm
  if not ref then ref = math.ceil(max(f and f.hmax or 0, v.h or 0, 1) / 100) * 100 end
  if ref < 10 then ref = 10 end
  Z.ring(L, Z.spalte(L, 2), y1, b, hr, { titel = T.kHoehe, wert = v.h and Z.tausend(v.h), einheit = eh,
    anteil = v.h and v.h / ref or 0, farbe = Z.stufenFarbe(st.h, C.akzent), st = st.h, akzent = ueb.h and C.gruen or nil })
  -- 3 Antriebsakku; reiner Segler ohne Antriebsakku: Empfang
  local ia = v.antrieb
  if ia or c.modell == 2 then
    local a = ia and w.ak[ia] or {}
    local sa = ia and st["a" .. ia]
    local n = a.S or ((a.n or 0) > 0 and a.n or nil)
    local u = a.summe and (Z.zahl(a.summe, 1) .. " V")
    if u and n then u = string.format("%.0f", n) .. "S " .. u end
    Z.ring(L, Z.spalte(L, 3), y1, b, hr, { titel = T.kAntrieb, wert = a.p and string.format("%.0f", a.p), einheit = "%",
      anteil = a.p and a.p / 100 or 0, farbe = Z.stufenFarbe(sa, C.gruen), st = sa, unten = u,
      akzent = (ia and ueb["a" .. ia]) and C.gruen or nil })
  else
    local zb
    if v.zweiBand then
      local b24, b9 = v.rssi24, v.rssi900
      if v.linkVfr then b24, b9 = v.vfr24, v.vfr900 end
      zb = (b24 and string.format("%.0f", b24) or "-") .. " / " .. (b9 and string.format("%.0f", b9) or "-")
    end
    local art = v.link and (v.linkVfr and "VFR" or "RSSI") or nil
    Z.ring(L, Z.spalte(L, 3), y1, b, hr, { titel = T.kLink, wert = v.link and string.format("%.0f", v.link),
      einheit = v.link and (v.linkVfr and "%" or "dB") or nil, anteil = v.link and v.link / 100 or 0,
      farbe = Z.stufenFarbe(st.rssi, C.gruen), st = st.rssi, unten = (art and zb) and (art .. " " .. zb) or art,
      akzent = ueb.rssi and C.gruen or nil })
  end
  -- 4 Empfängerakku (1 Nachkommastelle wie überall)
  local ie = v.empf
  local ae = ie and w.ak[ie] or {}
  local se = ie and st["a" .. ie]
  Z.ring(L, Z.spalte(L, 4), y1, b, hr, { titel = T.kEmpf, wert = ae.summe and Z.zahl(ae.summe, 1), einheit = "V",
    anteil = ae.p and ae.p / 100 or 0, farbe = Z.stufenFarbe(se, C.gruen), st = se,
    unten = ie and w.akMin[ie] and (T.tiefst .. " " .. Z.zahl(w.akMin[ie], 1) .. " V"),
    akzent = (ie and ueb["a" .. ie]) and C.gruen or nil })

  -- Felder: zwei Reihen zu vier
  local y2 = y1 + hr + g
  local hf = (H - y2 - 2 * g) / 2
  local pn = w.phaseName or w.phaseText
  local pz = phasenZeit(w)
  local th = w.th
  local felder = {
    -- Titel «PHASE», Wert «<Name> <Zeit>» wie in der Skizze («Thermik 1:40»); der Name wird nötigenfalls gekürzt
    { titel = T.kPhase, wert = pz and ((pn and (phasenName(L, Z, pn, b) .. " ") or "") .. Z.zeit(pz))
      or (pn and phasenName(L, Z, pn, b)), akzent = pn and C.akzent },
    { titel = T.kAusklink, wert = f and f.ak and (Z.tausend(f.ak) .. " " .. eh) },
    { titel = T.kHoechst, wert = f and f.hmax and (Z.tausend(f.hmax) .. " " .. eh) },
    { titel = T.kMittel, wert = w.vMittel and (steig(Z, w.vMittel) .. " m/s"), farbe = w.vMittel and w.vMittel > 0.2 and C.sGruen or nil },
    { titel = titelPasst(L, Z, T.kSpeed, T.kSpeedK, b), wert = v.speed and (Z.tausend(v.speed) .. " " .. einh(w.eh.speed, "km/h")) },
    { titel = T.kStrom, wert = v.strom and (Z.zahl(v.strom, 1) .. " A") },
    { titel = T.kMah, wert = v.mah and (Z.tausend(v.mah) .. " mAh") },
    { titel = titelPasst(L, Z, T.kThermik, T.kThermikK, b), wert = th and th.gew and ((th.gew >= 0 and "+" or "-") .. Z.tausend(abs(th.gew)) .. " " .. eh),
      zusatz = th and th.dauer and Z.zeit(th.dauer), farbe = th and th.an and C.sGruen or nil },
  }
  for i, k in ipairs(felder) do
    Z.feld(L, Z.spalte(L, (i - 1) % 4 + 1), y2 + ((i - 1) // 4) * (hf + g), b, hf, k)
  end
end

return K
