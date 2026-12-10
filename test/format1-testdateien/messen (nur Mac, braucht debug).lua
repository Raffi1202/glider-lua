local laden = dofile(arg[1])
for i = 2, #arg do
  local n = 0
  collectgarbage() collectgarbage("stop")
  local m0 = collectgarbage("count")
  debug.sethook(function() n = n + 1 end, "", 1)
  local d, g = laden(arg[i], 1)
  debug.sethook()
  local spitze = collectgarbage("count") - m0
  collectgarbage("restart") collectgarbage()
  local bleibend = collectgarbage("count") - m0
  local f = io.open(arg[i]) local sz = #f:read("a") f:close()
  print(string.format("%-34s %6d B  %-7s %-7s Befehle %5d  Spitze %6.1f KB  bleibend %6.1f KB", arg[i]:match("[^/]+$"), sz, d and "OK" or "ABGEW.", g or "", n, spitze, bleibend))
  d = nil
end
