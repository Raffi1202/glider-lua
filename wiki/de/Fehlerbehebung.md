[🇬🇧 English](../en/Troubleshooting.md) · 🇩🇪 Deutsch

# Fehlerbehebung

- **«Zu wenig Lua-Speicher» / «too much RAM»:** Alle Lua-Skripte teilen sich einen Speicher (rund 2048 KB auf der X18RS). Sender aus- und einschalten. Nicht gebrauchte Skripte entfernen.
- **Sensoren fehlen:** zuerst in Ethos Sensoren suchen, dann im Widget-Menü **Sensoren automatisch suchen**. Sind in Ethos Sensoren gelöscht oder neu gesucht worden, leert das Lua die Felder dieser Sensoren (Anzeige: Strich, Menü: «---»); dann **Suchen (nur leere)** drücken, die Suche füllt sie wieder. Ein gelöschter Sensor gilt sofort als «kein Wert»: kein Alarm, keine Ansage, auch bevor das Feld geleert wird. Nur fehlendes Signal leert nie ein Feld.
- **Kein Ton bei Alarm:** «Ton und Ansage bei Alarm» aus oder Lautstärke 0. Der Stumm-Schalter lässt rote Alarme durch.
- **Nach einem Update:** Sender neu starten. Einstellungen und Flüge bleiben.

Mehr: Anleitung Kapitel 9.

---
[← Start](../Home.md) | [← Zurück](FAQ.md) | [Weiter →](Versionen.md)
