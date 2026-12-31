<p align="center"><img src="assets/branding/logo.png" width="112" alt="Kaffeepott-Logo"></p>

<h1 align="center">Kaffeepott</h1>

*[English version](README.md)*

Offline-Kiosk-App für die Büro-Kaffeekasse. Sie ersetzt die Strichliste auf Papier durch eine Touch-Oberfläche für 11"-Displays im Querformat.
Primäres Ziel ist ein **ThinClient** (Linux, schreibgeschützt, lokale SQLite-Datenbank). Aus derselben Flutter-Codebasis entstehen auch Builds für Linux, Windows, macOS und Android.

| Strichliste | Guthaben |
|---|---|
| ![Strichliste](docs/screenshots/de/tally.webp) | ![Guthaben](docs/screenshots/de/balance.webp) |
| **Mitglieder** | **Einstellungen** |
| ![Mitglieder](docs/screenshots/de/members.webp) | ![Einstellungen](docs/screenshots/de/settings.webp) |

Hochformat: Die Navigation liegt unten, und die Getränke brechen in mehrere Zeilen um.

<img src="docs/screenshots/de/portrait_tally.webp" width="300" alt="Strichliste im Hochformat">

## Funktionen

### Strichliste & Schnellbuchung
- Getränk über die Chips wählen. Das Standardgetränk ist vorausgewählt.
- **＋** bucht das gewählte Getränk.
- Personen mit hinterlegtem **Lieblingsgetränk** haben auf ihrer Kachel einen eigenen Button dafür (z. B. „Cappuccino 0,80 €“).
- Ist nur ein Getränk angelegt, entfallen Getränkeauswahl und Favoriten-Button. „＋“ bucht dann direkt dieses Getränk.
- **－** storniert die letzte offene Buchung der Person. Nach jeder Buchung erscheint 5 Sekunden lang ein Banner mit **„Rückgängig“**.
- Zweistufige Warnung: Liegt das Guthaben unter der Warnschwelle, aber noch im Plus, bekommt die Kachel einen ockerfarbenen Balken links. Bei Schulden ist sie zusätzlich dezent rot getönt, Balken und Betrag sind rot.
- Jede Person hat einen festen Avatar-Farbton (Sand, Salbei, Terrakotta, Schiefer, Ocker, Pflaume), damit man den eigenen Namen schneller findet. Das Badge ☕ zeigt die Getränke von heute.
- Die Getränkeleiste bleibt beim Scrollen stehen. Der „+“-Button zeigt das Icon des gewählten Getränks, damit Fehlbuchungen sofort auffallen.
- Die Auswahl springt wenige Sekunden nach einer Buchung (oder nach 30 Sekunden ohne Buchung) auf das Standardgetränk zurück, damit die nächste Person nicht versehentlich falsch bucht.
- Ab 13 aktiven Personen erscheint eine **Buchstabenleiste** zum Filtern.

### Guthaben & Einzahlungen
- Personen suchen oder auf „Im Minus“ filtern.
- Betrag über Schnellwahl (+5/+10/+20/+50 €) oder das Ziffernfeld eingeben.
- Modus **Einzahlung** (immer positiv) oder **Korrektur** (Gutschrift oder Abzug/Auszahlung).
- Optionale **Notiz** bei Einzahlung und Korrektur, sichtbar in der Historie und in der CSV.
- Die letzten Transaktionen werden angezeigt. Jede Buchung lässt sich nach Rückfrage **stornieren**, stornierte erscheinen durchgestrichen.

### Mitglieder & Statistik *(Admin)*
- Suche und Sortierung nach Name, Guthaben, Verbrauch im Monat oder insgesamt.
- Mitglieder anlegen oder bearbeiten: Vorname, Nachname, Kürzel, Startguthaben, Lieblingsgetränk, Aktiv/Inaktiv.
- Aktionen je Zeile: bearbeiten, Einzahlung starten (springt zu „Guthaben“), entfernen. Mitglieder mit Buchungen werden **archiviert** statt gelöscht, damit die Historie erhalten bleibt.
- **Entfernen mit Ausgleich**: Bei Restguthaben oder Schulden bietet der Dialog „Auszahlen und entfernen“ bzw. „Kassieren und entfernen“ an. Das bucht die Barzahlung als Korrektur, danach steht das Konto auf 0. Alternativ „Ohne Ausgleich archivieren“: Der Betrag bleibt stehen und zählt weiter zu den Guthaben.
- **Archiv**: Der Chip „Archiv“ zeigt archivierte Mitglieder samt Saldo. „Zurückholen“ macht sie wieder aktiv.

