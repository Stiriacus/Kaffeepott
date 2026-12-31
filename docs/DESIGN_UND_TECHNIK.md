# Kaffeepott: technische und visuelle Details (Vorlage für ähnliche Apps)

Dieses Dokument fasst alle Entscheidungen zusammen, die in Kaffeepott stecken. Es ist als Übergabe gedacht: Eine neue Session oder ein neues Team kann daraus eine ähnliche Kiosk- oder Touch-App aufbauen, ohne den Code lesen zu müssen. Die Werte sind erprobt, die Fallstricke selbst erlebt.

**Kurzprofil:** Offline-Kiosk-App für eine Büro-Kaffeekasse. Sie ersetzt die Strichliste auf Papier. Zielgerät ist ein 11″-Touchscreen im Querformat (ThinClient, Linux, schreibgeschützt), dazu Builds für Windows, macOS, Android und optional Web.

---

## 1. Technologie-Stack

| Bereich | Wahl | Warum |
|---|---|---|
| Framework | Flutter 3.50 (stable), Dart 3.14 | ein Code für Linux, Windows, macOS und Android |
| UI-Bibliothek | `material_ui` (das neue, ausgelagerte Material-Paket) | `package:flutter/material.dart` ist ab 3.50 deprecated |
| State | Riverpod 3 (`flutter_riverpod`) | `StreamProvider` direkt auf DB-Streams, testbar, überschreibbar |
| Datenbank | SQLite über drift 2.x (+ `drift_dev`, `build_runner`) | typsicher, reaktive `watch()`-Streams, Transaktionen |
| Native SQLite | `sqlite3` 3.x (bringt die nativen Bibliotheken selbst mit) | `sqlite3_flutter_libs` ist eingestellt, nicht mehr nötig |
| Icons | `phosphor_flutter` (nur die Schriftdateien, siehe Fallstricke) | große, warme Icon-Auswahl (Tassen, Bohne, Tee …) |
| Weitere | `wakelock_plus`, `path_provider`, `path`, `intl` | Bildschirm wach halten, Pfade, Formate |
| Lokalisierung | `gen-l10n` + ARB-Dateien | typsichere Texte, Plural, Platzhalter |

---

## 2. Architektur (Clean Architecture)

```
lib/
├── core/money.dart              Geld als int-Cent, Formatierung/Parsing je Sprache
├── l10n/                        app_de.arb (Vorlage), app_en.arb, generierte Klassen
├── domain/                      reines Dart, kennt weder Flutter noch DB
│   ├── entities/                Member, Beverage, LedgerEntry, Expense, AppSettings
│   ├── repositories/            nur Interfaces
│   └── usecases/                BookBeverage, ReverseEntry, DepositMoney, CorrectBalance,
│                                CreateMember, RemoveMember, MonthlyCsvBuilder, CashStatus
├── data/                        drift-Schema + Implementierungen der Interfaces
├── platform/                    Adapter: Speicherpfade/USB, Wakelock, Export/Backup
└── presentation/                Flutter-UI, Riverpod-Provider, Theme
```

**Regeln:**
- Die Domäne liefert **Fehlercodes statt Texte** (`enum BookingError` + optionales `subject`). Übersetzt wird erst in der UI.
- Die Domäne erzeugt keine fertigen Beschriftungen. Die UI baut sie über Hilfsfunktionen (`entryLabel(l10n, entry)`).
- Der CSV-Builder bekommt Beschriftungen und Trennzeichen von außen (`CsvLabels`, `describe`-Callback). Dadurch bleibt er reines Dart und testbar.
- Hardware-Funktionen liegen hinter Interfaces mit `isSupported`. Was eine Plattform nicht kann, blendet die UI aus, statt einen Fehler zu zeigen.
- Provider für DB und Pfade sind **überschreibbar**. `main.dart` setzt die echten Werte, Tests nutzen eine In-Memory-DB.

---

## 3. Datenmodell und Geld

