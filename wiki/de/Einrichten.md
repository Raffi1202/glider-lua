[🇬🇧 English](../en/Setup.md) · 🇩🇪 Deutsch

# Einrichten

1. Zuerst in Ethos die Sensoren suchen: **Modell › Telemetrie › Sensoren suchen**.
2. Widget-Menü öffnen (Vollbild: Taste **DISP**, dann Widget antippen) › **Sensoren automatisch suchen** › **Suchen (nur leere)**. Gefundene Sensoren kontrollieren; was du von Hand wählst, bleibt.
3. Modellart wählen: **Segler** oder **E-Segler** (zeigt Motorzustand und Antriebsakku).
4. Akkus (Zellensensor oder nur Gesamtspannung, Zellenzahl), Grenzen und Schalter einstellen.

Schalter ab Werk: **SF** = Motor aus, **SG** = Höhe ansagen, **SC** = Flugphase. Der Gasgeber wird als «S1» gesucht; bei manchen Sendern im Menü von Hand wählen.

Alle Einstellungen mit Werkwerten: Anleitung Kapitel 8, [Anleitung (PDF)](../../docs/Glider%20-%20Anleitung.pdf).

![Widget-Menü](../../docs/bilder-simulator/Glider%20-%20Sim%20800x480%2002%20Menue.png)

---
[← Start](../Home.md) | [← Zurück](Installation.md) | [Weiter →](Anzeige.md)

## Gas umkehren (ab 0.7.1)

Wer «Gas Reverse» fliegt (Vollgas = Knüppel hinten), schaltet im Widget-Menü direkt unter dem Gasgeber **Gas umkehren** ein. Glider rechnet dann Gas % = 100 − Gas % für «Motor läuft», Flugstart und Motorlaufzeit. Ab Werk aus.

## Empfang (Anzeige)

Die Suche nimmt zuerst VFR (0xF010), dann RX VFR (0xF011), sonst RSSI. Angezeigt wird VFR in % («VFR 97 %»), ohne VFR der RSSI in dB («RSSI 80 dB»): in Kachel, Seite 2, Kompaktansicht, Leisten, Kopfleiste und Ansage. Die Überschrift der Kachel bleibt «Empfang». Grenzen und Alarme gelten für den angezeigten Wert (bei VFR in %): «Empfang Warnung unter» und «Empfang Alarm unter» wirken auch bei VFR, «RX VFR Alarm unter» ist eine zusätzliche Grenze nur für VFR (kein doppelter Alarm). Ein Sensor mit AppID 0xF010/0xF011 im Feld «RSSI» zählt als VFR in %, auch ohne Einheit %; ein Wert ausserhalb 0 bis 100 % erscheint als Strich.
Beim Einrichten und bei «Suchen» nimmt das Lua VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie. Eine von Hand im Menü gewählte Quelle bleibt.

## Zwei Bänder (TD-Empfänger, ab 0.7.2)

Die Sensorsuche findet RSSI 900, VFR 2.4, VFR 900 und RX VFR über AppID und Band. Glider zeigt dann das bessere Band gross und beide darunter, warnt je Band (VFR unter 70 %) und alarmiert auf RX VFR unter 50 %.