### Statistik *(Admin)*
- Pro Monat: verkaufte Getränke, Getränkeerlös, Einkäufe und Ergebnis, Verbrauch pro Getränk sowie Erlös und Einkäufe der letzten 6 Monate. Stornierte Buchungen zählen nicht mit.
- Optionale **Rangliste** der Personen. Aus Datenschutzgründen ist sie standardmäßig aus (*Einstellungen → Display-Optionen*).

### Preise, Kasse & System *(Admin)*
- **Getränke sortieren** durch Ziehen am Symbol.
- Getränke anlegen, umbenennen, Icon wählen, als Standard setzen oder entfernen. Preise lassen sich in 10-Cent-Schritten ändern.
- **Kassenabgleich**: Die Soll-Kasse wird aus den Bargeldbewegungen berechnet. Ein **Kassensturz** hält gezählten Betrag, Soll-Kasse und Differenz mit Datum fest, der Verlauf zeigt alle Zählungen. Auf Wunsch wird die Differenz ausgeglichen: Das ändert die Soll-Kasse, aber kein Mitgliedskonto.

  ```
  Soll-Kasse = Einzahlungen (inkl. Startguthaben)
             + Korrekturen (Gutschrift = Geld rein, Abzug = Auszahlung)
             − Ausgaben (bar aus der Kasse bezahlt)
             + Ausgleiche aus Kassenstürzen
  ```

  Ein Storno zählt wie die stornierte Buchung. Archivierte Mitglieder zählen weiter mit, Archivieren ändert die Soll-Kasse also nicht. Zusätzlich angezeigt: **Guthaben der Mitglieder** (Summe aller Konten) und **Kassenüberschuss** = Soll-Kasse − Guthaben (positiv: Getränkeerlöse übersteigen die Einkäufe).
- **Kassenbuch**: Ausgaben wie Bohnen oder Milch mit Zweck und Betrag erfassen. Der Betrag wird bar aus der Kasse entnommen, Guthaben ändern sich nie. Optional lässt sich festhalten, wer eingekauft hat. Ausgaben sind stornierbar.
- **Warnschwelle** für Guthaben einstellen (Standard < 2,00 €).
- **CSV-Monatsabrechnung** für den aktuellen Monat oder den Vormonat (Semikolon-getrennt, deutsches Zahlenformat, UTF-8 mit BOM für Excel). Kontostände und Getränkezahlen gelten zum Ende des jeweiligen Monats, Kassenstürze sind enthalten.
- **Datenbank-Backup** manuell auslösen. Zusätzlich läuft es automatisch, siehe unten. Der Zeitpunkt des letzten Backups wird angezeigt; schlägt eines fehl, erscheint eine Warnung und ein Punkt an „Einstellungen“.
- **Backup wiederherstellen** direkt in der App.
- **Kiosk-Optionen**: Bildschirm dauerhaft an, automatische Rückkehr zur Strichliste nach Inaktivität (sperrt dabei auch den Admin-Bereich wieder), Admin-PIN (4-stellig, wahlweise auch für „Guthaben“) und Standortname. Als Aktivität zählen Antippen, Wischen, Mausrad und Tastatureingaben.

## Bedienung & Darstellung