### Ledger-Prinzip (unveränderliches Buchungsjournal)
- Kontostände werden **nie gespeichert**. Jede Bewegung ist eine eigene Zeile in `ledger_entries`, der Kontostand ergibt sich als `SUM(amount_cents)`.
- Buchungsarten: `purchase` (negativ), `deposit`, `correction`, `reversal`, `opening` (Startguthaben).
- **Storno** ist eine Gegenbuchung mit Verweis auf das Original. Doppelte Stornos verhindert ein bedingtes Update in einer Transaktion: `UPDATE … SET reversed = true WHERE id = ? AND reversed = false`. Betrifft es keine Zeile, wird abgebrochen.
- Mitglieder mit Buchungen werden **archiviert statt gelöscht**, damit die Historie für die Kassenprüfung erhalten bleibt. Archivierte zählen weiter zu Guthaben und Soll-Kasse und lassen sich zurückholen. Beim Entfernen kann der Saldo bar ausgeglichen werden (Korrekturbuchung über −Saldo).
- **Soll-Kasse = Einzahlungen (inkl. Startguthaben) + Korrekturen − Ausgaben + Ausgleiche aus Kassenstürzen.** Grundlage ist ein SQL-Aggregat über das Journal; ein Storno zählt als Typ seiner Originalbuchung. Kassenüberschuss = Soll-Kasse − Summe der Mitgliedsguthaben.
- Getränke werden deaktiviert statt gelöscht. Name und Preis werden in die Buchung kopiert, damit alte Einträge stimmen, auch wenn sich der Preis später ändert.

### Geld
- Alle Beträge sind **ganze Cent als `int`**, auch beim Parsen von Eingaben. Es wird nie mit `double` gerechnet.
- `formatCents(cents, signed:)` nutzt `NumberFormat.currency` der aktuellen Sprache: `12,50 €` bzw. `€12.50`.
- `parseCents(text)` akzeptiert die Tausender- und Dezimaltrenner der Sprache und gibt bei ungültiger Eingabe `null` zurück.
- Das Ziffernfeld arbeitet intern immer mit `,`. Beschriftet ist die Taste mit dem Trennzeichen der Sprache.

### Schema-Details
- SQLite mit `PRAGMA foreign_keys = ON` und WAL-Modus. Index auf `ledger_entries(member_id, created_at)`.
- Einstellungen als Key/Value-Tabelle, gemappt auf eine unveränderliche `AppSettings`-Klasse mit `copyWith`.
- Zusammenfassungen pro Mitglied (Kontostand, heute, Monat, gesamt) kommen in **einer** `customSelect`-Abfrage mit Unterabfragen und werden per Stream beobachtet.

---

## 4. Plattform und Kiosk

