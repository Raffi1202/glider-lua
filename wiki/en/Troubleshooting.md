🇬🇧 English · [🇩🇪 Deutsch](../de/Fehlerbehebung.md)

# Troubleshooting

- **"too much RAM" / not enough Lua memory:** all Lua scripts share one memory (about 2048 KB on the X18RS). Switch the radio off and on. Remove scripts you do not use.
- **Sensors missing:** discover the sensors in Ethos first, then **Find sensors automatically** in the widget menu. If sensors were deleted or rediscovered in Ethos, the Lua empties the fields of those sensors (display: dash, menu: "---"); press **Search (empty only)**, the search fills them again. A deleted sensor counts at once as "no value": no alarm, no announcement, even before the field is emptied. A lost signal never empties a field.
- **No sound on alarm:** "Sound and voice on alarm" off or volume 0. The mute switch lets red alarms through.
- **After an update:** restart the radio. Settings and flights stay.

More: manual chapter 9.

---
[← Home](../Home.md) | [← Previous](FAQ.md) | [Next →](Changelog.md)