- **Automatische Skalierung**: Das Layout ist für 1280 × 800 entworfen (im Hochformat 800 × 1280) und wird auf größere Fenster und Bildschirme proportional hochskaliert. Auf einem 11"-Display mit 1920 × 1200 ist alles 1,5-fach so groß. Unter *Einstellungen → Display-Optionen → Anzeigegröße* lässt sich das zusätzlich in 10-%-Schritten anpassen (70–200 %).
- **Touch-Ziele**: Alle Schaltflächen sind mindestens 48 dp groß (Material Design; Apple empfiehlt 44 pt), die Buchungs-Buttons 56 dp. Die Desktop-Kompaktdichte von Flutter ist bewusst abgeschaltet.
- **Hoch- und Querformat**: Im Hochformat liegt die Navigation unten, und die Spalten der Seiten stehen untereinander.
- **Scrollen per Ziehen** klappt mit Finger, Stift *und* Maus. Viele Linux-Touchscreens melden sich als Maus.
- **Icons**: Die Getränke-Icons stammen aus [Phosphor Icons](https://phosphoricons.com) (MIT), 24 Motive zur Auswahl.
- **Sprache**: Deutsch und Englisch, umschaltbar unter *Einstellungen → Display-Optionen → Sprache* (Deutsch, English oder Systemsprache). Beträge, Datum und CSV-Export folgen der gewählten Sprache: Deutsch mit `12,50 €` und `;` als Trennzeichen, Englisch mit `€12.50` und `,`.
- **Formen & Tiefe**: Radien in zwei Stufen (`KRadius`): Flächen 8 px, Bedienelemente 4 px, Buchungs-Buttons als Pille. Kacheln haben einen feinen Rahmen und einen warmen, zweistufigen Schatten (`KShadow`). Primäre Buttons bekommen eine helle Innenkante. Listen und Tabellen sind zebra-gestreift, mit feinen Trennlinien und Ziffern in fester Breite.
- **Farben**: Die Palette steht zentral in `KColors` (`lib/presentation/theme.dart`). Helle, warmweiße Flächen, die Navigation in dunklem Espresso-Braun. Kupfer steht nur auf Hauptaktionen (Buchen, Speichern, Export), Messing auf Akzenten (Karten-Icons, Favoriten, Auswahl, aktives Eingabefeld).

## Architektur

Clean Architecture in drei Schichten. Die Geschäftslogik ist reines Dart und weiß nichts von Plattform oder UI.

```
lib/
├── core/money.dart              Cent-Formatierung/-Parsing je Sprache (keine doubles)
├── l10n/                        Übersetzungen (app_de.arb = Vorlage, app_en.arb)
├── domain/                      ← plattformunabhängig
│   ├── entities/                Member, Beverage, LedgerEntry, Expense, AppSettings
│   ├── repositories/            Interfaces (MemberRepository, LedgerRepository, …)
│   └── usecases/                BookBeverage, ReverseEntry, DepositMoney, CorrectBalance,
│                                CreateMember, RemoveMember, MonthlyCsvBuilder, CashStatus
├── data/                        ← Persistenz
│   ├── db/database.dart         drift-Schema (members, beverages, ledger_entries, expenses, cash_counts, settings)
│   └── repositories/            drift-Implementierungen der Interfaces
├── platform/                    ← Plattform-Adapter
│   ├── storage_paths.dart       DB-Pfad (/wfs auf ThinClients), USB-Erkennung
│   ├── kiosk_display.dart       Wakelock hinter Interface
│   └── file_services.dart       CSV-Export, Backup (VACUUM INTO)
└── presentation/                ← Flutter-UI + Riverpod
    ├── shell/                   Navigation, Inaktivitäts-Timer, PIN-Dialog
    ├── tally/ balance/ members/ statistics/ settings/
    └── providers.dart           Verdrahtung aller Schichten
```

**Grundsätze**
- **Ledger-Prinzip**: Kontostände werden nie gespeichert oder überschrieben. Jede Bewegung ist eine unveränderliche Zeile in `ledger_entries` (`purchase`, `deposit`, `correction`, `reversal`, `opening`), und der Kontostand ist `SUM(amount_cents)`. Ein Storno ist eine Gegenbuchung mit Verweis auf das Original. Ein bedingtes Update in einer Transaktion verhindert doppelte Stornos.
- **Geld als Integer-Cent**: Alle Beträge sind `int`, auch beim Parsen der Eingaben.
- **Reaktive UI**: drift-`watch()`-Streams halten jede Ansicht automatisch aktuell.
- **Lokalisierung**: Texte stehen in ARB-Dateien (`lib/l10n`), Flutters `gen-l10n` erzeugt daraus typsichere Zugriffe (`context.l10n.…`). Die Domäne liefert Fehlercodes statt Texte (`BookingError`), übersetzt wird erst in der UI.
- **Hardware abstrahiert**: Wakelock, Dateiablage und Backup liegen hinter Interfaces. Was eine Plattform nicht kann, wird ausgeblendet (z. B. der Wakelock-Schalter ohne D-Bus-Bildschirmschoner).

## Entwicklung

Voraussetzung ist das Flutter SDK (stable, ≥ 3.50). Für Linux-Builds werden außerdem `clang`, `cmake`, `ninja-build` und `libgtk-3-dev` gebraucht.

```bash
flutter pub get
```

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter test
```

```bash
flutter run -d linux
```

**Neue Sprache hinzufügen:** `lib/l10n/app_de.arb` nach `app_<code>.arb` kopieren, übersetzen und den Code in `supportedLanguages` (`lib/presentation/common/l10n.dart`) eintragen. Die Übersetzungsklassen erzeugt `flutter pub get` bzw. jeder Build automatisch.

Nach Änderungen am Schema (`lib/data/db/database.dart`) muss `build_runner` neu laufen. Außerdem `schemaVersion` erhöhen und eine Migration ergänzen.

### Umgebungsvariablen

| Variable | Zweck |
|---|---|
| `KAFFEEPOTT_DATA_DIR` | Ordner für `kaffeepott.db` (überschreibt die automatische Wahl) |
| `KAFFEEPOTT_EXPORT_DIR` | Ziel für CSV-Exporte und Backups (überschreibt die USB-Erkennung) |
| `KAFFEEPOTT_KIOSK=1` | Linux: Vollbild ohne Fensterrahmen (alternativ Startargument `--kiosk`) |

## Betrieb auf einem ThinClient

**Datenbank-Speicherort**: Ist `/wfs` beschreibbar, nutzt die App automatisch `/wfs/kaffeepott/kaffeepott.db`. Diese Partition überlebt Neustarts. Auf ThinClients mit anderem persistenten Pfad (z. B. `/userhome` mit aktivierter Persistenz) `KAFFEEPOTT_DATA_DIR` setzen.

**Paketieren**
- `flutter build linux --release` erzeugt `build/linux/x64/release/bundle/`. Das Bundle ist eigenständig, SQLite wird mitgeliefert.
- Das Bundle so paketieren, wie es das System des ThinClients vorsieht (z. B. als App oder eigene Partition), und per Autostart starten:

```bash
KAFFEEPOTT_KIOSK=1 /custom/kaffeepott/bundle/kaffeepott
```

**Backups**: Beim Start und etwa 2 Minuten nach jeder Änderung schreibt die App eine konsistente Kopie (`VACUUM INTO`) nach `<Export-Ziel>/backup/kaffeepott-JJJJ-MM-TT.db`. Die letzten 14 Tage bleiben erhalten. Das Export-Ziel ist ein eingesteckter USB-Stick (gesucht unter `/userhome/media`, `/media`, `/run/media`), sonst `<Datenordner>/export`. Dafür muss USB-Massenspeicher in der Verwaltung des ThinClients freigegeben sein.

**Wiederherstellen**: *Einstellungen → Backup wiederherstellen* listet die Dateien aus `<Export-Ziel>/backup` und `<Datenordner>/export/backup`. Die App sichert zuerst den jetzigen Stand (`vor-wiederherstellung-….db`, die letzten 5 bleiben) und ersetzt dann alle Daten in einer Transaktion. Die aktuelle Admin-PIN bleibt bestehen. Backups älterer Versionen werden angehoben, solche aus neueren Versionen abgelehnt.

**Bildschirmschoner**: Ohne D-Bus-Screensaver-Dienst (typisch für ThinClients) blendet die App den Wakelock-Schalter aus. Energiesparen dann in der Verwaltung des ThinClients abschalten.

**Uhrzeit**: Ohne NTP läuft die Systemuhr langsam auseinander. Für korrekte Zeitstempel die BIOS-Batterie prüfen und die Uhr gelegentlich stellen.

## Sicherheit & Grenzen

- Die Admin-PIN schützt nur vor versehentlichen Eingriffen. Sie liegt unverschlüsselt in der lokalen Datenbank.
- „Guthaben“ (Einzahlung, Korrektur, Storno) ist standardmäßig ohne PIN erreichbar. Einschränken lässt es sich unter *Einstellungen → Zugang & Kiosk → Guthaben mit PIN schützen*.
- Web-Build: Für SQLite im Browser bräuchte es die WASM-Variante von drift. Er ist derzeit nicht eingerichtet.

## CI/CD

`.github/workflows/build.yml` führt Analyse und Tests aus und baut danach Linux (tar.gz), Windows, macOS und Android (APK) als Build-Artefakte.

## Lizenz

[MIT](LICENSE): Nutzung, Änderung und Weitergabe sind für alle erlaubt, auch kommerziell.
