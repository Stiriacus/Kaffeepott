import 'dart:async';

import '../common/l10n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../balance/balance_page.dart';
import '../common/ui_scale.dart';
import '../members/members_page.dart';
import '../providers.dart';
import '../settings/settings_page.dart';
import '../statistics/statistics_page.dart';
import '../tally/tally_page.dart';
import '../theme.dart';
import 'pin_dialog.dart';

/// Rahmen mit Navigationsleiste, Inaktivitäts-Timer, Wakelock und Backups.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  Timer? _idle;

  static const _protected = {AppSection.members, AppSection.statistics, AppSection.settings};
  StreamSubscription<void>? _changes;

  /// Jede Taste zählt als Aktivität (z. B. Tippen in einem Dialog).
  bool _onKey(KeyEvent event) {
    _resetIdle();
    return false; // Ereignis nicht verbrauchen
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    final backup = ref.read(backupServiceProvider);
    // Sicherung beim Start, danach gebündelt nach jeder Datenänderung –
    // auch bei Ausgaben, Kassenstürzen, Preisen und Einstellungen.
    WidgetsBinding.instance.addPostFrameCallback((_) => backup.backupNow());
    _changes = ref.read(databaseProvider).tableUpdates().listen((_) => backup.scheduleBackup());
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _idle?.cancel();
    _changes?.cancel();
    super.dispose();
  }

  void _resetIdle() {
    _idle?.cancel();
    final seconds = ref.read(settingsProvider).value?.inactivityTimeoutSeconds ?? 30;
    if (seconds <= 0) return;
    _idle = Timer(Duration(seconds: seconds), () {
      if (!mounted) return;
      ref.read(adminUnlockedProvider.notifier).set(false);
      ref.read(sectionProvider.notifier).set(AppSection.tally);
      ref.read(tallySelectionProvider.notifier).reset();
      Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  Future<void> _go(AppSection target) async {
    final settings = ref.read(settingsProvider).value;
    final protected =
        _protected.contains(target) || (target == AppSection.balance && (settings?.protectBalance ?? false));
    if (protected && (settings?.pinEnabled ?? false) && !ref.read(adminUnlockedProvider)) {
      final ok = await showPinDialog(context, expected: settings!.adminPin!);
      if (!ok) return;
      ref.read(adminUnlockedProvider.notifier).set(true);
    }
    ref.read(sectionProvider.notifier).set(target);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (prev, next) {
      final on = next.value?.keepScreenOn;
      if (on != null && on != prev?.value?.keepScreenOn) {
        ref.read(kioskDisplayProvider).setKeepScreenOn(on);
      }
      _resetIdle();
    });

    final section = ref.watch(sectionProvider);
    final unlocked = ref.watch(adminUnlockedProvider);
    final pinEnabled = ref.watch(settingsProvider).value?.pinEnabled ?? false;

    final page = switch (section) {
      AppSection.tally => const TallyPage(),
      AppSection.balance => const BalancePage(),
      AppSection.members => const MembersPage(),
      AppSection.statistics => const StatisticsPage(),
      AppSection.settings => const SettingsPage(),
    };

    final modeLabel = pinEnabled && unlocked ? context.l10n.modeAdmin : context.l10n.modeKiosk;
    final portrait = isPortrait(context);
    // Fehlgeschlagenes Backup: Warnpunkt an „Einstellungen“.
    final warn = {if (ref.watch(backupStatusProvider).value?.failed ?? false) AppSection.settings};

    return Listener(
      behavior: HitTestBehavior.translucent,
      // Antippen, Ziehen und Mausrad zählen als Aktivität.
      onPointerDown: (_) => _resetIdle(),
      onPointerMove: (_) => _resetIdle(),
      onPointerSignal: (_) => _resetIdle(),
      onPointerPanZoomUpdate: (_) => _resetIdle(),
      child: Scaffold(
        body: SafeArea(
          child: portrait
              ? Column(
                  children: [
                    Expanded(child: page),
                    const Divider(height: 1),
                    _BottomBar(current: section, onSelect: _go, modeLabel: modeLabel, warn: warn),
                  ],
                )
              : Row(
                  children: [
                    _Sidebar(current: section, onSelect: _go, modeLabel: modeLabel, warn: warn),
                    Expanded(child: page),
                  ],
                ),
        ),
      ),
    );
  }
}

List<(AppSection, IconData, String)> _navItems(AppLocalizations l) => [
  (AppSection.tally, Icons.format_list_numbered, l.navTally),
  (AppSection.balance, Icons.account_balance_wallet_outlined, l.navBalance),
  (AppSection.members, Icons.people_outline, l.navMembers),
  (AppSection.statistics, Icons.bar_chart, l.navStatistics),
  (AppSection.settings, Icons.settings_outlined, l.navSettings),
];

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.warn,
  });
  final bool warn;
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? KColors.copper : Colors.transparent,
    borderRadius: KRadius.containerBorder,
    child: InkWell(
      borderRadius: KRadius.containerBorder,
      onTap: onTap,
      child: SizedBox(
        height: 72,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: warn,
              backgroundColor: KColors.amber,
              smallSize: 10,
              child: Icon(icon, size: 28, color: selected ? Colors.white : KColors.onDark),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 13, color: selected ? Colors.white : KColors.onDark)),
          ],
        ),
      ),
    ),
  );
}

