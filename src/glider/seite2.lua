-- Glider: Seite 2 «Elektrik» nach der Linie (Konzept Abschnitt 4 «Seite 2 Elektrik»). Oben die Akkus, je Akku eine
-- Spalte (Antriebsakku zuerst, dann die übrigen zugewiesenen Akkus): Name und Zellenzahl oben links, Gesamtspannung
-- oben rechts (Grösse 34, 1 Nachkommastelle), darunter je Zelle ein senkrechter Balken (ab 7 Zellen zwei Reihen)
-- bzw. ohne Zellensensor ein waagrechter Balken für den ganzen Akku, unten «Δ» und «MIN». In der Antriebsspalte
-- stehen zusätzlich Akku-%, Verbrauch und Strom. Unten der Empfang: gesamt (RX VFR), 2,4 GHz und 900 MHz, nur Zeilen
-- mit zugeordnetem Sensor; der Balken zeigt den Wert, auf den der Alarm schaut, der andere steht klein daneben.
-- Vollbild: Akku-Zone y 82 bis 322, Empfang y 328 bis 474. Kompaktfenster: y 41 bis 191 und y 196 bis 311.
-- Texte, Farben und Anteile bereitet S.vorbereiten im wakeup vor; S.zeichne zeichnet nur.
local S = {}
local floor, max, min = math.floor, math.max, math.min

local TYP = { "LiPo", "LiFe", "NiMH" }                       -- Bezeichnungen der Akkuarten (in allen Sprachen gleich)
local LEER = { 3.30, 2.80, 1.00 }                            -- Zellspannung leer je Art
local VOLL = { 4.20, 3.60, 1.45 }                            -- Zellspannung voll je Art

-- Anteil 0..1 einer Zellspannung zwischen leer und voll
local function anteil(z, typ)
  if z == nil then return nil end
  local lo, hi = LEER[typ] or LEER[1], VOLL[typ] or VOLL[1]
  return max(0.04, min(1, (z - lo) / (hi - lo)))
end

-- «4S LiPo» (eingestellte Zellenzahl, sonst gemessene), ohne Zellenzahl nur die Art
local function bezeichnung(a)
  local n = a.S or (a.n > 0 and a.n or nil)
  local t = TYP[a.typ] or TYP[1]
  if n then return string.format("%.0f", n) .. "S " .. t end
  return t
end

