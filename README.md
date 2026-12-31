<p align="center"><img src="assets/branding/logo.png" width="112" alt="Kaffeepott logo"></p>

<h1 align="center">Kaffeepott</h1>

[![Build & Test](https://github.com/Stiriacus/Kaffeepott/actions/workflows/build.yml/badge.svg)](https://github.com/Stiriacus/Kaffeepott/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/Stiriacus/Kaffeepott)](https://github.com/Stiriacus/Kaffeepott/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**An offline kiosk app for the office coffee fund.** Kaffeepott replaces the paper tally sheet next to the coffee machine with a touch interface built for 11" displays in landscape.

The main target is a **ThinClient** (read-only Linux, local SQLite database). The same Flutter code base also builds for Linux, Windows, macOS and Android.

**Website & preview:** <https://stiriacus.github.io/Kaffeepott/> · **Download:** [latest release](https://github.com/Stiriacus/Kaffeepott/releases/latest) · *[Deutsche Version](README.de.md)*

| Tally | Balances |
|---|---|
| ![Tally](docs/screenshots/tally.webp) | ![Balances](docs/screenshots/balance.webp) |
| **Members** | **Settings** |
| ![Members](docs/screenshots/members.webp) | ![Settings](docs/screenshots/settings.webp) |

In portrait, the navigation moves to the bottom and the drinks wrap into several rows.

<img src="docs/screenshots/portrait_tally.webp" width="300" alt="Tally in portrait">

## Download

| Platform | File | Notes |
|---|---|---|
| Linux x64 (Ubuntu 22.04+, ThinClient) | `kaffeepott-linux-x64.tar.gz` | Unpack, then `./kaffeepott.sh` or `./install.sh` (see `INSTALL.md` in the archive) |
| Windows x64 | `kaffeepott-windows-x64.zip` | Unpack and run `kaffeepott.exe`. Unsigned: SmartScreen may ask once |
| macOS | `kaffeepott-macos.zip` | Unsigned: right-click → *Open* on first launch |
| Android | `kaffeepott-android.apk` | Sideload. Each build is signed with a fresh debug key: uninstall the old version before updating (export a backup first) |

All files are attached to each [release](https://github.com/Stiriacus/Kaffeepott/releases).

## Features

### Tally & quick booking
- Pick a drink from the chips. The default drink is preselected.
- **＋** books the selected drink.
- People with a **favourite drink** get an extra button for it on their tile (e.g. "Cappuccino €0.80").
- With only one drink defined, the drink picker and favourite button disappear and "＋" books that drink directly.
- **－** reverses the person's latest open booking. After every booking an **Undo** banner stays visible for 5 seconds.
- Two-stage warning: below the warning threshold but still positive, the tile gets an ochre bar on the left. In debt, it is also tinted red and the bar and amount turn red.
- Every person has a fixed avatar tone so you find your own name faster. The ☕ badge shows today's drinks.
- The drink bar stays visible while scrolling. The "+" button shows the icon of the selected drink, so wrong bookings stand out immediately.
- The drink selection returns to the default drink a few seconds after a booking, or after 30 seconds without one, so the next person does not book the wrong drink by accident.
- With more than 12 active people, a **letter bar** filters by first letter.
- Without any drinks, the tally shows a hint instead of an empty grid.

### Balances & deposits
- Search people or filter to "In debt".
- Enter amounts with quick buttons (+5/+10/+20/+50) or the number pad.
- Mode **Deposit** (always positive) or **Correction** (credit or deduction/payout).
- Optional **note** for deposits and corrections, shown in the history and the CSV.
- Recent transactions are listed. Every booking can be **reversed** after a confirmation; reversed bookings are struck through.

### Members & statistics *(admin)*
- Search and sort by name, balance, consumption this month or in total (ties are sorted by name).
- Create or edit members: first name, last name, initials, opening balance, favourite drink, active/inactive.
- Row actions: edit, start a deposit (jumps to "Balance"), remove. Members with bookings are **archived** instead of deleted so the history is kept.
- **Remove with settlement**: with a remaining balance or debt, the dialog offers "Pay out and remove" or "Collect and remove". This books the cash payment as a correction and leaves the account at zero. Alternatively "Archive without settling" keeps the amount, and it still counts towards member balances.
- **Archive**: the "Archive" chip lists archived members with their balance. "Restore" makes them active again.

### Statistics *(admin)*
- Per month: drinks sold, drink revenue, purchases and result, consumption per drink, and revenue vs. purchases for the last 6 months. Reversed bookings are left out.
- Optional **ranking** of people. It is off by default for privacy (*Settings → Display options*).

### Prices, cash & system *(admin)*
- **Reorder drinks** by dragging the icon.
- Add, rename, pick an icon, set as default or remove drinks (with confirmation). Change prices in 10-cent steps.
- **Cash reconciliation**: the expected cash is calculated from cash movements. A **cash count** records the counted cash, the expected cash and the difference with a date; a history lists all counts. Optionally, the difference is settled by an adjustment that changes the expected cash but no member account.

  ```
  Expected cash = deposits (incl. opening balances)
                + corrections (credit = cash in, deduction = payout)
                − expenses (paid in cash from the till)
                + adjustments from cash counts
  ```

  A reversal counts like the booking it reverses. Archived members still count, so archiving never changes the expected cash. Also shown: **member balances** (sum of all accounts) and the **fund surplus** = expected cash − member balances (positive: drink revenue exceeds purchases).
- **Cash book**: record expenses such as beans or milk with purpose and amount. They are paid in cash from the till and never change a member's balance. You can note who did the shopping, and reverse an expense.
- **Warning threshold** for balances (default < €2.00).
- **Monthly CSV statement** for the current or previous month (UTF-8 with BOM for Excel). Balances and drink counts are as of the end of that month. Archived members appear when they have a balance or bookings in that month. Cash counts are included.
- **Database backup** on demand, plus automatic backups (see below). The time of the last backup is shown; if a backup fails, a warning appears and *Settings* gets a dot.
- **Restore** a backup directly in the app.
- **Kiosk options**: keep the screen on, return to the tally after inactivity (also locks the admin area again), 4-digit admin PIN (optionally also for "Balance"), location name. Taps, drags, mouse wheel and keyboard input all count as activity.

## Look & feel

- **Automatic scaling**: designed for 1280 × 800 (portrait 800 × 1280) and scaled up proportionally. On an 11" display with 1920 × 1200 everything is 1.5× larger. *Settings → Display options → Display size* adjusts this further in 10 % steps (70–200 %).
- **Touch targets**: every button is at least 48 dp, booking buttons 56 dp. Flutter's compact desktop density is switched off on purpose.
- **Portrait and landscape**: in portrait, the navigation sits at the bottom and page columns stack.
- **Drag to scroll** works with finger, pen *and* mouse. Many Linux touch screens report as a mouse.
- **Icons**: drink icons come from [Phosphor Icons](https://phosphoricons.com) (MIT), 24 to choose from.
- **Language**: German and English, switchable in *Settings → Display options → Language* (Deutsch, English or system language). Amounts, dates and the CSV export follow the language: German uses `12,50 €` and `;`, English `€12.50` and `,`.
- **Shape & depth**: two radius levels (`KRadius`): surfaces 8 px, controls 4 px, booking buttons as pills. Tiles have a fine border drawn in the foreground and a warm two-layer shadow (`KShadow`). Tables are zebra-striped with tabular figures.
- **Colours**: the palette lives in `KColors` (`lib/presentation/theme.dart`). Warm white surfaces, dark espresso navigation, copper only on primary actions, brass for accents.

A detailed write-up of the technical and visual decisions (in German) is in [`docs/DESIGN_UND_TECHNIK.md`](docs/DESIGN_UND_TECHNIK.md).

## Architecture

Clean Architecture in three layers. Business logic is plain Dart and knows nothing about platform or UI.

```
lib/
├── core/money.dart              Cent formatting/parsing per locale (no doubles)
├── l10n/                        Translations (app_de.arb = template, app_en.arb)
├── domain/                      ← platform independent
│   ├── entities/                Member, Beverage, LedgerEntry, Expense, AppSettings
│   ├── repositories/            Interfaces (MemberRepository, LedgerRepository, …)
│   └── usecases/                BookBeverage, ReverseEntry, DepositMoney, CorrectBalance,
│                                CreateMember, RemoveMember, SettleAndRemoveMember,
│                                RestoreMember, MonthlyCsvBuilder, CashStatus
├── data/                        ← persistence
│   ├── db/database.dart         drift schema (members, beverages, ledger_entries, expenses, cash_counts, settings)
│   └── repositories/            drift implementations of the interfaces
├── platform/                    ← platform adapters
│   ├── storage_paths.dart       DB path (/wfs on ThinClients), USB detection
│   ├── kiosk_display.dart       Wakelock behind an interface
│   └── file_services.dart       CSV export, backup (VACUUM INTO)
└── presentation/                ← Flutter UI + Riverpod
    ├── shell/                   Navigation, inactivity timer, PIN dialog
    ├── tally/ balance/ members/ statistics/ settings/
    └── providers.dart           Wiring of all layers
```

**Principles**
- **Ledger**: balances are never stored or overwritten. Every movement is an immutable row in `ledger_entries` (`purchase`, `deposit`, `correction`, `reversal`, `opening`), and a balance is `SUM(amount_cents)`. A reversal is a counter-booking that references the original. A conditional update inside a transaction prevents double reversals.
- **Money as integer cents**: every amount is an `int`, including parsed input.
- **Reactive UI**: drift `watch()` streams keep every view up to date.
- **Localization**: texts live in ARB files (`lib/l10n`); Flutter's `gen-l10n` generates type-safe accessors (`context.l10n.…`). The domain returns error codes (`BookingError`), translated only in the UI.
- **Hardware abstracted**: wakelock, file storage and backup sit behind interfaces. Features a platform cannot offer are hidden.

## Development

You need the Flutter SDK (stable, ≥ 3.50). Linux builds also need `clang`, `cmake`, `ninja-build` and `libgtk-3-dev`.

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

**Adding a language:** copy `lib/l10n/app_de.arb` to `app_<code>.arb`, translate it and add the code to `supportedLanguages` in `lib/presentation/common/l10n.dart`.

After schema changes (`lib/data/db/database.dart`) run `build_runner` again, bump `schemaVersion` and add a migration.

### Environment variables

| Variable | Purpose |
|---|---|
| `KAFFEEPOTT_DATA_DIR` | Folder for `kaffeepott.db` (overrides the automatic choice) |
| `KAFFEEPOTT_EXPORT_DIR` | Target for CSV exports and backups (overrides USB detection) |
| `KAFFEEPOTT_KIOSK=1` | Linux: full screen without window decorations (or start argument `--kiosk`) |

## Running on a ThinClient

**Database location**: if `/wfs` is writable, the app uses `/wfs/kaffeepott/kaffeepott.db`, which survives reboots. On ThinClients with another persistent path (e.g. `/userhome` with persistence enabled), set `KAFFEEPOTT_DATA_DIR`.

**Packaging**
- `flutter build linux --release` creates `build/linux/x64/release/bundle/`. The bundle is self-contained; SQLite is included.
- Package the bundle the way the ThinClient's system expects it (e.g. as an app or a custom partition) and start it via autostart:

```bash
KAFFEEPOTT_KIOSK=1 /custom/kaffeepott/bundle/kaffeepott
```

**Backups**: at start-up and about 2 minutes after every change, the app writes a consistent copy (`VACUUM INTO`) to `<export target>/backup/kaffeepott-YYYY-MM-DD.db` and keeps the last 14 days. The export target is a plugged-in USB stick (searched in `/userhome/media`, `/media`, `/run/media`), otherwise `<data folder>/export`. USB mass storage must be allowed in the ThinClient's management settings.

**Restore**: *Settings → Restore a backup* lists the files in `<export target>/backup` and `<data folder>/export/backup`. The app first saves the present state (`vor-wiederherstellung-….db`, the last 5 are kept), then replaces all data in one transaction. The current admin PIN is kept. Backups from older versions are upgraded, those from newer versions are rejected.

**Screen saver**: without a D-Bus screen saver service (typical for ThinClients) the app hides the wakelock switch. Disable power saving in the ThinClient's management settings instead.

**Clock**: without NTP the system clock drifts. Check the BIOS battery and set the clock occasionally for correct timestamps.

## Security & limits

- The admin PIN only guards against accidental changes. It is stored unencrypted in the local database.
- "Balance" (deposit, correction, reversal) is reachable without PIN by default. To restrict it, turn on *Settings → Access & kiosk → Protect balances with the PIN*.
- Web build: SQLite in the browser would need drift's WASM variant. It is not set up.

## CI/CD

- `.github/workflows/build.yml` runs analysis and tests, then builds Linux, Windows, macOS and Android on every push.
- `.github/workflows/publish-releases.yml` turns every `release-notes/vX.Y.Z.md` into a GitHub release (tag, title and notes from the file) and marks the highest version as latest. On the default branch it also updates the title and notes of existing releases from these files, so edit the files, not the release on GitHub. **To publish a new version:** bump `version` in `pubspec.yaml`, add `release-notes/vX.Y.Z.md` with `commit: current`, push.
- `.github/workflows/release.yml` builds all four platforms for a release tag and attaches the files to the release. It is called by the workflow above, runs when a release is published by hand, or manually with a tag (*Actions → Release → Run workflow*).
- `.github/workflows/pages.yml` publishes the website in `site/` to GitHub Pages.

## License

[MIT](LICENSE): free for everyone to use, modify and share, including commercially.
