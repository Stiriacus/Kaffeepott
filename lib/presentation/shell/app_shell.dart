import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../balance/balance_page.dart';
import '../members/members_page.dart';
import '../providers.dart';
import '../settings/settings_page.dart';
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

  static const _protected = {AppSection.members, AppSection.settings};

  @override
  void initState() {
    super.initState();
    // Sicherung beim Start.
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(backupServiceProvider).backupNow());
  }

  @override
  void dispose() {
    _idle?.cancel();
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
      Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  Future<void> _go(AppSection target) async {
    final settings = ref.read(settingsProvider).value;
    if (_protected.contains(target) &&
        (settings?.pinEnabled ?? false) &&
        !ref.read(adminUnlockedProvider)) {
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
    // Jede Änderung an Mitgliedern/Buchungen löst ein gebündeltes Backup aus.
    ref.listen(memberSummariesProvider, (prev, next) {
      if (prev?.hasValue ?? false) ref.read(backupServiceProvider).scheduleBackup();
    });

    final section = ref.watch(sectionProvider);
    final unlocked = ref.watch(adminUnlockedProvider);
    final pinEnabled = ref.watch(settingsProvider).value?.pinEnabled ?? false;

    final page = switch (section) {
      AppSection.tally => const TallyPage(),
      AppSection.balance => const BalancePage(),
      AppSection.members => const MembersPage(),
      AppSection.settings => const SettingsPage(),
    };

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetIdle(),
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              _Sidebar(
                current: section,
                onSelect: _go,
                modeLabel: pinEnabled && unlocked ? 'Admin-Modus' : 'Kiosk-Modus',
              ),
              const VerticalDivider(width: 1),
              Expanded(child: page),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect, required this.modeLabel});
  final AppSection current;
  final ValueChanged<AppSection> onSelect;
  final String modeLabel;

  static const _items = [
    (AppSection.tally, Icons.format_list_numbered, 'Strichliste'),
    (AppSection.balance, Icons.account_balance_wallet_outlined, 'Guthaben'),
    (AppSection.members, Icons.people_outline, 'Mitglieder'),
    (AppSection.settings, Icons.settings_outlined, 'Einstellungen'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        width: 104,
        color: KColors.sidebar,
        child: Column(
          children: [
            const SizedBox(height: 18),
            const Icon(Icons.coffee, size: 40, color: KColors.copper),
            const SizedBox(height: 4),
            const Text('Kaffeepott', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 24),
            for (final (section, icon, label) in _items)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Material(
                  color: section == current ? KColors.copper : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(section),
                    child: SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: section == current ? Colors.white : KColors.text),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              color: section == current ? Colors.white : KColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: KColors.surface,
                border: Border.all(color: KColors.border),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(modeLabel, style: const TextStyle(fontSize: 10.5)),
            ),
          ],
        ),
      );
}
