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

  List<MemberSummary> _apply(List<MemberSummary> all) {
    final q = _query.toLowerCase();
    final list = all.where((s) => q.isEmpty || s.member.fullName.toLowerCase().contains(q)).toList();
    switch (_sort) {
      case _Sort.alpha:
        break; // bereits alphabetisch aus der Datenbank
      case _Sort.balance:
        list.sort((a, b) => b.balanceCents.compareTo(a.balanceCents));
      case _Sort.month:
        list.sort((a, b) => b.monthCount.compareTo(a.monthCount));
      case _Sort.total:
        list.sort((a, b) => b.totalCount.compareTo(a.totalCount));
    }
    return list;
  }

  Future<void> _delete(MemberSummary s) async {
    final hasBalance = s.balanceCents != 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.removeTitle(s.member.fullName)),
        content: Text(
          '${hasBalance ? '${context.l10n.removeBalanceWarning(formatCents(s.balanceCents, signed: true))}\n\n' : ''}'
          '${context.l10n.removeArchiveHint}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KColors.negative),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final archived = await ref.read(removeMemberProvider)(s.member.id);
    if (!mounted) return;
    final l = context.l10n;
    showMessage(context, archived ? l.memberArchived(s.member.fullName) : l.memberDeleted(s.member.fullName));
  }

  void _deposit(MemberSummary s) {
    ref.read(balanceMemberProvider.notifier).set(s.member.id);
    ref.read(sectionProvider.notifier).set(AppSection.balance);
  }

  @override
  Widget build(BuildContext context) {
    final list = _apply(ref.watch(memberSummariesProvider).value ?? const []);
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
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: context.l10n.searchMember),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownMenu<_Sort>(
                    initialSelection: _sort,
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
                            child: Text(context.l10n.noMembers, style: TextStyle(color: KColors.muted)),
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
                                          Flexible(
                                            child: Text(
                                              s.member.fullName,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(color: s.member.active ? KColors.text : KColors.muted),
                                            ),
                                          ),
                                          if (!s.member.active) ...[
                                            const SizedBox(width: 8),
                                            Chip(
                                              label: Text(context.l10n.inactive, style: TextStyle(fontSize: 13)),
                                              visualDensity: VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                            ),
                                          ],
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
                                      child: Row(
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
