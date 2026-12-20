🇬🇧 English · [🇩🇪 Deutsch](../de/Einrichten.md)

# Setup

1. Discover the sensors in Ethos first: **Model › Telemetry › Discover new sensors**.
2. Open the widget menu (full screen: press **DISP**, then tap the widget) › **Find sensors automatically** › **Search (empty only)**. Check the sensors it found; what you choose by hand stays.
3. Choose the model type: **Glider** or **E-glider** (shows the motor state and the motor battery).
4. Set the batteries (cell sensor or only pack voltage, cell count), the limits and the switches.

Default switches: **SF** = motor off, **SG** = announce altitude, **SC** = flight phase. The throttle is searched as "S1"; on some radios select it in the menu by hand.

All menu items with their defaults are listed in the manual, chapter 8: [Manual (PDF)](../../docs/Glider%20-%20Manual.pdf).

![Widget menu](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2002%20Menue.png)

---
[← Home](../Home.md) | [← Previous](Installation.md) | [Next →](Display.md)

## Reverse throttle (from 0.7.1)

If you fly "throttle reverse" (full throttle = stick back), switch on **Reverse throttle** in the widget menu, directly below the throttle source. Glider then uses throttle % = 100 − throttle % for "motor runs", flight start and motor run time. Off by default.

## Link display (reception)

The sensor search takes VFR (0xF010) first, then RX VFR (0xF011), otherwise RSSI. The display shows VFR in % (“VFR 97 %”); without VFR it shows the RSSI in dB (“RSSI 80 dB”): in the tile, page 2, compact view, bars, header bar and voice. The tile title stays “Link”. Warning and alarm limits apply to the shown value (VFR in %): "Link warning below" and "Link alarm below" also work with VFR, "RX VFR alarm below" is an extra limit for VFR only (no double alarm). A sensor with AppID 0xF010/0xF011 in the field "RSSI" counts as VFR in %, whatever unit it has; a value outside 0 to 100 % shows as a dash.
When setting up and on “Search”, the Lua takes VFR instead of an RSSI set by the search; during operation the source never changes. A source you chose by hand in the menu stays.

## Two bands (TD receivers, from 0.7.2)

The sensor search finds RSSI 900, VFR 2.4, VFR 900 and RX VFR by AppID and band. Glider then shows the better band large and both below, warns per band (VFR below 70 %) and alarms on RX VFR below 50 %.
