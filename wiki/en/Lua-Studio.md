🇬🇧 English · [🇩🇪 Deutsch](../de/Lua-Studio.md)

# Lua-Studio

> **Archived. The successor is [Lua Studio](https://github.com/Raffi1202/lua-studio)**: one program for Windows and Mac and one widget for Electric, Heli, Jet, Glider, DLG and Gas Engine. Download: [latest release](https://github.com/Raffi1202/lua-studio/releases/latest). The last version of this widget stays available for download and keeps working, but it is no longer developed. The former PC app “Lua-Studio” (up to 0.18) mentioned in this documentation is no longer offered. Its layouts keep working with this widget, the new Lua Studio cannot open them.

With the PC program Lua-Studio you design the display per model: value, look (number, ring, bar, graph, status), colours, limits and settings. Lua-Studio writes `scripts/studio/<id>.glider.lua` to the radio; without this file Glider works as before.
Changes made in the widget menu go into `.funke.lua` next to it. What Glider can do is described in `studio/beschreibung.json`; an example file is `studio/beispiel.glider.lua`.

![Studio example](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2034%20Studio%20Beispiel.png)

Details: manual chapter 12.

---
[← Home](../Home.md) | [← Previous](Alarms.md) | [Next →](FAQ.md)

## Studio layout not showing?

- Copy the file to `scripts/studio/` on the SD card or in the radio memory; Glider searches both (0.6.0).
- File name does not match the model: widget menu › **Studio layout** › choose the file.
- The note line at the bottom says why the default display is shown; the info file has `studioQuelle`, `studioWahl`, `hinweis`.
- Window size differs from the view: Glider scales the most similar view (note "Studio: view 800x480 adapted").

## One layout for all models (from 0.7.0)

One layout for all models: put `Standard.glider.lua` into `scripts/studio/` and every model without its own `<id>.glider.lua` and without a menu choice uses it. Order: menu choice, model file, `Standard.glider.lua`, built-in display. Changes on the radio stay per model (`<id>.glider.funke.lua`). A model named "Standard" uses its own file. The menu entry is "Default (all models)".