- **Speicherort:** `KAFFEEPOTT_DATA_DIR` als Umgebungsvariable, sonst automatisch `/wfs/kaffeepott`, wenn dieser Ordner beschreibbar ist (ThinClient-Partition, die Neustarts übersteht), sonst `path_provider`.
- **USB-Erkennung:** sucht in `/userhome/media`, `/media` und `/run/media` und gleicht mit `/proc/mounts` ab. `KAFFEEPOTT_EXPORT_DIR` überschreibt das.
- **Backup:** `VACUUM INTO '<usb>/backup/kaffeepott-YYYY-MM-DD.db'`, die letzten 14 bleiben erhalten. Läuft beim Start und gebündelt 2 Minuten nach jeder Änderung an der Datenbank (`tableUpdates()`).
- **Wiederherstellen:** Backup kopieren, prüfen (`user_version`, `integrity_check`), auf das aktuelle Schema heben, jetzigen Stand sichern, dann per `ATTACH` alle Tabellen in einer Transaktion ersetzen. Die Datenbankverbindung bleibt offen, alle Ansichten aktualisieren sich.
- **CSV:** UTF-8 mit BOM. Auf Deutsch `;` und Dezimalkomma (öffnet direkt in Excel), auf Englisch `,` und Dezimalpunkt.
- **Kiosk-Modus (Linux-Runner):** `--kiosk` oder `KAFFEEPOTT_KIOSK=1` startet randlos im Vollbild. Die Standardgröße ist 1280×800. Angepasst in `linux/runner/my_application.cc`.
- **Inaktivität:** Ein `Listener` um die ganze App setzt bei jeder Berührung einen Timer zurück. Läuft er ab (Standard 30 s), springt die App zur Strichliste zurück und sperrt den Admin-Bereich wieder.
- **Admin-PIN:** Mitglieder und Einstellungen sind geschützt, die Guthaben-Seite bewusst nicht. Die PIN-Eingabe läuft über das eigene Ziffernfeld.
- **Wakelock:** Der Schalter erscheint nur, wenn die Plattform es unterstützt.
- **Verteilung (Ubuntu):** Tarball mit `bundle/`, `install.sh` (nach `~/.local/opt`, mit Symlink, `.desktop`-Eintrag und Icon), `uninstall.sh` (behält die Daten) und einer Anleitung. Läuft ab glibc 2.34, also ab Ubuntu 22.04.
- **CI:** GitHub Actions mit den Schritten build_runner, analyze und test, danach Artefakte für Linux (tar.gz), Windows, Android (APK) und macOS (zip).

---

## 5. Skalierung, Touch und Bedienung

### Automatische Skalierung (`UiScale`)
- Referenzgröße 1280×800 im Querformat bzw. 800×1280 im Hochformat.
- Faktor `min(Breite / 1280, Höhe / 800)`, begrenzt auf 0,6 bis 4,0, mal der Nutzereinstellung (A−/A+ in 10-%-Schritten).
- Umgesetzt in `MaterialApp.builder`: die `MediaQuery`-Größe durch den Faktor teilen, dann `Transform.scale` und `OverflowBox`. Alle Layouts rechnen so in festen logischen Pixeln, ein 15″-Bildschirm zeigt einfach alles größer.

### Touch-Standards
- Mindestgröße für alle Bedienelemente **48 dp** (Material) bzw. 44 pt (Apple). Primäre Aktionen haben **56 dp**, Buchungs-Pillen 52 dp.
- `VisualDensity.standard` und `MaterialTapTargetSize.padded` sind fest gesetzt, sonst nutzen Desktop-Plattformen eine kompakte Dichte.
- **Scrollen per Ziehen mit jedem Gerät:** eine eigene `ScrollBehavior` mit `dragDevices = PointerDeviceKind.values`. Sonst lässt Flutter auf dem Desktop nur Touch ziehen, nicht die Maus.
- Snackbars mit Aktion brauchen `persist: false`, sonst verschwinden sie nicht von selbst. Das Rückgängig-Fenster läuft nach X Sekunden ab.

### Responsives Layout
- `isPortrait(context)`: im Querformat eine Seitenleiste (116 px), im Hochformat eine untere Leiste.
- Hochformat: Listen und Details stehen untereinander, die Einstellungskarten werden zu einer scrollenden Spalte.
- Kachel-Raster über `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300)`.
- Geldbeträge stehen in `FittedBox(fit: BoxFit.scaleDown)`: Sie werden kleiner, statt umzubrechen.

---

## 6. Visuelles Design-System

### 6.1 Leitidee
Helle, warmweiße Flächen, gerahmt von dunklem Espresso-Braun, wie eine Siebträgermaschine. **Kupfer nur für echte Hauptaktionen** (Buchen, Speichern, Export), **Messing für Akzente** (Karten-Icons, Favoriten, Auswahl, aktives Eingabefeld). Keine Rosatöne. Material leitet aus einer Kupferfarbe sonst automatisch rosa Nebentöne ab, deshalb sind alle Container-Farben im `ColorScheme` ausdrücklich gesetzt.

### 6.2 Farben (`KColors`)

