# Kaffeepott for Linux

Requirements: Ubuntu 22.04 or newer (64-bit) or a comparable distribution with GTK 3. Nothing else is needed; SQLite is included.

*Deutsche Anleitung: `ANLEITUNG.md`*

## Run directly (no installation)

In the unpacked folder:

```bash
./kaffeepott.sh
```

Full screen (kiosk mode):

```bash
./kaffeepott.sh --kiosk
```

## Install (start menu entry)

```bash
./install.sh
```

"Kaffeepott" then appears in the start menu. Remove it with `./uninstall.sh`; your data is kept.

## Where is the data?

| What | Location |
|---|---|
| Database | `~/.local/share/de.kaffeepott.kaffeepott/kaffeepott.db` |
| CSV export & backups | plugged-in USB stick (`kaffeepott/`), otherwise `~/.local/share/de.kaffeepott.kaffeepott/export/` |

To use another data folder:

```bash
KAFFEEPOTT_DATA_DIR=/path/to/folder ./kaffeepott.sh
```

## First steps

1. **Members** → "Add member": enter your team.
2. **Settings**: check the prices, pick the language and optionally set an admin PIN.
3. **Tally**: pick a drink and tap "+".