-- eine Akku-Spalte vorbereiten
local function akku(w, Z, i, antrieb)
  local C, T, g = Z.C, w.T, w.g
  local a = w.ak[i]
  local st = w.v.st and w.v.st["a" .. i]
  local name = antrieb and T.eAntrieb or (a.rolle == 1 and T.eEmpf or string.format(T.eAkku, tostring(i)))
  local k = { titel = name .. " " .. bezeichnung(a), u = a.summe and (Z.zahl(a.summe, 1) .. " V"), st = st,
    rechts = w.akMin[i] and (T.tiefst .. " " .. Z.zahl(w.akMin[i], 1) .. " V") or nil }
  if a.zellen and a.n > 0 then
    local gw, ga = g["z" .. i .. "Warn"], g["z" .. i .. "Alarm"]
    local z = {}
    for n = 1, a.n do
      local x = a[n]
      local f = C.gruen
      if x and ga and x < ga then f = C.rot elseif x and gw and x < gw then f = C.orange end
      z[n] = { x and Z.zahl(x, 2) or "-", anteil(x, a.typ) or 0, f,
        f == C.gruen and C.weiss or (f == C.rot and C.sRot or C.sOrange) }
    end
    k.zellen = z
    if a.diff then k.links = "Δ " .. Z.zahl(a.diff, 2) .. " V" end
  else
    -- nur Gesamtspannung: ein Balken für den ganzen Akku (Akku-%), darunter % und die mittlere Zelle
    k.anteil = a.p and a.p / 100
    k.farbe = Z.stufenFarbe(st, C.gruen)
    if a.S == nil then
      k.unter, k.unterF = T.zellenEinstellen, C.sOrange
    else
      local t = a.p and (string.format("%.0f", a.p) .. " %") or nil
      if a.mittel then t = (t and (t .. "  ") or "") .. T.zelleMittel .. " " .. Z.zahl(a.mittel, 2) .. " V" end
      k.unter, k.unterF = t, C.weiss
    end
  end
  if antrieb then                                          -- Antriebsspalte: Akku-%, Verbrauch, Strom
    local v = w.v
    -- ohne Sensor entfällt der Wert, die anderen rücken nach (Linie); [1] = Akku-% (Zustandsfarbe)
    local an = {}
    if a.p and (k.zellen or a.S == nil) then an[1] = { string.format("%.0f", a.p) .. " %", true } end   -- sonst steht % unter dem Balken
    if v.mah then an[#an + 1] = { Z.tausend(v.mah) .. " mAh" } end
    if v.strom then an[#an + 1] = { Z.zahl(v.strom, 1) .. " A" } end
    if #an > 0 then k.antrieb = an end
  end
  return k
end

function S.vorbereiten(w, Z, L)
  local v, c, T, g = w.v, w.cfg, w.T, w.g
  local C = Z.C
  local sp = {}
  local ai = v.antrieb
  if ai and not (w.ak[ai] and w.ak[ai].da) then ai = nil end
  if ai then sp[1] = akku(w, Z, ai, true) end
  for i = 1, 3 do                                          -- übrige: zugewiesen, nicht der Antriebsakku, nicht Rolle Antrieb
    local a = w.ak[i]
    if a and a.da and i ~= ai and a.rolle ~= 2 then sp[#sp + 1] = akku(w, Z, i, false) end
  end
  -- Empfang: gesamt (RX VFR), 2,4 GHz, 900 MHz. Die Zeile, deren Wert der angezeigte Empfang ist (v.link), trägt
  -- dessen Zustand und den Tiefstwert MIN; VFR-Bänder unter «VFR Warnung unter (je Band)» sind orange.
  local z = {}
  local mitMin = false
  local function zeile(name, x, vfr, klein)
    local st
    if x ~= nil and x == v.link then
      st = v.st and v.st.rssi
      if not mitMin and w.rssiMin then
        mitMin = true
        local m = T.tiefst .. " " .. string.format("%.0f", w.rssiMin) .. (vfr and " %" or " dB")
        klein = klein and (klein .. "  " .. m) or m
      end
    elseif vfr and x and g.vfrW and x < g.vfrW then st = 1 end
    z[#z + 1] = { name, x and (string.format("%.0f", x) .. (vfr and " %" or " dB")), x and max(0, min(1, x / 100)),
      Z.stufenFarbe(st, C.gruen), klein, st }
  end
  local zwei = v.zweiBand
  if c.rxvfr or v.rxvfr then zeile("VFR", v.rxvfr, true) end
  if c.vfr or v.vfr24 then
    zeile(T.e24, v.vfr24, true, (zwei and v.rssi24) and ("RSSI " .. string.format("%.0f", v.rssi24) .. " dB") or nil)
  elseif c.rssi or v.rssi24 or (v.rssi and not zwei) then
    zeile(zwei and T.e24 or "RSSI", zwei and v.rssi24 or v.rssi, false)
  end
  if c.vfr2 or v.vfr900 then
    zeile(T.e900, v.vfr900, true, v.rssi900 and ("RSSI " .. string.format("%.0f", v.rssi900) .. " dB") or nil)
  elseif c.rssi2 or v.rssi900 then
    zeile(T.e900, v.rssi900, false)
  end
  local se
  for _, r in ipairs(z) do if r[6] and (se == nil or r[6] > se) then se = r[6] end end
  w.e2 = { sp = sp, z = z, st = se }
end

-- eine Akku-Spalte zeichnen
local function spalte(w, L, Z, x, y, b, h, k)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  Z.kachel(L, x, y, b, h, k.st == 2 and C.rot or nil)
  local ty = y + (komp and 15 or 20) * s
  local ub = Z.wert(L, x + b - 12 * s, ty, k.u, komp and 22 or 34, Z.stufenSchrift(k.st, C.weiss), RIGHT, b * 0.45, true) or 0
  Z.text(L, x + 12 * s, ty, k.titel, komp and 12 or 14, k.st == 2 and C.titelAlarm or C.titel, LEFT, b - 30 * s - ub)
  local fg = komp and 10 or 13
  local fy = y + h - (komp and 11 or 18) * s
  if k.links then Z.text(L, x + 12 * s, fy, k.links, fg, C.titel, LEFT, b * 0.48) end
  if k.rechts then Z.text(L, x + b - 12 * s, fy, k.rechts, fg, C.titel, RIGHT, b * 0.48) end
  local unten = fy - (komp and 10 or 16) * s
  local an = k.antrieb
  if an then                                               -- Akku-%, Verbrauch, Strom eine Zeile über dem Fuss
    local ag = komp and 12 or 15
    local ay = fy - max((komp and 15 or 24) * s, (Z.hoehe(L, fg) + Z.hoehe(L, ag)) / 2 + 2)   -- nie über dem Fuss
    local tb = b - 24 * s
    local n = #an
    local mb = tb / n - 6 * s
    for j, e in ipairs(an) do
      local xx, au = x + 12 * s, LEFT                        -- 1: links; 2: links, rechts; 3: links, Mitte, rechts
      if j == n and n > 1 then xx, au = x + b - 12 * s, RIGHT elseif j == 2 then xx, au = x + b / 2, CENTERED end
      Z.wert(L, xx, ay, e[1], ag, e[2] and Z.stufenSchrift(k.st, C.weiss) or C.weiss, au, mb, true)
    end
    unten = ay - max((komp and 10 or 15) * s, Z.hoehe(L, ag) / 2 + 2)
  end
  local oben = y + (komp and 30 or 44) * s
  local z = k.zellen
  if z then
    local n = #z
    local reihen = n >= 7 and 2 or 1
    local je = (n + reihen - 1) // reihen
    local fb = (b - 24 * s) / je
    local vg = komp and 12 or 15                           -- Schrift der Zellwerte; schmale Spalten eine Stufe kleiner
    if fb < 40 * s then vg = komp and 10 or 12 end
    local vh = Z.hoehe(L, vg)
    local rh = (unten - oben) / reihen
    local bh = floor(min(rh - vh - 6 * s, ((reihen == 2) and (komp and 30 or 40) or (komp and 70 or 120)) * s))
    local bb = floor(min(44 * s, fb * 0.62))
    if bh < 4 then return end
    -- viele Zellen: einfache Rechtecke und direkte Aufrufe (Befehlsgrenze im paint, 3 × 12 Zellen)
    local l = lcd
    local rect, text = l.drawFilledRectangle, l.drawText
    Z.schrift(L, vg)
    local spur = C.spur
    local x0 = x + 12 * s + fb / 2 - bb / 2
    local dy = (rh - bh - vh - 4 * s) / 2
    local tyz = floor(bh + 3 * s)
    for i = 1, n do
      local r = (i - 1) // je
      local j = i - 1 - r * je
      local bx = floor(x0 + fb * j)
      local by = floor(oben + r * rh + dy)
      local e = z[i]
      l.color(spur)
      rect(bx, by, bb, bh)
      local fh = floor((bh - 4) * e[2])
      if fh > 0 then
        l.color(e[3])
        rect(bx + 2, by + bh - 2 - fh, bb - 4, fh)
      end
      l.color(e[4])
      text(bx + bb // 2, by + tyz, e[1], CENTERED)
    end
  else
    -- ohne Zellensensor: ein waagrechter Balken für den ganzen Akku (34 hoch), darunter % und mittlere Zelle
    local bh = (komp and 22 or 34) * s
    local my = (oben + unten) / 2
    local py = k.unter and (komp and 10 or 14) * s or 0
    Z.balken(L, x + 12 * s, my - bh / 2 - py, b - 24 * s, bh, k.anteil, k.farbe)
    if k.unter then Z.text(L, x + b / 2, my + bh / 2 + 4 * s, k.unter, komp and 12 or 15, k.unterF, CENTERED, b - 24 * s, true) end
  end
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T = Z.C, L.W, L.H, L.gp, L.s, w.T
  local komp = L.kompakt
  local e = w.e2
  local y0 = L.y0
  local hA = floor((komp and 150 or 240) * s)
  local yE = y0 + hA + g
  local hE = H - g - yE
  if not e then
    Z.kachel(L, g, y0, W - 2 * g, hA)
    Z.kachel(L, g, yE, W - 2 * g, hE)
    return
  end
  -- Akkus
  local n = #e.sp
  if n == 0 then                                           -- kein Akku zugewiesen: leere Kachel mit Strich
    Z.kachel(L, g, y0, W - 2 * g, hA)
    Z.text(L, g + 12 * s, y0 + (komp and 15 or 20) * s, T.akku, komp and 12 or 14, C.titel, LEFT, W / 2)
    Z.strich(L, W / 2, y0 + hA / 2, 30, C.grau, CENTERED)
  end
  local b = (W - (n + 1) * g) / max(1, n)
  for i = 1, n do spalte(w, L, Z, g + (i - 1) * (b + g), y0, b, hA, e.sp[i]) end
  -- Empfang
  local bE = W - 2 * g
  Z.kachel(L, g, yE, bE, hE, e.st == 2 and C.rot or nil)
  Z.text(L, g + 12 * s, yE + (komp and 13 or 17) * s, T.link, komp and 12 or 14, e.st == 2 and C.titelAlarm or C.titel, LEFT, bE * 0.5)
  local z = e.z
  if #z == 0 then
    Z.strich(L, g + bE / 2, yE + hE / 2, 22, C.grau, CENTERED)
    return
  end
  local r0 = yE + (komp and 36 or 48) * s
  local rs = min((komp and 26 or 32) * s, (yE + hE - 10 * s - r0) / max(1, #z - 1))
  -- Spalten aus den Texten: Name, Balken, Wert, rechts klein der zweite Wert bzw. MIN
  local lg, vg, kg = komp and 10 or 13, komp and 13 or 16, komp and 10 or 12
  local lx = g + 12 * s
  local nb, vb, kb2 = 0, 0, 0
  for _, r in ipairs(z) do
    nb = max(nb, Z.breite(L, r[1], lg))
    if r[2] then vb = max(vb, Z.breite(L, r[2], vg) + 4) end
    if r[5] then kb2 = max(kb2, Z.breite(L, r[5], kg)) end
  end
  local bx = lx + max(nb + 10 * s, (komp and 78 or 98) * s)
  local rechts = g + bE - 12 * s
  local wx0 = rechts - kb2 - 16 * s                    -- rechte Kante des Werts
  local bl = min(bE * 0.42, wx0 - vb - 10 * s - bx)
  local wx = bx + bl + 10 * s + vb
  local bh = max(6, floor((komp and 10 or 14) * s))
  for i, r in ipairs(z) do
    local ym = r0 + (i - 1) * rs
    Z.text(L, lx, ym, r[1], lg, C.titel, LEFT, bx - lx - 6 * s)
    if bl > 8 then Z.balken(L, bx, ym - bh / 2, bl, bh, r[3], r[4]) end
    Z.wert(L, wx, ym, r[2], vg, Z.stufenSchrift(r[6], C.weiss), RIGHT, vb + 4, true)
    if r[5] then Z.text(L, rechts, ym, r[5], kg, C.titel, RIGHT, rechts - wx - 8 * s) end
  end
end

return S
