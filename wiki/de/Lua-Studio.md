[🇬🇧 English](../en/Lua-Studio.md) · 🇩🇪 Deutsch

# Lua-Studio

> **Archiviert. Der Nachfolger ist [Lua Studio](https://github.com/Raffi1202/lua-studio)**: ein Programm für Windows und Mac und ein Widget für Electric, Heli, Jet, Glider, DLG und Gas Engine. Download: [neuester Release](https://github.com/Raffi1202/lua-studio/releases/latest). Die letzte Version dieses Widgets bleibt zum Herunterladen da und läuft weiter, wird aber nicht mehr weiterentwickelt. Das frühere PC-Programm «Lua-Studio» (bis 0.18), das in dieser Dokumentation vorkommt, gibt es nicht mehr. Seine Layouts laufen mit diesem Widget weiter, das neue Lua Studio kann sie nicht öffnen.

Mit dem PC-Programm Lua-Studio gestaltest du die Anzeige je Modell: Wert, Darstellung (Zahl, Ring, Balken, Kurve, Zustand), Farben, Grenzen und Einstellungen. Lua-Studio legt `scripts/studio/<Kennung>.glider.lua` auf den Sender; ohne diese Datei arbeitet Glider wie bisher.
Änderungen im Widget-Menü kommen in die `.funke.lua` daneben. Was Glider kann, steht in `studio/beschreibung.json`; eine Beispiel-Datei ist `studio/beispiel.glider.lua`.

![Studio-Beispiel](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2034%20Studio%20Beispiel.png)

Einzelheiten: Anleitung Kapitel 12.

---
[← Start](../Home.md) | [← Zurück](Alarme.md) | [Weiter →](FAQ.md)

## Studio layout not showing? (Studio-Layout wird nicht angezeigt?)

- Die Datei nach `scripts/studio/` auf der SD-Karte oder im Funkenspeicher kopieren; Glider sucht an beiden Orten (0.6.0).
- Dateiname passt nicht zum Modell: Widget-Menü › **Studio-Layout** › Datei wählen.
- Die Hinweiszeile unten nennt den Grund der Standardanzeige; die Info-Datei hat `studioQuelle`, `studioWahl`, `hinweis`.
- Andere Fenstergrösse: Glider rechnet die ähnlichste Ansicht um (Hinweis «Studio: Ansicht 800x480 angepasst»).

## Ein Layout für alle Modelle (ab 0.7.0)

Ein Layout für alle Modelle: Legt man `Standard.glider.lua` in `scripts/studio/`, nutzt jedes Modell ohne eigene `<Kennung>.glider.lua` und ohne Wahl im Menü dieses Layout. Reihenfolge: Wahl im Menü, Datei des Modells, `Standard.glider.lua`, eingebaute Anzeige. Änderungen am Sender bleiben je Modell (`<Kennung>.glider.funke.lua`). Ein Modell namens «Standard» nimmt seine eigene Datei. Im Menü «Studio-Layout» heisst der Eintrag «Standard (alle Modelle)».
