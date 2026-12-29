# Glider – flight display for gliders and electric gliders (FrSky Ethos)

**English** · [Deutsch](README.de.md) · Documentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

This project is open source and free. If you like it, you can support it with a donation:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-donate.png" alt="Donate with PayPal" width="200"></a>

> **Archived. The successor is [Lua Studio](https://github.com/Raffi1202/lua-studio)**: one program for Windows and Mac and one widget for Electric, Heli, Jet, Glider, DLG and Gas Engine. Download: [latest release](https://github.com/Raffi1202/lua-studio/releases/latest). The last version of this widget stays available for download and keeps working, but it is no longer developed. The former PC app “Lua-Studio” (up to 0.18) mentioned in this documentation is no longer offered. Its layouts keep working with this widget, the new Lua Studio cannot open them.

**Glider** is an Ethos widget (full screen or compact view with the Ethos bars) for gliders and electric gliders on FrSky
radios with a colour display. It shows vario, altitude, flight time, batteries and link. It detects launch, release
height and thermals and announces them, and it keeps a list of all flights. Display, menu and voice are in German and English.

| Full screen, dark theme (page 1 of 3) | Full screen, light theme |
|---|---|
| ![Full screen dark](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2052%20Englisch%20Normal.png) | ![Full screen light](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2053%20Hell%20Englisch%20Normal.png) |

| Alarm (altitude and motor battery) | Compact view (layout with top and bottom bar) |
|---|---|
| ![Alarm](docs/bilder-simulator/Glider%20-%20Sim%20800x480%2012%20Englisch.png) | ![Compact](docs/bilder-simulator/Glider%20-%20Sim%20472x210%2022%20Kompakt%20Englisch.png) |

- **Vario** with bar, 2-minute graph, 20 s average and thermal announcement from a threshold.
- **Release height** detected per launch type (tow release, motor off, highest point), announced and stored per flight.
- **Batteries** with cell sensor or pack voltage only; limits in two stages (warning orange, alarm red with tone and voice).
- **Flight list** with summary; each flight can be deleted.
- **Lua-Studio:** a settings file per model designs the display freely; without it everything works as before.
- **New in 0.9.1:** vario and altitude history as a continuous line, thin thermal threshold line.
- **New in 0.9.0:** colours like Ethos 26.2 (same look as the other widgets), "Max/Min", common menu order.
- **New in 0.8.0:** light and dark theme. Glider follows the theme of the radio; menu Display › Theme: Like radio / Light / Dark.
- **0.6.0:** Studio layout is always found (search SD + radio, choice in the menu «Studio layout», scaling to other window sizes, note line). **New in 0.5.0:** renamed from **Segler** to **Glider** (breaking: re-add the widget on each model; Studio files `<id>.glider.lua`, old `<id>.segler.lua` are still read as a transition). See [Upgrading](wiki/en/Installation.md#upgrading-from-segler-040-and-older).
- **0.4.0:** "Alarm also with motor off" per value (menu and Lua-Studio, on by default); a Lua-Studio limit
  without a numeric level never switches an alarm off; storage format 2 (0.3.x settings are kept).

**Status:** Stable release. **Requires:** Ethos 26.1 or newer.

## Quick start

1. Download `Glider-0.11.0.zip` from the latest **release** (`Glider-0.11.0-share.zip` also contains the manuals).
2. Connect the radio by USB, choose **Ethos Suite** on the radio and open the **FrSky Suite** on the computer.
3. Suite › **Lua library** › **Install from local ZIP** › choose the ZIP. Then restart the radio.
4. Model › Screens › **+** › layout **Full screen** (or one frame with bars) › tap the frame › widget **Glider**.
5. Discover the sensors in Ethos, then widget menu › **Find sensors automatically** › **Search (empty only)**, and check the result. If the model already has a data file (for example the widget was removed and added again) and all sensor fields are empty, the automatic search fills them by itself as soon as telemetry runs.

## Documentation

| What | File |
|---|---|
| Wiki | [English](wiki/en/Installation.md) · [Deutsch](wiki/de/Installation.md) |
| Manual (PDF) | [`docs/Glider - Manual.pdf`](docs/Glider%20-%20Manual.pdf) · German: [`docs/Glider - Anleitung.pdf`](docs/Glider%20-%20Anleitung.pdf) |
| Bugs and wishes | GitHub › Issues › New issue |
| Versions | [`CHANGELOG.md`](CHANGELOG.md) |

From the source code (without ZIP): copy the folder `src/glider` of this repository to the SD card as `scripts/glider`, restart the radio, then choose the widget **Glider** on a screen (Model › Screens › **+** › layout › frame › widget **Glider**).

## Link display (reception)

The sensor search takes VFR (0xF010) first, then RX VFR (0xF011), otherwise RSSI. The display shows VFR in % (“VFR 97 %”); without VFR it shows the RSSI in dB (“RSSI 80 dB”): in the tile, page 2, compact view, bars, header bar and voice. The tile title stays “Link”. Warning and alarm limits apply to the shown value (VFR in %): "Link warning below" and "Link alarm below" also work with VFR, "RX VFR alarm below" is an extra limit for VFR only (no double alarm). A sensor with AppID 0xF010/0xF011 in the field "RSSI" counts as VFR in %, whatever unit it has; a value outside 0 to 100 % shows as a dash.
When setting up and on “Search”, the Lua takes VFR instead of an RSSI set by the search; during operation the source never changes. A source you chose by hand in the menu stays.

## Tests

Test cases, simulator driver and instructions: [`test/LIESMICH.md`](test/LIESMICH.md) (German, short English paragraph at the end). The Lua tests run on a computer with Lua 5.4 (`cd src/glider && lua ../../test/<name>.lua`).

## Studio layout not showing?

1. Copy the file to `scripts/studio/` (SD card or radio memory, both work).
2. If the file name does not match the model name: widget menu › **Studio layout** › choose the file.
3. Look at the note line at the bottom of the widget: it says why the default display is shown (file faulty, no matching view, chosen file missing).
4. The info file `scripts/studio/<model id>.glider.info.json` shows `studioQuelle`, `studioWahl` and `hinweis`.

## One layout for all models (from 0.7.0)

One layout for all models: put `Standard.glider.lua` into `scripts/studio/` and every model without its own `<id>.glider.lua` and without a menu choice uses it. Order: menu choice, model file, `Standard.glider.lua`, built-in display. Changes on the radio stay per model (`<id>.glider.funke.lua`). A model named "Standard" uses its own file. The menu entry is "Default (all models)".

## Supported radios

| Display | Radios |
|---|---|
| 800 × 480, touch | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, no touch | Twin X14, X14S |
| 480 × 320, touch | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, no touch | X10, X10S, X10 Express, X12S (with Ethos) |

The pages Power and Flights exist in full screen and (from 0.11.0) in the compact view.

## License

GPL-3.0, see [LICENSE](LICENSE).

## Related projects

| Project | What it does |
|---|---|
| [Electric](https://github.com/Raffi1202/electric-lua) | Ethos widget for electric models |
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos widget for helicopters with telemetry (any flybarless system) |
| [Jet](https://github.com/Raffi1202/jet-lua) | Ethos widget for turbines (several ECU brands) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos widgets for gas engines |
| [Lua Studio](https://github.com/Raffi1202/lua-studio) | successor of this widget (Windows/Mac) |
