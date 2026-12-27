import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/member.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';
import 'member_dialog.dart';

enum _Sort { alpha, balance, month, total }

const _sortLabels = {
  _Sort.alpha: 'Alphabetisch',
  _Sort.balance: 'Guthaben',
  _Sort.month: 'Verbrauch (Monat)',
  _Sort.total: 'Verbrauch (Gesamt)',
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
        title: Text('${s.member.fullName} entfernen?'),
        content: Text(
          '${hasBalance ? 'Achtung: Das Konto hat noch ${formatCents(s.balanceCents, signed: true)}. Bitte vorher auszahlen bzw. ausgleichen.\n\n' : ''}'
          'Mitglieder mit Buchungen werden archiviert – die Historie bleibt für die Kassenprüfung erhalten.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KColors.negative),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final archived = await ref.read(removeMemberProvider)(s.member.id);
    if (mounted) showMessage(context, '${s.member.fullName} ${archived ? 'archiviert' : 'gelöscht'}');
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
        const PageHeader(title: 'Mitgliederliste & Statistik', subtitle: 'Verwaltung des Teams & Kaffeeverbrauch'),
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
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Mitglied suchen…'),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownMenu<_Sort>(
                    initialSelection: _sort,
                    label: const Text('Sortieren'),
                    onSelected: (v) => setState(() => _sort = v ?? _Sort.alpha),
                    dropdownMenuEntries: [
                      for (final e in _sortLabels.entries) DropdownMenuEntry(value: e.key, label: e.value),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => showMemberDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Mitglied anlegen'),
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
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    color: KColors.surfaceAlt,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: const Row(
                      children: [
                        Expanded(flex: 4, child: Text('Name', style: head)),
                        Expanded(
                          flex: 2,
                          child: Text('Guthaben', style: head, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('Verbrauch (Monat)', style: head, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('Verbrauch (Gesamt)', style: head, textAlign: TextAlign.right),
                        ),
                        SizedBox(
                          width: 172,
                          child: Text('Aktionen', style: head, textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? const Center(
                            child: Text('Keine Mitglieder', style: TextStyle(color: KColors.muted)),
                          )
                        : ListView.separated(
                            itemCount: list.length,
                            separatorBuilder: (_, _) => const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final s = list[i];
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Row(
                                        children: [
                                          InitialsAvatar(s.member.initials),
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
                                            const Chip(
                                              label: Text('inaktiv', style: TextStyle(fontSize: 13)),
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
                                    Expanded(flex: 2, child: Text('${s.monthCount}', textAlign: TextAlign.right)),
                                    Expanded(flex: 2, child: Text('${s.totalCount}', textAlign: TextAlign.right)),
                                    SizedBox(
                                      width: 172,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TonalIconButton(
                                            tooltip: 'Bearbeiten',
                                            icon: Icons.edit_outlined,
                                            color: KColors.brass,
                                            onPressed: () => showMemberDialog(context, existing: s.member),
                                          ),
                                          TonalIconButton(
                                            tooltip: 'Einzahlung',
                                            icon: Icons.savings_outlined,
                                            onPressed: () => _deposit(s),
                                          ),
                                          TonalIconButton(
                                            tooltip: 'Archivieren / Löschen',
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