| Rolle | Hex | Einsatz |
|---|---|---|
| background | `#F6F5F2` | Seitenhintergrund |
| surface | `#FDFCFB` | Kacheln, Panels, Dialoge |
| surfaceAlt | `#ECE8E1` | getönte Icon-Buttons, Tabellenkopf, Badges |
| border | `#DCD5CB` | Rahmen von Eingaben und Rahmen-Buttons |
| espressoDark | `#231B17` | Navigation, gewähltes Getränk, Snackbar |
| text | `#1E1714` | Haupttext |
| muted | `#6B5F57` | Nebentext |
| onDark | `#C8BFB5` | inaktive Navigation auf Dunkel |
| copper | `#9E4B2F` | primäre Buttons, aktive Seitenleiste, Akzentkante der Auswahl |
| copperOnDark | `#D0805F` | aktiver Tab unten (aufgehellt für Kontrast ≥ 4,5:1 auf Espresso) |
| brass | `#B08D57` | Karten-Icons, Stern, Fokus-Rahmen, Schalter, PIN-Punkte |
| brassTint | `#F3EFE8` | Favoriten-Button, ausgewählte Zeile |
| negative | `#9B2C2C` | Schulden, negative Beträge |
| positive | `#3E7D4A` | Einzahlungen in der Historie |
| amber | `#C08A2E` | Warnstufe 1 (unter der Schwelle, aber positiv), Admin-Statuspunkt |
| debtTint | `#F8EDEB` | Kachel-Hintergrund bei Schulden |
| statusOk | `#7FB38A` | Statuspunkt „Kiosk-Modus“ |
| hairline | `#2D1E14` mit 10 % Deckkraft | Rahmen von Kacheln |
| rowDivider | `#2D1E14` mit 8 % Deckkraft | Zeilentrenner |
| zebra | `#F8F5F0` | jede zweite Tabellenzeile |
| disabledBg / disabledFg | `#E8E5E0` / `#7A746E` | deaktivierte Buttons (lesbar) |

**Avatar-Töne** (fest pro Person über `id % 6`, Hintergrund/Schrift):

| Ton | Hintergrund | Schrift |
|---|---|---|
| Sand | `#E9DCC6` | `#5E4A2C` |
| Salbei | `#D5E0D2` | `#3A5440` |
| Terrakotta | `#EED3C7` | `#7E3D2B` |
| Schiefer | `#D6DDE3` | `#384A59` |
| Ocker | `#EFE0BE` | `#6E5118` |
| Pflaume | `#E3D6DE` | `#5F4254` |

### 6.3 Radien (`KRadius`): zwei Stufen
- **Flächen** (Kacheln, Panels, Dialoge, Menüs, Snackbar): **8 px**.
- **Bedienelemente** (Buttons, Eingaben, Chips, Badges, Ziffern-Tasten, Segment-Buttons): **4 px**.
- **Primäre Buchungs-Buttons:** Pille (`StadiumBorder`). Sekundäre Buttons sind rund (`CircleBorder`) oder nur gerahmt.
- **Verschachtelungsregel:** Der innere Radius ist der äußere minus der Abstand, also nie größer als der umschließende Container.

### 6.4 Tiefe (`KShadow`)
- **Kachel/Panel:** Rahmen 1 px `hairline` plus zwei warme Schatten: `0 1px 2px rgba(45,30,20,.06)` und `0 4px 10px rgba(45,30,20,.04)`.
- **Primärer Button:** Elevation 1 mit warmer Schattenfarbe, dazu eine **obere Innenkante** `rgba(255,255,255,.18)`. Die Kante entsteht über `ButtonStyle.backgroundBuilder`, damit sie automatisch auf die Button-Form beschnitten wird. Deaktiviert: keine Elevation, keine Kante.
- **Aktiver Zustand:** flacherer Schatten (`0 1px 1px`), damit das Element „gedrückt“ wirkt, statt nur die Farbe zu wechseln.
- **Fixierte Leiste:** Schatten nach unten (`0 4px 8px`), sobald der Inhalt darunter durchscrollt.
- **Ziffern-Tasten:** `0 1px 2px rgba(45,30,20,.10)`.

