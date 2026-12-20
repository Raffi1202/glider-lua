-- Update-Test (0.10.0, Speicher-Linie 0.11.0): Einstellungen, Quellen und Flugliste mit der Vorversion schreiben und mit
-- der aktuellen Fassung lesen. Der Widget-Speicher arbeitet wie Ethos nach Reihenfolge der Aufrufe (nicht nach Namen),
-- die Datei daten/<Modell>.txt nach Namen. Jede Einstellung bekommt einen Wert ungleich dem Werk, damit ein Verlust
-- auffällt. Neue Einstellungen der aktuellen Fassung müssen mit dem Werk starten.
-- Quellen wie in Ethos: Sensoren, Schalterstellungen (SF oben = member 15), Schalter, Kanäle, logische Schalter.
-- system.getSource findet eine Quelle über { category, member, options } oder über den Namen; ein Fehlgriff liefert
-- wie Ethos eine Quelle mit Namen «---» (Kanal: leerer Name), nie nil.
-- Ab FORMAT 6 stehen Kanal- und Schalterfelder in der Datei (q_<name>=…). Das Update liest den alten Widget-Speicher;
-- die aktuelle Fassung schreibt danach Datei und Speicher neu (der Kern setzt dateiOffen), und alles muss gleich sein.
-- Rückweg: die Vorversion liest, was die aktuelle schrieb (darf nicht abstürzen; was verloren geht, wird gemeldet).
-- Aufruf im Repo: /opt/homebrew/opt/lua@5.4/bin/lua test/update-test.lua <Ordner glider der Vorversion> src/glider
local altOrdner, neuOrdner = arg[1], arg[2]
assert(altOrdner and neuOrdner, "Aufruf: update-test.lua <alt/src/glider> <neu/src/glider>")
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
local band, pos = {}, 0
storage = {
  write = function(_, v) band[#band + 1] = v end,
  read = function(_) pos = pos + 1; return band[pos] end,
}
model = { name = function() return "Upd" end, path = function() return "Upd.bin" end }
CATEGORY_NONE, CATEGORY_ANALOG, CATEGORY_SWITCH, CATEGORY_SWITCH_POSITION = 0, 1, 2, 3
CATEGORY_LOGIC_SWITCH, CATEGORY_CHANNEL, CATEGORY_TELEMETRY_SENSOR = 5, 7, 12

-- Quellen nachgestellt: Methoden wie in Ethos (name, category, member, options, value)
local REG, NACH_NAME = {}, {}
local function neueQuelle(name, cat, mem, opt)
  local q = { n = name }
  function q.value() return 1 end
  function q.name() return name end
  function q.category() return cat end
  function q.member() return mem end
  function q.options() return opt end
  return q
end
local function quelle(name, cat, mem, opt)
  local key = cat .. "," .. mem .. "," .. opt
  local q = REG[key] or neueQuelle(name, cat, mem, opt)
  REG[key] = q
  if NACH_NAME[name] == nil then NACH_NAME[name] = q end
  return q
end
system = {
  getSources = function() return {} end, getVersion = function() return {} end,
  getSource = function(a)
    if type(a) == "table" then
      local q = REG[tostring(a.category) .. "," .. tostring(a.member) .. "," .. tostring(a.options)]
      if q then return q end
      return neueQuelle(a.category == CATEGORY_CHANNEL and "" or "---", a.category or 0, a.member or 0, a.options or 0)
    end
    return NACH_NAME[a] or neueQuelle("---", CATEGORY_TELEMETRY_SENSOR, 0, 0)
  end,
}
os.mkdir = function() return true end

-- Kanal- und Schalterfelder: je eine andere Art Quelle, darunter SF oben (member 15) und ein Telemetriesensor
local SONDER = {
  swSchlepp = { "SF\u{2191}", CATEGORY_SWITCH_POSITION, 15, 0 },
  swMotor = { "SA\u{2193}", CATEGORY_SWITCH_POSITION, 2, 0 },
  gas = { "Gas", CATEGORY_CHANNEL, 2, 0 },
  sw1 = { "SB", CATEGORY_SWITCH, 1, 0 },
  sw2 = { "L03", CATEGORY_LOGIC_SWITCH, 2, 0 },
  swHoehe = { "Höhe Ansage", CATEGORY_TELEMETRY_SENSOR, 7, 0 },   -- ausnahmsweise ein Sensor: n:<Name>
  stumm = { "SH\u{2193}", CATEGORY_SWITCH_POSITION, 23, 0 },
}
local nSensor = 0
local function quelleFuer(n)
  local s = SONDER[n]
  if s then return quelle(s[1], s[2], s[3], s[4]) end
  nSensor = nSensor + 1
  return quelle(n, CATEGORY_TELEMETRY_SENSOR, 100 + nSensor, 0)
end

local function lade(ordner)
  local M = assert(loadfile(ordner .. "/felder.lua"))()
  M.datei = function() return TMP .. "/daten/Upd.txt" end
  return M
end

local fehler = 0
local function melde(t) print("FEHLER  " .. t) fehler = fehler + 1 end
local function gleicheQuelle(a, b) return type(a) == "table" and a == b end

-- 1 Vorversion: alle Einstellungen abweichend vom Werk, alle Quellen belegt, 40 Flüge, laufender Flug
local A = lade(altOrdner)
local w = { name = "Upd", cfg = A.standard(), dauer = {}, liste = {}, studioWahl = "SD:/scripts/studio/x.glider.lua",
  autoR1 = true, autoR2 = false }
local soll = {}
for _, g in ipairs(A.gruppen) do
  for _, f in ipairs(g[2]) do
    local n, art, v = f[1], f[2], nil
    if art == "q" then v = quelleFuer(n)
    elseif art == "b" then v = not f[4]
    elseif art == "t" then v = "Name" .. #n
    elseif art == "z" then v = (f[4] == f[6]) and f[5] or (f[4] + 1)
    elseif art == "w" then
      for _, a in ipairs(f[5]) do if a[2] ~= f[4] then v = a[2] break end end
      if v == nil then v = f[4] end
    end
    w.cfg[n], soll[n] = v, v
  end
end
for i = 1, 40 do
  w.liste[i] = { t = 600 + i, art = i % 4, ak = 250.5, hmax = 412.3, vmax = 4.12, vmin = -3.55, mot = 30, rxmin = 4.81,
    ph = { { "Start", 40 }, { "Thermik", i } } }
end
w.flug = { t = 100, art = 1, ak = 200, hmax = 300, vmax = 2, vmin = -1, mot = 0, rxmin = 5, ph = { { "Thermik", 50 } } }
A.schreibe(w)
assert(A.schreibeText(A.zeilen(w)), "Vorversion: Datei nicht geschrieben")
print(string.format("Vorversion FORMAT %s: Widget-Speicher %d Werte", tostring(A.FORMAT), #band))

-- Vergleich aller Einstellungen und Quellen mit soll
local function vergleiche(r, wo)
  local n = 0
  for name, v in pairs(soll) do
    n = n + 1
    local x = r.cfg[name]
    if type(v) == "table" then
      if not gleicheQuelle(x, v) then melde(wo .. ": Quelle verloren: " .. name) end
    elseif x ~= v then
      melde(string.format("%s: Einstellung verloren: %s alt %s neu %s", wo, name, tostring(v), tostring(x)))
    end
  end
  if r.studioWahl ~= w.studioWahl then melde(wo .. ": Wahl Studio-Layout verloren") end
  return n
end

-- 2 aktuelle Fassung liest
local N = lade(neuOrdner)
local r = { name = "Upd", cfg = N.standard() }
pos = 0
local gefunden = N.lies(r)
if not gefunden then melde("nichts gefunden") end
local nAlt = vergleiche(r, "Update")
local std = N.standard()
local nNeu = 0
for _, g in ipairs(N.gruppen) do
  for _, f in ipairs(g[2]) do
    if soll[f[1]] == nil then
      nNeu = nNeu + 1
      if r.cfg[f[1]] ~= std[f[1]] then melde("neue Einstellung nicht auf Werk: " .. f[1] .. " = " .. tostring(r.cfg[f[1]])) end
      print(string.format("neu     %-6s = %s (Werk)", f[1], tostring(r.cfg[f[1]])))
    end
  end
end
repeat until N.flugHappen(r, 40)
if #r.liste ~= 40 or r.liste[40].t ~= 640 or #r.liste[40].ph ~= 2 then melde("Flugliste anders") end
if not (r.flug and r.flug.t == 100) then melde("laufender Flug verloren") end
print(string.format("Update %s -> %s: %d Einstellungen alt, %d neu, Speicherformat gelesen %s, aktuell %s",
  altOrdner, neuOrdner, nAlt, nNeu, tostring(r.fmtGelesen), tostring(N.FORMAT)))
-- Merker «RSSI von der Suche eingetragen»: ab FORMAT 5 gespeichert (hier 1/0), aus FORMAT 1–4 gilt er als gesetzt
local fa = tonumber(r.fmtGelesen) or 0
if fa >= 5 and not (r.autoR1 == true and r.autoR2 == false) then melde("Update: Merker RSSI automatisch verloren") end
if fa < 5 and (N.FORMAT or 0) >= 5 and not (r.autoR1 == true and r.autoR2 == true) then
  melde("Merker RSSI automatisch: aus älterem Format nicht als gesetzt gelesen")
end

-- 3 erstes Speichern der aktuellen Fassung (Datei und Widget-Speicher neu), dann wieder lesen: alles gleich
band = {}
assert(N.schreibeText(N.zeilen(r)), "aktuell: Datei nicht geschrieben")
-- wie der Kern: erst nach sicher geschriebener Datei gilt das neue FORMAT (Update-Absicherung, w.speicherAlt)
if (N.FORMAT or 0) >= 6 and tonumber(r.fmtGelesen) and r.fmtGelesen < N.FORMAT and r.speicherAlt ~= true then
  melde("Update-Absicherung nach altem Format nicht aktiv")
end
r.speicherAlt = nil
N.schreibe(r)
print(string.format("aktuell FORMAT %s: Widget-Speicher %d Werte", tostring(N.FORMAT), #band))
local datei = io.open(TMP .. "/daten/Upd.txt"):read("a")
for zeile in datei:gmatch("[^\n]+") do
  if zeile:match("^q_") or zeile:match("^studio=") or zeile:match("^auto=") then print("Datei   " .. zeile) end
end
pos = 0
local r2 = { name = "Upd", cfg = N.standard() }
N.lies(r2)
vergleiche(r2, "Rundlauf")
if not (r2.autoR1 == r.autoR1 and r2.autoR2 == r.autoR2) then melde("Rundlauf: Merker RSSI automatisch") end
if r2.fmtGelesen ~= N.FORMAT then melde("Rundlauf: Speicherformat " .. tostring(r2.fmtGelesen)) end
-- Widget-Speicher: nur fmt, Sensorfelder, ende (FORMAT 6)
if (N.FORMAT or 0) >= 6 then
  for i = 2, #band - 1 do
    local q = band[i]
    if type(q) == "table" and q.category() ~= CATEGORY_TELEMETRY_SENSOR then melde("Kanal/Schalter im Widget-Speicher: " .. q.n) end
  end
  if band[1] ~= N.FORMAT or band[#band] ~= N.FORMAT then melde("Rahmen fmt/ende falsch") end
end

-- 4 aktuelle Fassung: leere Felder und Fehlgriffe (gelöschter logischer Schalter = «---», Kanal = leerer Name)
if (N.FORMAT or 0) >= 6 then
  r2.cfg.sw1, r2.cfg.stumm = nil, nil
  band = {}
  assert(N.schreibeText(N.zeilen(r2)), "aktuell: Datei nicht geschrieben")
  N.schreibe(r2)
  local t = io.open(TMP .. "/daten/Upd.txt"):read("a")
  if not (t:find("\nq_sw1=\n", 1, true) and t:find("\nq_stumm=\n", 1, true)) then melde("leeres Feld nicht als q_<name>= geschrieben") end
  REG[CATEGORY_LOGIC_SWITCH .. ",2,0"] = nil                      -- L03 gelöscht
  REG[CATEGORY_CHANNEL .. ",2,0"] = nil                           -- Kanal weg
  NACH_NAME["Höhe Ansage"] = nil                                  -- Sensor weg
  pos = 0
  local r3 = { name = "Upd", cfg = N.standard() }
  local ok, e = pcall(N.lies, r3)
  if not ok then melde("Fehlgriff: Absturz " .. tostring(e)) end
  for _, n in ipairs({ "sw1", "stumm", "sw2", "gas", "swHoehe" }) do
    if r3.cfg[n] ~= nil then melde("Fehlgriff/leer nicht leer: " .. n) end
  end
  if not (gleicheQuelle(r3.cfg.swSchlepp, soll.swSchlepp) and r3.cfg.swSchlepp.member() == 15) then melde("SF oben (member 15) verloren") end
  if not gleicheQuelle(r3.cfg.hoehe, soll.hoehe) then melde("Sensor nach Fehlgriff verloren") end
  print("Fehlgriffe und leere Felder: leer, kein Absturz")
  -- Quellen wieder herstellen, Stand von Schritt 3 schreiben (für den Rückweg)
  for n, s in pairs(SONDER) do quelle(s[1], s[2], s[3], s[4]); r2.cfg[n] = soll[n] end
  NACH_NAME["Höhe Ansage"] = soll.swHoehe
  band = {}
  assert(N.schreibeText(N.zeilen(r2)), "aktuell: Datei nicht geschrieben")
  N.schreibe(r2)
end

-- 5 Rückweg: die Vorversion liest, was die aktuelle schrieb
pos = 0
local r4 = { name = "Upd", cfg = A.standard() }
local okR, gefR = pcall(A.lies, r4)
if not okR then
  melde("Rückweg: Vorversion stürzt ab: " .. tostring(gefR))
else
  local zahlen, qda, qweg = 0, 0, {}
  for n, v in pairs(soll) do
    if type(v) == "table" then
      if gleicheQuelle(r4.cfg[n], v) then qda = qda + 1 else qweg[#qweg + 1] = n end
    elseif r4.cfg[n] == v then zahlen = zahlen + 1
    else melde("Rückweg: Einstellung verloren " .. n) end
  end
  table.sort(qweg)
  print(string.format("Rückweg (Vorversion FORMAT %s liest FORMAT %s): kein Absturz, %d Einstellungen gleich, %d Quellen gleich, verloren: %s",
    tostring(A.FORMAT), tostring(N.FORMAT), zahlen, qda, #qweg > 0 and table.concat(qweg, " ") or "nichts"))
  print("        Studio-Wahl nach Rückweg: «" .. tostring(r4.studioWahl) .. "»")
  if A.FORMAT == N.FORMAT and #qweg > 0 then melde("Rückweg: Quellen verloren bei gleichem FORMAT") end
end

os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
