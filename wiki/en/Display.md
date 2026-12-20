🇬🇧 English · [🇩🇪 Deutsch](../de/Anzeige.md)

# Display

Glider detects the layout by itself.

**Full screen:** three pages. Page 1 shows vario (column, average 20 s, MAX), altitude (MAX, release height), flight time, the vario graph of the last 2 minutes with the thermal threshold and a bottom row with RX battery, motor battery and link.

![Page 1, English](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2012%20Englisch.png)

Page 2 shows one column per battery with its cells and below the link per band (power), page 3 the flights with a summary and a list. A tapped flight shows its values on the left instead of TOTAL and can be deleted on its own; after a flight the flight just ended is selected. Change page: swipe, rotary wheel or (full screen only) tap the page number at the top right.

**Compact view** (one frame with top and bottom bar): the key values with rings and fields.

![Compact view, English](../../docs/bilder-simulator/Glider%20-%20Sim%20472x210%2022%20Kompakt%20Englisch.png)

Header bar (from 0.10.0, Display › Header bar): up to three pills on the left (default state, flight mode, motor state for e-gliders: MOTOR OFF / MOTOR ON / MOTOR RUNNING) and up to three fields on the right (default VFR and flight time), the page number always on the far right. The compact view keeps its own top bar.
From 0.11.0 the pages Power and Flights also exist in the compact view (swipe or rotary wheel). From 0.11.0 all Luas look the same: tiles with a coloured bar on the left, rings with a stripe at the top; for monitored values it shows the state, otherwise the accent colour. Details: manual chapter 5.

**Light or dark theme** (from 0.8.0): Glider follows the theme of the radio (System › General › Theme: Light or Dark) and switches within about one second. In the widget menu under Display › Theme you can choose a fixed «Light» or «Dark». Own Lua-Studio colours that are too light (e.g. white) are darkened in the light theme.

![Page 1 light](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2040%20Hell%20Seite%201.png)

---
[← Home](../Home.md) | [← Previous](Setup.md) | [Next →](Alarms.md)