### 6.5 Typografie
- Seitentitel 28 / w700, Kartentitel 18 / w700, Fließtext 16–17, Nebentext 14–15 in `muted`.
- Kontostand auf der Kachel: 32 / w700.
- **Ziffern in fester Breite** (`FontFeature.tabularFigures()`) bei allen Beträgen und Zählern, damit Kommas untereinander stehen.
- Lange Namen umbrechen auf **2 Zeilen**, statt mit „…“ abgeschnitten zu werden.

### 6.6 Komponenten

| Komponente | Gestaltung |
|---|---|
| **Seitenleiste** | Espresso-Hintergrund, Logo in Messing, aktiver Eintrag als Kupferfläche mit weißem Icon (Radius 8), inaktive Einträge in `onDark` |
| **Untere Leiste (Hochformat)** | Espresso-Hintergrund, aktiver Tab mit 3 px Linie oben in `copperOnDark`, Icon und Text eingefärbt, keine volle Farbfläche |
| **Modus-Anzeige** | reine Statusanzeige: 6-px-Punkt (grün = Kiosk, ocker = Admin) plus Text, ohne Rahmen |
| **Getränkeauswahl** | gleich breite Felder (min. 170 px, gleichmäßig verteilt, z. B. 3 + 3 statt 5 + 1), Höhe 68, Name höchstens 2 Zeilen; gewählt: Espresso-Fläche mit Messing-Icon und flachem Schatten |
| **Mitglieder-Kachel** | Kopfzeile: Avatar 38, Name (2 Zeilen), Badge `☕ n` (heute) rechts. Darunter der Kontostand allein und vertikal zentriert, optional ein Favoriten-Button (Rahmen in Messing, brassTint). Fußzeile mit `spaceBetween`: links `−` als runder Rahmen-Button 48×48, rechts die Pille `+ [Getränke-Icon] 0,50 €` (min. 112×52) |
| **Zweistufige Warnung** | Stufe 1 (unter der Schwelle, ≥ 0): weiße Kachel mit 3-px-Balken links in Ocker. Stufe 2 (< 0): `debtTint`-Hintergrund, roter Balken, roter Betrag |
| **Section-Card** | Panel mit Icon-Box (brassTint, Icon in Messing, Radius 4), Titel, Untertitel, Trennlinie |
| **Tonal-Icon-Button** | 48×48, Fläche `surfaceAlt`, Radius 4; „Bearbeiten“ in Messing, andere Icons in `text` |
| **Listen und Tabellen** | geschlossene Liste im Panel, Zebra-Streifen, 1-px-Trenner (nicht nach der letzten Zeile), Padding 8×10, Beträge rechtsbündig in fester Ziffernbreite |
| **Auswahl in Listen** | 3-px-Akzentkante links in Kupfer plus brassTint-Hintergrund, Name in w600 |
| **Ziffernfeld** | einzelne Tasten mit 6 px Abstand, Radius 4, weiß mit Schatten; die Löschtaste in `surfaceAlt` |
| **Eingabefelder** | weiß, Rahmen `border`, Radius 4, Fokus mit 2 px Messing |
| **Schalter/Checkbox** | Messing, wenn aktiv |
| **Snackbar** | schwebend, Espresso, Aktion in Messing, Radius 8 |
| **Icon-Auswahl** | 6-spaltiges Raster mit Beschriftung; gewählt: Espresso mit Messing-Icon |

