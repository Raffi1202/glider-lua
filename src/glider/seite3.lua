-- Glider: Seite 3 «Flüge» nach der Linie (Konzept Abschnitt 4 «Seite 3 Flüge», Entscheide 3 A und 7 A). Links ohne
-- Wahl GESAMT (8 Höchst- und Summenwerte aus den gespeicherten Flügen und dem laufenden Flug), mit Wahl die Werte des
-- gewählten Flugs (Dauer, Start und Ausklinkhöhe, Motor, Max. Höhe, Max. Steigen/Sinken, Min. Empfänger-Akku; ohne
-- Sensor entfällt der Wert, die anderen rücken nach) und darunter «Zeit je Flugphase» in 2 Spalten. Rechts die Liste
-- mit Kopfzeile (neueste oben, laufender Flug zuerst mit Akzentrand), darunter «Ø pro Flug» und die Pfeilknöpfe.
-- Knopfreihe: GESAMT | FLUG n LÖSCHEN | ÜBERSICHT ZURÜCKSETZEN (Löschen und Zurücksetzen mit Rückfrage).
-- Vollbild: zwei Felder 391 breit, y 82 bis 428, Knopfreihe 40 hoch bei y 434. Kompaktfenster: zwei Felder 384 und
-- 385 breit, y 41 bis 274, Knopfreihe 32 hoch. Zeichnet nur; Werte aus w.liste, w.flug, w.wahl, Texte aus w.T.
local S = {}
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

-- Zahl mit Vorzeichen (+4,2 / -3,1)
local function vz(Z, x, d)
  local t = Z.zahl(abs(x), d)
  if x > 0 then return "+" .. t elseif x < 0 then return "-" .. t end
  return t
end

