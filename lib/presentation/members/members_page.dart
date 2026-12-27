import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../common/l10n.dart';

import '../../core/money.dart';
import '../../domain/entities/member.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';
import 'member_dialog.dart';

const _num = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

enum _Sort { alpha, balance, month, total }

/// Entfernen mit Barausgleich oder mit stehen bleibendem Betrag.
enum _RemoveChoice { settle, keepBalance }

String _sortLabel(AppLocalizations l, _Sort s) => switch (s) {
  _Sort.alpha => l.sortAlpha,
  _Sort.balance => l.sortBalance,
  _Sort.month => l.sortMonth,
  _Sort.total => l.sortTotal,
};

/// Bild 3: Mitgliederliste & Statistik.
class MembersPage extends ConsumerStatefulWidget {
  const MembersPage({super.key});

  @override
  ConsumerState<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends ConsumerState<MembersPage> {
  String _query = '';
  _Sort _sort = _Sort.alpha;

  /// Archiv-Ansicht statt aktiver Mitglieder.
  bool _showArchive = false;

  List<MemberSummary> _apply(List<MemberSummary> all) {
    final q = _query.toLowerCase();
    final list = all.where((s) => q.isEmpty || s.member.fullName.toLowerCase().contains(q)).toList();
    // Bei Gleichstand alphabetisch (List.sort ist nicht stabil).
    int byName(MemberSummary a, MemberSummary b) =>
        a.member.fullName.toLowerCase().compareTo(b.member.fullName.toLowerCase());
    void by(int Function(MemberSummary) key) {
      list.sort((a, b) {
        final c = key(b).compareTo(key(a));
        return c != 0 ? c : byName(a, b);
      });
    }

    switch (_sort) {
      case _Sort.alpha:
        list.sort(byName);
      case _Sort.balance:
        by((s) => s.balanceCents);
      case _Sort.month:
        by((s) => s.monthCount);
      case _Sort.total:
        by((s) => s.totalCount);
    }
    return list;
  }

  Future<void> _delete(MemberSummary s) async {
    final l = context.l10n;
    final name = s.member.fullName;
    final balance = s.balanceCents;
    final hasEntries = await ref.read(memberRepoProvider).hasEntries(s.member.id);
    if (!mounted) return;
    final choice = await showDialog<_RemoveChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.removeTitle(name)),
        content: SizedBox(
          width: 520,
          child: Text(
            balance > 0
                ? '${l.removeSettlePositive(name, formatCents(balance))}\n\n${l.archiveWithoutSettleHint}'
                : balance < 0
                ? '${l.removeSettleNegative(name, formatCents(-balance))}\n\n${l.archiveWithoutSettleHint}'
                : hasEntries
                ? l.removeArchiveHint
                : l.removeDeleteHint,
          ),
        ),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          if (balance != 0)
            OutlinedButton(
              onPressed: () => Navigator.pop(context, _RemoveChoice.keepBalance),
              child: Text(l.archiveWithoutSettle),
            ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KColors.negative),
            onPressed: () => Navigator.pop(context, balance == 0 ? _RemoveChoice.keepBalance : _RemoveChoice.settle),
            child: Text(
              balance > 0
                  ? l.settlePayout
                  : balance < 0
                  ? l.settleCollect
                  : l.remove,
            ),
          ),
        ],
      ),
    );
    if (choice == null) return;
    final archived = choice == _RemoveChoice.settle
        ? await ref.read(settleAndRemoveMemberProvider)(s.member.id)
        : await ref.read(removeMemberProvider)(s.member.id);
    if (!mounted) return;
    showMessage(context, archived ? l.memberArchived(name) : l.memberDeleted(name));
  }

  Future<void> _restore(MemberSummary s) async {
    final l = context.l10n;
    await ref.read(restoreMemberProvider)(s.member.id);
    if (mounted) showMessage(context, l.memberRestored(s.member.fullName));
  }

  void _deposit(MemberSummary s) {
    ref.read(balanceMemberProvider.notifier).set(s.member.id);
    ref.read(sectionProvider.notifier).set(AppSection.balance);
  }

  @override
  Widget build(BuildContext context) {
    final archived = ref.watch(archivedSummariesProvider).value ?? const <MemberSummary>[];
    final list = _apply(_showArchive ? archived : ref.watch(memberSummariesProvider).value ?? const []);
    const head = TextStyle(fontWeight: FontWeight.w600, fontSize: 15);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: context.l10n.membersTitle, subtitle: context.l10n.membersSubtitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: context.l10n.searchMember,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  FilterChip(
                    avatar: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(context.l10n.archiveCount(archived.length)),
                    selected: _showArchive,
                    showCheckmark: false,
                    onSelected: (v) => setState(() => _showArchive = v),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownMenu<_Sort>(
                    initialSelection: _sort,
                    // Reine Auswahl – keine Bildschirmtastatur, kein Cursor.
                    requestFocusOnTap: false,
                    enableFilter: false,
                    label: Text(context.l10n.sortLabel),
                    onSelected: (v) => setState(() => _sort = v ?? _Sort.alpha),
                    dropdownMenuEntries: [
                      for (final v in _Sort.values) DropdownMenuEntry(value: v, label: _sortLabel(context.l10n, v)),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => showMemberDialog(context),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.addMember),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Panel(
              child: Column(
                children: [
                  Container(
                    color: KColors.surfaceAlt,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(flex: 4, child: Text(context.l10n.colName, style: head)),
                        Expanded(
                          flex: 2,
                          child: Text(context.l10n.navBalance, style: head, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(context.l10n.sortMonth, style: head, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(context.l10n.sortTotal, style: head, textAlign: TextAlign.right),
                        ),
                        SizedBox(
                          width: 172,
                          child: Text(context.l10n.colActions, style: head, textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? Center(
                            child: Text(
                              _showArchive ? context.l10n.archivedEmpty : context.l10n.noMembers,
                              style: const TextStyle(color: KColors.muted),
                            ),
                          )
                        : ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final s = list[i];
                              return ZebraRow(
                                index: i,
                                isLast: i == list.length - 1,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Row(
                                        children: [
                                          InitialsAvatar(s.member.initials, seed: s.member.id),
                                          const SizedBox(width: 10),
                                          // Name darf umbrechen; Status-Badge darunter statt daneben,
                                          // damit nichts abgeschnitten wird.
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 6),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    s.member.fullName,
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: s.member.active ? KColors.text : KColors.muted,
                                                    ),
                                                  ),
                                                  if (s.member.archived || !s.member.active)
                                                    _StatusBadge(
                                                      s.member.archived ? context.l10n.archived : context.l10n.inactive,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Align(alignment: Alignment.centerRight, child: MoneyText(s.balanceCents)),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('${s.monthCount}', textAlign: TextAlign.right, style: _num),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('${s.totalCount}', textAlign: TextAlign.right, style: _num),
                                    ),
                                    SizedBox(
                                      width: 172,
                                      child: _showArchive
                                          ? Align(
                                              alignment: Alignment.centerRight,
                                              child: OutlinedButton.icon(
                                                onPressed: () => _restore(s),
                                                icon: const Icon(Icons.unarchive_outlined),
                                                label: Text(context.l10n.restore),
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                TonalIconButton(
                                                  tooltip: context.l10n.edit,
                                                  icon: Icons.edit_outlined,
                                                  color: KColors.brass,
                                                  onPressed: () => showMemberDialog(context, existing: s.member),
                                                ),
                                                TonalIconButton(
                                                  tooltip: context.l10n.entryDeposit,
                                                  icon: Icons.savings_outlined,
                                                  onPressed: () => _deposit(s),
                                                ),
                                                TonalIconButton(
                                                  tooltip: context.l10n.actionRemove,
                                                  icon: Icons.delete_outline,
                                                  onPressed: () => _delete(s),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 3),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(color: KColors.surfaceAlt, borderRadius: KRadius.controlBorder),
    child: Text(label, style: const TextStyle(fontSize: 12, color: KColors.muted)),
  );
}
