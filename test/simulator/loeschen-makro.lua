-- Makro für test/simulator/loeschen.json: gelöschter Sensor -> Feld im Glider leer (Korrektur 3).
-- Legt Sensoren mit model.createSensor an, ordnet sie Feldern zu, löscht einen mit sensor:drop() und lässt die
-- Prüfung des Gliders (kern.lua, K._loeschPruefung) laufen. Ergebnis als «LOESCH ...»-Zeilen auf der Konsole.
local function neu(n, id, phys, unit)
  local s = model.createSensor()
  s:name(n) s:appId(id) s:physId(phys) if unit then pcall(s.unit, s, unit) end
  return s
end
local function quelle(name)
  for _, q in ipairs(system.getSources(CATEGORY_TELEMETRY_SENSOR)) do
    if q:name() == name then return q end
  end
end
local function zeige(titel, q)
  local okA, id = pcall(q.appId, q)
  print(string.format("LOESCH %s: name=%s appId=%s value=%s", titel, tostring(q:name()), tostring(okA and id), tostring(q:value())))
end
local hs = neu("Alt", 0x0100, 4, UNIT_METER)
local vs = neu("Vario", 0x0110, 4, UNIT_METER_PER_SECOND)
local qh, qv = quelle("Alt"), quelle("Vario")
zeige("vorher Alt", qh)
local K = loadfile("/scripts/glider/kern.lua")()
local w = { cfg = { hoehe = qh, vario = qv, swMotor = system.getSource("SF") } }
for _ = 1, 30 do K._loeschPruefung(w) end
print("LOESCH Runde 1 (nichts gelöscht, Signal fehlt nur): hoehe=" .. tostring(w.cfg.hoehe ~= nil) .. " vario=" .. tostring(w.cfg.vario ~= nil))
hs:drop()
zeige("nach drop Alt", qh)
for _ = 1, 30 do K._loeschPruefung(w) end
print("LOESCH Runde 2 (Alt gelöscht): hoehe=" .. tostring(w.cfg.hoehe) .. " vario=" .. tostring(w.cfg.vario ~= nil)
  .. " schalter=" .. tostring(w.cfg.swMotor ~= nil) .. " dateiOffen=" .. tostring(w.dateiOffen))
neu("Alt", 0x0100, 4, UNIT_METER)
zeige("alte Quelle nach Neuanlage Alt", qh)
for _ = 1, 30 do K._loeschPruefung(w) end
print("LOESCH Runde 3 (gleichnamiger Sensor neu): hoehe=" .. tostring(w.cfg.hoehe))
print("LOESCH ENDE")