### 6.7 Layout-Muster der Seiten
- **Strichliste:** Kopf und Getränkeleiste bleiben fixiert, nur das Kachel-Raster scrollt. Gibt es nur ein Getränk, fällt die Leiste weg und der Untertitel nennt das Getränk.
- **Guthaben:** links eine durchsuchbare Liste mit den Filtern „Alle“ und „Im Minus n“ (320 px breit), rechts das Detail-Panel. Darin der Modus-Schalter, direkt darunter die Betragsanzeige, darunter die Schnell-Einzahlung (Pillen) bzw. die Korrektur-Richtung, rechts daneben das Ziffernfeld. Es folgen „Betrag verbuchen“ und die Transaktionstabelle.
- **Mitglieder:** Werkzeugleiste (Suche, Sortierung, „Anlegen“), dann eine Tabelle mit Kopf in `surfaceAlt` und Aktionsspalte.
- **Einstellungen:** drei Karten nebeneinander (Getränke, Kasse, System), jede scrollt für sich. Im Hochformat sind die Karten so hoch wie ihr Inhalt (`SectionCard(expand: false)`, `shrinkWrap`), nur die Seite scrollt – nie Scrollen im Scrollen. Buttons haben immer die volle Spaltenbreite, unabhängig von der Textlänge der Sprache.

---

## 7. Lokalisierung
- `l10n.yaml` mit `app_de.arb` als Vorlage und `nullable-getter: false`; in der `pubspec.yaml` steht unter `flutter:` der Eintrag `generate: true`.
- Zugriff über `context.l10n.key`, mit Platzhaltern (`{name}`) und Plural (`{count, plural, =1{…} other{…}}`).
- Die Sprache ist in den Einstellungen wählbar: Deutsch (Standard), English oder Systemsprache. Standard ist bewusst nicht die Systemsprache, damit ein Kiosk mit englischem Systemgebietsschema nach einem Update nicht plötzlich die Sprache wechselt.
- `Intl.defaultLocale` wird in `app.dart` gesetzt, damit Geld- und Zahlenformate der App-Sprache folgen.
- Daten werden nicht übersetzt (Getränkenamen, Standortname, Notizen). Ist der Standortname leer, wird ein lokalisierter Standardname angezeigt.
- Neue Sprache: ARB-Datei kopieren, übersetzen und in `supportedLanguages` eintragen.

---

## 8. Fallstricke (selbst erlebt)
1. **Flutter 3.50:** `package:flutter/material.dart` ist deprecated, stattdessen `package:material_ui/material_ui.dart` verwenden. `material_ui` bringt `GlobalMaterialLocalizations` selbst mit. Wer zusätzlich `flutter_localizations` importiert, bekommt einen Namenskonflikt. Die von gen-l10n erzeugten Delegates genügen.
2. **phosphor_flutter:** Dessen Dart-Klassen kompilieren nicht mehr, weil `IconData` jetzt eine `final class` ist. Abhilfe: nur die Schrift nutzen und eigene **const**-Werte anlegen: `IconData(0xe1c2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter')`. Nicht-konstante `IconData` brechen das Icon-Tree-Shaking im Release-Build.
3. **Snackbar mit Aktion:** `persist` ist dann standardmäßig `true`. Für ein ablaufendes Rückgängig-Fenster `persist: false` setzen.
4. **Seed-Farbschema:** `ColorScheme.fromSeed` mit Kupfer erzeugt rosa Container, Trennlinien und Segmente. Deshalb `primaryContainer`, `secondaryContainer`, `outlineVariant`, `surfaceTint` und Verwandte ausdrücklich setzen.
5. **Desktop-Scrollen:** Ohne eigene `ScrollBehavior` lässt sich auf dem Desktop nicht mit der Maus ziehen.
6. **Desktop-Dichte:** Flutter macht Buttons auf dem Desktop kompakter. Für Touch `VisualDensity.standard` und `padded` erzwingen.
7. **`BuildContext` nach `await`:** Texte (`context.l10n`) und den `ScaffoldMessenger` **vor** dem `await` holen.
8. **Headless-Screenshots (Xvfb):** Ohne Fenstermanager behält das Fenster seine Startgröße. Abhilfe: `xdotool search --onlyvisible --name <Titel>`, dann `windowmove 0 0 windowsize W H`.
9. **drift:** Nach Schemaänderungen `build_runner` neu laufen lassen, `schemaVersion` erhöhen und eine Migration ergänzen.

