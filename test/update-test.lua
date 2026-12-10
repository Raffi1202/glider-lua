-- Update-Test (0.10.0): Einstellungen, Sensoren und Flugliste mit der Vorversion schreiben und mit der aktuellen
-- Fassung lesen. Der Widget-Speicher arbeitet wie Ethos nach Reihenfolge der Aufrufe (nicht nach Namen), die Datei
-- daten/<Modell>.txt nach Namen. Jede Einstellung bekommt einen Wert ungleich dem Werk, damit ein Verlust auffällt.
-- Neue Einstellungen der aktuellen Fassung (z. B. Kopfleiste kp1..kf3) müssen mit dem Werk starten.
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
system = { getSource = function() return nil end, getSources = function() return {} end, getVersion = function() return {} end }
os.mkdir = function() return true end
local function quelle(name) return { value = function() return 1 end, name = name } end

local function lade(ordner)
  local M = assert(loadfile(ordner .. "/felder.lua"))()
  M.datei = function() return TMP .. "/daten/Upd.txt" end
  return M
end

-- 1 Vorversion: alle Einstellungen abweichend vom Werk, alle Quellen belegt, 40 Flüge, laufender Flug
local A = lade(altOrdner)
local w = { name = "Upd", cfg = A.standard(), dauer = {}, liste = {}, studioWahl = "SD:/scripts/studio/x.glider.lua" }
local soll = {}
for _, g in ipairs(A.gruppen) do
  for _, f in ipairs(g[2]) do
    local n, art, v = f[1], f[2], nil
    if art == "q" then v = quelle(n)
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

-- 2 aktuelle Fassung liest
local N = lade(neuOrdner)
local r = { name = "Upd", cfg = N.standard() }
pos = 0
local gefunden = N.lies(r)
local fehler = 0
local function melde(t) print("FEHLER  " .. t) fehler = fehler + 1 end
if not gefunden then melde("nichts gefunden") end
local nAlt = 0
for n, v in pairs(soll) do
  nAlt = nAlt + 1
  local x = r.cfg[n]
  if type(v) == "table" then
    if not (type(x) == "table" and x.name == n) then melde("Quelle verloren: " .. n) end
  elseif x ~= v then
    melde(string.format("Einstellung verloren: %s alt %s neu %s", n, tostring(v), tostring(x)))
  end
end
if r.studioWahl ~= w.studioWahl then melde("Wahl Studio-Layout verloren") end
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

-- Merker «RSSI von der Suche eingetragen» (ab FORMAT 5): aus einer älteren Fassung gilt er als gesetzt
if (N.FORMAT or 0) >= 5 and tostring(r.fmtGelesen) ~= tostring(N.FORMAT) and not (r.autoR1 == true and r.autoR2 == true) then
  melde("Merker RSSI automatisch: aus älterem Format nicht als gesetzt gelesen")
end

-- 3 Rundlauf der aktuellen Fassung, dann Rückweg: die Vorversion liest, was die aktuelle schrieb (Sensoren bleiben)
band = {}
r.autoR1, r.autoR2 = true, false
N.schreibe(r)
assert(N.schreibeText(N.zeilen(r)), "aktuell: Datei nicht geschrieben")
pos = 0
local r2 = { name = "Upd", cfg = N.standard() }
N.lies(r2)
for n, v in pairs(r.cfg) do
  if type(v) ~= "table" and r2.cfg[n] ~= v then melde("Rundlauf: " .. n) end
end
if (N.FORMAT or 0) >= 5 and not (r2.autoR1 == true and r2.autoR2 == false) then melde("Rundlauf: Merker RSSI automatisch") end
pos = 0
-- Rückweg nur, wenn die Vorversion das Speicherformat kennt. Nach einer Erhöhung von FORMAT (neue Felder am Ende)
-- liest die Vorversion den neuen Speicher bewusst nicht (Rückkehr zur alten Fassung = Sensoren neu zuweisen).
if A.FORMAT == N.FORMAT then
  local r3 = { name = "Upd", cfg = A.standard() }
  A.lies(r3)
  for n, v in pairs(soll) do
    if type(v) == "table" and not (type(r3.cfg[n]) == "table" and r3.cfg[n].name == n) then melde("Rückweg: Quelle verloren " .. n) end
  end
else
  print("Rückweg entfällt: Vorversion FORMAT " .. tostring(A.FORMAT) .. ", aktuell " .. tostring(N.FORMAT))
end

os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
