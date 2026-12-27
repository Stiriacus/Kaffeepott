# Kaffeepott für Ubuntu

Voraussetzung: Ubuntu 22.04 oder neuer (64-Bit). Weitere Pakete sind nicht nötig, SQLite ist enthalten.

## Direkt starten (ohne Installation)

Im entpackten Ordner:

```bash
./kaffeepott.sh
```

Im Vollbild (Kiosk-Modus):

```bash
./kaffeepott.sh --kiosk
```

## Installieren (Startmenü-Eintrag)

```bash
./install.sh
```

Danach erscheint „Kaffeepott“ im Startmenü. Entfernen mit `./uninstall.sh`. Die Daten bleiben dabei erhalten.

## Wo liegen die Daten?

| Was | Ort |
|---|---|
| Datenbank | `~/.local/share/de.kaffeepott.kaffeepott/kaffeepott.db` |
| CSV-Export & Backups | eingesteckter USB-Stick (`kaffeepott/`), sonst `~/.local/share/de.kaffeepott.kaffeepott/export/` |

Ein anderer Datenordner lässt sich so setzen:

```bash
KAFFEEPOTT_DATA_DIR=/pfad/zum/ordner ./kaffeepott.sh
```

## Erste Schritte

1. **Mitglieder** → „Mitglied anlegen“: Team eintragen.
2. **Einstellungen**: Preise prüfen und optional eine Admin-PIN festlegen.
3. **Strichliste**: Getränk wählen und auf „+“ tippen.