---

## 9. Tests und Qualität
- Unit-Tests für Geld (Formatieren und Parsen in beiden Sprachen) und für das Buchungsjournal (Buchung, Storno, doppeltes Storno, Archivieren, Zurückholen, Ausgleichen und Entfernen, Soll-Kasse, CSV in beiden Sprachen) gegen eine In-Memory-SQLite-DB.
- Tests für Migration, Backup und Wiederherstellung sowie Oberflächentests in beiden Ausrichtungen, die auch Layout-Überläufe melden.
- `flutter analyze` ohne Hinweise als Ziel.
- Visuelle Kontrolle: Release-Build unter Xvfb starten, per `xdotool` klicken und tippen, mit `import -window root` Screenshots machen. Geprüft werden 1280×800, 1920×1200 (automatische Skalierung) und 1200×1920 (Hochformat).
- Installationstest des Tarballs mit einem frischen `HOME`.

---

## 10. Checkliste für eine ähnliche App
- [ ] Geld als `int` in Cent, nie `double`
- [ ] unveränderliches Journal statt gespeicherter Salden; Storno als Gegenbuchung
- [ ] Domäne ohne Texte, Fehler als Codes
- [ ] Plattformfunktionen hinter Interfaces mit `isSupported`
- [ ] automatische Skalierung auf eine Referenzauflösung, zusätzlich vom Nutzer einstellbar
- [ ] Touch-Mindestgrößen 48 / 56 dp, Ziehen-Scrollen für alle Geräte
- [ ] Inaktivitäts-Timer und Admin-PIN für den Kiosk-Betrieb
- [ ] Design-Tokens zentral: Farben, zwei Radien-Stufen, Schatten
- [ ] Akzentfarbe nur für Hauptaktionen, zweite Metallfarbe für Akzente
- [ ] zweistufige Warnungen über Farbbalken statt Flächen in Alarmfarbe
- [ ] Tabellen mit Zebra-Streifen, feinen Trennern und Ziffern fester Breite
- [ ] Lokalisierung ab Tag 1 (ARB-Dateien); CSV-Trennzeichen je Sprache
- [ ] Backup per `VACUUM INTO`, CSV mit BOM

## Robustheit (Ergebnisse des E2E-Tests, ab v1.5.0)

- **Leere Listen:** Jedes Raster prüft auf 0 Elemente, bevor es Spalten berechnet (`clamp(1, 0)` wirft sonst). Ohne Getränke zeigt die Strichliste einen Hinweis statt eines grauen Fehlerbildschirms.
- **Rahmen im Vordergrund:** Panels, Kacheln und Tabellen zeichnen ihren 1-px-Rahmen als `foregroundDecoration`. So ragen Zebra-Streifen und Hover-Flächen nicht über die Kante.
- **Menüfarben:** Alle `surfaceContainer*`-Töne im `ColorScheme` sind explizit gesetzt. Sonst leitet Material 3 aus der Seed-Farbe Rosa für Dropdowns und Menüs ab.
- **Inaktivität:** Der Timer wird bei Pointer-Down, -Move, Mausrad/Trackpad und jedem Tastendruck (`HardwareKeyboard.addHandler`) zurückgesetzt. Dialoge schließen also nicht mitten im Tippen.
- **Sortierung:** Bei Gleichstand immer alphabetisch als zweites Kriterium.
- **Destruktive Aktionen** (Getränk entfernen, Mitglied entfernen) fragen immer nach.
- **CSV:** Buchungsarten sind übersetzt. Archivierte mit Saldo oder Monatsbuchungen erscheinen mit Status „archiviert“; Namen werden aus allen Mitgliedern aufgelöst.