/// Reine Statusanzeige (kein Button): Punkt + Text, ohne Rahmen.
class _ModeBadge extends StatelessWidget {
  const _ModeBadge(this.label, {required this.admin});
  final String label;
  final bool admin;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: admin ? KColors.amber : KColors.statusOk, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: const TextStyle(fontSize: 13, color: KColors.onDark)),
      ),
    ],
  );
}

/// Tab der unteren Leiste: aktiv = schlanke Kupferlinie oben, Icon und Text
/// eingefärbt – leichter als ein voller Farbblock.
class _BottomTab extends StatelessWidget {
  const _BottomTab({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.warn,
  });
  final bool warn;
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? KColors.copperOnDark : KColors.onDark;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: selected ? KColors.copperOnDark : Colors.transparent, width: 3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: warn,
              backgroundColor: KColors.amber,
              smallSize: 10,
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 13, color: color, fontWeight: selected ? FontWeight.w700 : FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.current, required this.onSelect, required this.modeLabel, required this.warn});
  final Set<AppSection> warn;
  final AppSection current;
  final ValueChanged<AppSection> onSelect;
  final String modeLabel;

  @override
  Widget build(BuildContext context) => Container(
    color: KColors.espressoDark,
    child: Row(
      children: [
        for (final (section, icon, label) in _navItems(context.l10n))
          Expanded(
            child: _BottomTab(
              selected: section == current,
              icon: icon,
              label: label,
              warn: warn.contains(section),
              onTap: () => onSelect(section),
            ),
          ),
      ],
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect, required this.modeLabel, required this.warn});
  final Set<AppSection> warn;
  final AppSection current;
  final ValueChanged<AppSection> onSelect;
  final String modeLabel;

  @override
  Widget build(BuildContext context) => Container(
    width: 116,
    color: KColors.espressoDark,
    child: Column(
      children: [
        const SizedBox(height: 18),
        // App-Logo (Quelle: packaging/icon.svg) – dasselbe Motiv wie das App-Icon.
        Image.asset('assets/branding/logo.png', width: 56, height: 56, filterQuality: FilterQuality.medium),
        const SizedBox(height: 4),
        const Text(
          'Kaffeepott',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
        ),
        const SizedBox(height: 24),
        for (final (section, icon, label) in _navItems(context.l10n))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: _NavButton(
              selected: section == current,
              icon: icon,
              label: label,
              warn: warn.contains(section),
              onTap: () => onSelect(section),
            ),
          ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _ModeBadge(modeLabel, admin: modeLabel == context.l10n.modeAdmin),
        ),
      ],
    ),
  );
}