-- Pfeil-Knopf zum Blättern der Liste (Dreieck statt Text, in allen Sprachen gleich)
local function pfeil(w, L, Z, id, x, y, b, h, hoch, aktiv)
  local C = Z.C
  local f = aktiv and C.weiss or C.grau
  Z.knopf(w, L, id, x, y, b, h, "", aktiv and C.titel or C.rand, false, 14)
  local g = max(4, floor(min(b, h) * 0.18))
  local cx, cy = floor(x + b / 2), floor(y + h / 2)
  lcd.color(f)
  if hoch then
    lcd.drawFilledTriangle(cx - g, cy + g // 2, cx + g, cy + g // 2, cx, cy - g)
  else
    lcd.drawFilledTriangle(cx - g, cy - g // 2, cx + g, cy - g // 2, cx, cy + g)
  end
end

-- Summe der gespeicherten Flüge für GESAMT (ohne den laufenden). Rechnet nur neu, wenn sich die Liste geändert hat
-- (Anzahl, erster oder letzter Flug). Aufruf im wakeup, solange die Seite sichtbar ist (rund 1'700 Befehle bei 40 Flügen).
function S.summe(w)
  local liste = w.liste or {}
  local n = #liste
  local m = w.s3Summe
  if m and m[1] == liste and m[2] == n and m[3] == liste[1] and m[4] == liste[n] then return m end
  local anz, zeit, hmax, akmax, steig, sink, lang, mot = 0, 0, nil, nil, nil, nil, nil, 0
  for i = 1, n do
    local f = liste[i]
    anz = anz + 1
    zeit = zeit + (f.t or 0)
    mot = mot + (f.mot or 0)
    if f.hmax and (hmax == nil or f.hmax > hmax) then hmax = f.hmax end
    if f.ak and (akmax == nil or f.ak > akmax) then akmax = f.ak end
    if f.vmax and (steig == nil or f.vmax > steig) then steig = f.vmax end
    if f.vmin and (sink == nil or f.vmin < sink) then sink = f.vmin end
    if f.t and (lang == nil or f.t > lang) then lang = f.t end
  end
  m = { liste, n, liste[1], liste[n], anz, zeit, hmax, akmax, steig, sink, lang, mot }
  w.s3Summe = m
  return m
end

-- Beschriftung so weit kürzen (mit Punkt), bis sie in die Breite m passt (kleine Fenster, einzeilige Werte).
-- Erste Länge aus dem Verhältnis der Breiten geschätzt, dann in 2er-Schritten; Ergebnis je Fenstergrösse gemerkt
-- (L.kz, Befehlsgrenze: 8 Phasen einzeilig in 480 x 272).
local function kuerzen(Z, L, t, gr, m)
  local kz = L.kz
  if not kz then kz = {} L.kz = kz end
  local key = t .. "|" .. gr .. "|" .. floor(m)
  local r = kz[key]
  if r then return r end
  r = t
  local b = Z.breite(L, t, gr)
  if b > m and #t > 4 then
    local n = max(4, floor(#t * m / b))
    r = Z.kurz(t, n)
    while #r > 4 and n > 4 and Z.breite(L, r, gr) > m do
      n = n - 2
      r = Z.kurz(t, n)
    end
  end
  kz[key] = r
  return r
end

-- Paare { Beschriftung, Wert } in 2 Spalten ab y in der Höhe h zeichnen (Zeilen gleich hoch). Beschriftung über dem
-- Wert in Schrift bg/wg; passt das nicht, übereinander in der kleinen Schrift bk/wk; passt auch das nicht, auf einer
-- Zeile (Beschriftung links, Wert rechts, Schrift bk/wk).
-- messen = true: nichts zeichnen, nur die Kürzungen merken (S.vorbereiten, Befehlsgrenze im paint)
-- sp = 1: eine Spalte (schmale Fenster, damit Beschriftung und Wert nebeneinander passen); sonst 2 Spalten
local function raster(L, Z, D, x, y, b, h, bg, wg, bk, wk, messen, sp)
  local C, s = Z.C, L.s
  local n = #D
  if n == 0 then return end
  sp = sp or 2
  local reihen = (n + sp - 1) // sp
  local zh = h / reihen
  local sb = b / sp - 18 * s
  local fb, fw
  if sp == 2 then
    if zh >= Z.hoehe(L, bg) + Z.hoehe(L, wg) + 2 then fb, fw = bg, wg
    elseif zh >= Z.hoehe(L, bk) + Z.hoehe(L, wk) + 2 then fb, fw = bk, wk end
  end
  if fb then
    local hb, hw = Z.hoehe(L, fb), Z.hoehe(L, fw)
    local so = b / 2 - 8 * s                                   -- übereinander: fast die ganze Spaltenbreite
    local pad = max(0, (zh - hb - hw - 2) / 2)
    local ku = L.kzU
    if not ku then ku = {} L.kzU = ku end
    local kf = ku[fb]
    if not kf then kf = {} ku[fb] = kf end
    for i, d in ipairs(D) do
      local t = kf[d[1]]                                       -- lange Beschriftung nie über den Rand (gemerkt
      if not t then t = kuerzen(Z, L, d[1], fb, so) kf[d[1]] = t end   -- je Fenster und Schrift: so ist fest)
      if not messen then
        local cx = x + ((i - 1) % 2) * (b / 2)
        local cy = y + ((i - 1) // 2) * zh
        Z.text(L, cx, cy + pad + hb / 2, t, fb, d[3] or C.titel, LEFT, so)
        Z.wert(L, cx, cy + pad + hb + 2 + hw / 2, d[2], fw, C.weiss, LEFT, so, true)
      end
    end
  else
    for i, d in ipairs(D) do
      local cx = x + ((i - 1) % sp) * (b / sp)
      local cy = y + ((i - 1) // sp) * zh + zh / 2
      local vb
      if messen then
        vb = d[2] and Z.breite(L, d[2], wk) or 0                -- wie Z.wert, solange der Wert passt
        if vb > sb * 0.55 then vb = nil end                      -- Schrift würde kleiner: der paint kürzt selbst
      else
        vb = Z.wert(L, cx + sb, cy, d[2], wk, C.weiss, RIGHT, sb * 0.55, true) or 0
      end
      if vb then
        local m = sb - vb - 6 * s
        local t = d[1]                                         -- einzeilig: passt die Beschriftung nicht, zuerst die
        if d[4] and Z.breite(L, t, bk) > m then t = d[4] end   -- Kurzform (d[4]), damit nicht zweimal nur «Max.» steht
        t = kuerzen(Z, L, t, bk, m)
        if not messen then Z.text(L, cx, cy, t, bk, d[3] or C.titel, LEFT, m) end
      end
    end
  end
end

-- Masse der Seite (Vollbild und Kompakt)
local function masse(L)
  local H, W, g, s, komp = L.H, L.W, L.gp, L.s, L.kompakt
  local kh = max(floor((komp and 32 or 40) * s), L.tipp)
  local bl = (W - 3 * g) / 2
  return kh, H - L.y0 - kh - 2 * g, bl, 2 * g + bl
end

-- links: Werte des gewählten Flugs (sel = { Nummer, Flug, Anzeigenummer }). messen = true: nichts zeichnen, nur die
-- Kürzungen der Beschriftungen merken (S.vorbereiten im wakeup und beim Antippen).
local function gewaehlt(w, L, Z, sel, messen)
  local C, g, s, T = Z.C, L.gp, L.s, w.T
  local komp = L.kompakt
  local _, h, bl = masse(L)
  local y0 = L.y0
  local tg = komp and 14 or 17
  local ty = y0 + (komp and 17 or 18) * s
  local bg, wg = komp and 10 or 12, komp and 17 or 22
  local bk, wk = komp and 10 or 12, komp and 12 or 15
  local oben = (komp and 30 or 36) * s
  local lx, lb = g + 12 * s, bl - 18 * s
  local f = sel[2]
  local nr = string.format("%.0f", sel[3])
  if not messen then
    Z.text(L, lx, ty, string.format(sel[1] == 0 and T.flugLaeuft or T.flug, nr), tg, C.weiss, LEFT, bl - 24 * s, true)
  end
  local art = T.artName and T.artName[(f.art or 0) + 1] or ""
  local ak = f.ak and (Z.tausend(f.ak) .. " m") or nil
  local start = (art ~= "" and ak) and (art .. " " .. ak) or (art ~= "" and art) or ak
  local ss
  if f.vmax or f.vmin then
    ss = (f.vmax and vz(Z, f.vmax, 1) or "-") .. " / " .. (f.vmin and vz(Z, f.vmin, 1) or "-") .. " m/s"
  end
  local D = {
    { T.dauer, Z.zeit(f.t) }, { T.dStart, start }, { T.dMotor, (f.mot and f.mot > 0) and Z.zeit(f.mot) or nil },
    { T.dHoehe, f.hmax and (Z.tausend(f.hmax) .. " m") }, { T.dSteigSink, ss },
    { T.dRx, f.rxmin and (Z.zahl(f.rxmin, 1) .. " V") },
  }
  for i = #D, 2, -1 do if D[i][2] == nil then table.remove(D, i) end end   -- ohne Sensor: Wert entfällt
  local hb, hw = Z.hoehe(L, bg), Z.hoehe(L, wg)
  local paar = hb + hw + 2 + 6 * s
  local rv = (#D + 1) // 2
  local hv, sp = min(rv * paar, (h - oben) * 0.5), 2
  if rv * paar > (h - oben) * 0.5 then
    -- Beschriftung und Wert passen nicht übereinander: eine Zeile je Wert, in einer Spalte, solange das in
    -- zwei Drittel der Höhe geht (zwei Spalten wären in kleinen Fenstern zu schmal für «Schlepp 285 m»)
    local z1 = max(Z.hoehe(L, bk), Z.hoehe(L, wk)) + 3 * s
    if #D * z1 <= (h - oben) * 0.67 then hv, sp = #D * z1, 1 end
  end
  raster(L, Z, D, lx, y0 + oben, lb, hv, bg, wg, bk, wk, messen, sp)
  -- darunter: Zeit je Flugphase in 2 Spalten (bis 5 Phasen Beschriftung und Wert übereinander, mehr kleiner)
  local py = y0 + oben + hv + (komp and 4 or 6) * s
  local pth = Z.hoehe(L, bg)
  if not messen then
    Z.text(L, lx, py + pth / 2, T.dPhasen, bg, C.titel, LEFT, lb)
    Z.rechteck(lx, py + pth + 3 * s, lb, 1, C.linie)
  end
  local ph = f.ph or {}
  local P = {}
  for i, p in ipairs(ph) do P[i] = { tostring(p[1] or ""), Z.zeit(p[2]) } end
  local y1 = py + pth + 6 * s
  local h1 = y0 + h - 6 * s - y1
  if #P <= 5 then h1 = min(h1, ((#P + 1) // 2) * paar) end   -- feste Zeilenhöhe, Phasen oben (nicht über die Höhe verteilt)
  if #P == 0 then
    if not messen then Z.strich(L, lx + 10 * s, y1 + min(h1, 40 * s) / 2, wg, C.grau, LEFT) end
  elseif #P <= 5 then
    raster(L, Z, P, lx, y1, lb, h1, bg, wg, bk, wk, messen)
  else
    raster(L, Z, P, lx, y1, lb, h1, bk, wk, bk, wk, messen)
  end
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T, kl = Z.C, L.W, L.H, L.gp, L.s, w.T, L.klein
  local komp = L.kompakt
  local liste, lf = w.liste or {}, w.flug
  local y0 = L.y0
  local kh, h, bl, xr = masse(L)
  local br = W - g - xr
  Z.kachel(L, g, y0, bl, h)
  Z.kachel(L, xr, y0, br, h)

  -- Liste: laufender Flug (Nr. 0 = laufend) zuerst, dann neueste oben
  -- Einträge nur bei Bedarf bilden (nicht alle 40 je Bild, Befehlsgrenze): Position k → { Nr., Flug, Anzeigenummer }
  local nL, o = #liste, lf and 1 or 0
  local nE = nL + o
  local function eintrag(k)
    if k < 1 or k > nE then return nil end
    if k == 1 and lf then return { 0, lf, nL + 1 } end
    local i = nL - (k - 1 - o)
    return { i, liste[i], i }
  end
  local sel, selK = nil, nil
  local wl = w.wahl
  if wl == 0 and lf then selK = 1
  elseif wl and wl >= 1 and wl <= nL then selK = nL - wl + 1 + o end
  if selK then sel = eintrag(selK) end
  if sel == nil then w.wahl = nil end

  local tg = komp and 14 or 17                             -- Feldtitel
  local ty = y0 + (komp and 17 or 18) * s
  local bg, wg = komp and 10 or 12, komp and 17 or 22     -- Beschriftung / Wert (Linie)
  local bk, wk = komp and 10 or 12, komp and 12 or 15     -- einzeilig in kleinen Fenstern
  local oben = (komp and 30 or 36) * s
  local lx, lb = g + 12 * s, bl - 18 * s
  if sel then
    gewaehlt(w, L, Z, sel, false)
  else
    -- links: GESAMT (Summe der gespeicherten Flüge rechnet der wakeup; hier kommt nur der laufende Flug dazu)
    local m = w.s3Summe or S.summe(w)
    local anz, zeit, hmax, akmax, steig, sink, lang, mot = m[5], m[6], m[7], m[8], m[9], m[10], m[11], m[12]
    if lf then
      anz = anz + 1
      zeit = zeit + (lf.t or 0)
      mot = mot + (lf.mot or 0)
      if lf.hmax and (hmax == nil or lf.hmax > hmax) then hmax = lf.hmax end
      if lf.ak and (akmax == nil or lf.ak > akmax) then akmax = lf.ak end
      if lf.vmax and (steig == nil or lf.vmax > steig) then steig = lf.vmax end
      if lf.vmin and (sink == nil or lf.vmin < sink) then sink = lf.vmin end
      if lf.t and (lang == nil or lf.t > lang) then lang = lf.t end
    end
    local da = anz > 0
    w.s3Anz, w.s3Zeit = anz, zeit
    Z.text(L, lx, ty, T.gesamt, tg, C.weiss, LEFT, bl - 24 * s, true)
    local G = {
      { T.gFluege, string.format("%.0f", anz) }, { kl and T.gZeitK or T.gZeit, da and Z.zeit(zeit) or nil, nil, T.gZeitE },
      { T.gHoehe, hmax and (Z.tausend(hmax) .. " m"), nil, T.gHoeheE },
      { kl and T.gAkK or T.gAk, akmax and (Z.tausend(akmax) .. " m"), nil, T.gAkE },
      { T.gSteig, steig and (vz(Z, steig, 1) .. " m/s"), nil, T.gSteigE }, { T.gSink, sink and (vz(Z, sink, 1) .. " m/s"), nil, T.gSinkE },
      { T.gLang, lang and Z.zeit(lang), nil, T.gLangE }, { T.gMotor, da and Z.zeit(mot) or nil, nil, T.gMotorE },
    }
    raster(L, Z, G, lx, y0 + oben, lb, h - oben - 6 * s, bg, wg, bk, wk)
  end

  -- rechts: Liste mit Kopfzeile Nr | Dauer | Start | Ausklinkhöhe
  Z.text(L, xr + 12 * s, ty, T.fluege, tg, C.weiss, LEFT, br * 0.5, true)
  if nE > 0 and not kl then Z.text(L, xr + br - 12 * s, ty, T.antippen, komp and 11 or 13, C.titel, RIGHT, br * 0.45) end
  -- Spalten Nr | Dauer (rechtsbündig) | Startart | Ausklinkhöhe (rechtsbündig); in kleinen Fenstern enger, damit
  -- Startart und Ausklinkhöhe Platz haben (dort ohne «läuft», der Akzentrand zeigt den laufenden Flug)
  local sp = kl and { xr + 10 * s, xr + br * 0.34, xr + br * 0.40, xr + br - 10 * s }
    or { xr + 14 * s, xr + br * 0.36, xr + br * 0.62, xr + br - 14 * s }
  local yk = y0 + (komp and 40 or 42) * s
  local hg = komp and 10 or 12
  local kopf = { T.nr, T.dauer, T.lStart, T.lAk }
  -- Ausklinkhöhe (rechtsbündig) darf «Start» (linksbündig ab sp[3]) nicht berühren, sonst die Kurzform
  if Z.breite(L, kopf[4], hg) > sp[4] - sp[3] - Z.breite(L, kopf[3], hg) - 10 * s then kopf[4] = T.lAkK end
  for i = 1, 4 do Z.text(L, sp[i], yk, kopf[i], hg, C.titel, i == 1 and LEFT or (i == 3 and LEFT or RIGHT)) end
  local yl = y0 + (komp and 49 or 51) * s
  Z.rechteck(xr + 10 * s, yl, br - 20 * s, 1, C.linie)
  local fuss = max(floor((komp and 30 or 36) * s), L.tipp + 2)   -- unten: Ø pro Flug und Pfeilknöpfe
  local ys = yl + 4 * s
  local platz = y0 + h - fuss - 2 * s - ys
  local sicht = max(1, min(6, floor(platz / L.tipp)))   -- Zeilen sind antippbar: nie niedriger als L.tipp
  local rh = platz / sicht
  local ab = max(0, min(w.lAb or 0, nE - sicht))
  if selK then                                         -- gewählter Flug bleibt sichtbar (Drehrad)
    if selK <= ab then ab = selK - 1 elseif selK > ab + sicht then ab = selK - sicht end
  end
  w.lAb, w.sicht = ab, sicht
  if nE == 0 then
    Z.text(L, xr + br / 2, ys + platz / 2, T.keineFluege, 16, C.titel, CENTERED, br - 20 * s)
  end
  local zg = komp and 14 or 17
  local bNr = sp[2] - sp[1] - Z.breite(L, "0:00:00", zg)
  local bArt = sp[4] - sp[3] - Z.breite(L, "000 m", zg) - 6 * s
  for k = 1, sicht do
    local r = eintrag(k + ab)
    if r == nil then break end
    local yy = ys + (k - 1) * rh
    local gewaehlt = k + ab == selK
    local laeuft = r[1] == 0
    local rx, rb = xr + 6 * s, br - 12 * s
    if laeuft then                                     -- laufender Flug: Akzentrand 2 px
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.akzent)
      Z.rund(rx + 2, yy + 3, rb - 4, rh - 6, 6 * s - 2, gewaehlt and C.wahl or C.kachel)
    elseif gewaehlt then
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.wahl)
    end
    local f = r[2]
    local nr = string.format("%.0f", r[3])
    if laeuft and not kl then nr = nr .. " " .. T.laeuft end
    local art = T.artK and T.artK[(f.art or 0) + 1] or ""
    local ym = yy + rh / 2
    Z.text(L, sp[1], ym, nr, zg, C.weiss, LEFT, bNr, gewaehlt)
    Z.wert(L, sp[2], ym, Z.zeit(f.t), zg, C.weiss, RIGHT, nil, gewaehlt)
    if art ~= "" then Z.text(L, sp[3], ym, art, zg, C.titel, LEFT, bArt) end
    Z.wert(L, sp[4], ym, f.ak and (Z.tausend(f.ak) .. " m"), zg, C.weiss, RIGHT, nil, gewaehlt)
    Z.ziel(w, "wahl", xr, yy, br, rh, r[1])
  end

  -- unten im Listenfeld: Ø pro Flug, rechts die Pfeilknöpfe (nur wenn die Liste länger ist als der Platz)
  local fy = y0 + h - fuss
  local pb = 0
  if nE > sicht then
    local ph = min(fuss - 4, max(L.tipp, 30 * s))
    pb = max(L.tipp, 44 * s)
    local py = fy + (fuss - ph) / 2 - 2 * s
    pfeil(w, L, Z, "ab", xr + br - 10 * s - pb, py, pb, ph, false, ab < nE - sicht)
    pfeil(w, L, Z, "auf", xr + br - 16 * s - 2 * pb, py, pb, ph, true, ab > 0)
    pb = 2 * pb + 12 * s
  end
  local anz, zeit = w.s3Anz, w.s3Zeit
  if not anz then
    local m = w.s3Summe or S.summe(w)
    anz, zeit = m[5] + (lf and 1 or 0), m[6] + (lf and lf.t or 0)
  end
  if anz > 0 then
    Z.text(L, xr + 12 * s, fy + fuss / 2 - 2 * s, string.format(T.proFlug, Z.zeit(zeit / anz)), komp and 12 or 14, C.titel, LEFT,
      br - 24 * s - pb)
  end
  w.s3Anz, w.s3Zeit = nil, nil

  -- Knopfreihe: GESAMT (Nebenknopf), FLUG n LÖSCHEN und ÜBERSICHT ZURÜCKSETZEN (oranger Rand, mit Rückfrage)
  local kb, ky = (W - 4 * g) / 3, H - g - kh
  local kg = komp and 14 or 15
  Z.knopf(w, L, "gesamt", g, ky, kb, kh, T.gesamt, C.titel, false, kg, C.weiss)
  Z.knopf(w, L, sel and "loeschen" or nil, 2 * g + kb, ky, kb, kh,
    sel and string.format(T.flugLoeschen, string.format("%.0f", sel[3])) or T.flugLoeschen0,
    sel and C.orange or C.rand, false, kg, sel and C.weiss or C.grau)
  local rt = T.uebersichtReset
  if Z.breite(L, rt, kg) > kb - 14 * s then rt = T.zuruecksetzen end
  Z.knopf(w, L, "reset", 3 * g + 2 * kb, ky, kb, kh, rt, C.orange, false, kg, C.weiss)
end

-- Im wakeup und gleich nach dem Antippen: Kürzungen der Beschriftungen für den gewählten Flug in L.kz merken, damit
-- der erste paint nach der Wahl nicht messen muss (Befehlsgrenze, 480 x 272 mit 8 Phasen).
function S.vorbereiten(w, Z, L)
  local nr = w.wahl
  if nr == nil or L == nil then return end
  local f = nr == 0 and w.flug or (w.liste or {})[nr]
  if f == nil then return end
  if w.s3Vorb == f and w.s3VorbL == L then return end
  w.s3Vorb, w.s3VorbL = f, L
  gewaehlt(w, L, Z, { nr, f, nr == 0 and (#w.liste + 1) or nr }, true)
end

return S
