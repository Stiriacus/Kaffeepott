import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/booking.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

Future<void> showMemberDialog(BuildContext context, {Member? existing}) => showDialog<void>(
  context: context,
  builder: (_) => _MemberDialog(existing: existing),
);

class _MemberDialog extends ConsumerStatefulWidget {
  const _MemberDialog({this.existing});
  final Member? existing;

  @override
  ConsumerState<_MemberDialog> createState() => _MemberDialogState();
}

class _MemberDialogState extends ConsumerState<_MemberDialog> {
  late final _first = TextEditingController(text: widget.existing?.firstName);
  late final _last = TextEditingController(text: widget.existing?.lastName);
  late final _short = TextEditingController(text: widget.existing?.shortName);
  final _opening = TextEditingController(text: '0,00');
  late int? _favorite = widget.existing?.favoriteBeverageId;
  late bool _active = widget.existing?.active ?? true;
  String? _error;

  bool get _isNew => widget.existing == null;

  @override
  void dispose() {
    for (final c in [_first, _last, _short, _opening]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_first.text.trim().isEmpty && _last.text.trim().isEmpty) {
      setState(() => _error = 'Bitte einen Namen angeben');
      return;
    }
    try {
      if (_isNew) {
        final opening = parseCents(_opening.text);
        if (opening == null) {
          setState(() => _error = 'Startguthaben ungültig');
          return;
        }
        await ref.read(createMemberProvider)(
          firstName: _first.text,
          lastName: _last.text,
          shortName: _short.text,
          openingBalanceCents: opening,
          favoriteBeverageId: _favorite,
          active: _active,
        );
      } else {
        final m = widget.existing!;
        await ref
            .read(memberRepoProvider)
            .update(
              Member(
                id: m.id,
                firstName: _first.text.trim(),
                lastName: _last.text.trim(),
                shortName: _short.text.trim().isEmpty ? null : _short.text.trim(),
                favoriteBeverageId: _favorite,
                active: _active,
                archived: m.archived,
                createdAt: m.createdAt,
              ),
            );
      }
      if (mounted) Navigator.of(context).pop();
    } on BookingException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final beverages = ref.watch(beveragesProvider).value ?? const [];
    Widget field(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        child,
      ],
    );

    return AlertDialog(
      title: Text(_isNew ? 'Mitglied anlegen' : 'Mitglied bearbeiten'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: field('Vorname', TextField(controller: _first, autofocus: true))),
                  const SizedBox(width: 12),
                  Expanded(child: field('Nachname', TextField(controller: _last))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: field(
                      'Kürzel (optional)',
                      TextField(controller: _short, maxLength: 3, buildCounter: _noCounter),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _isNew
                        ? field(
                            'Startguthaben (€)',
                            TextField(controller: _opening, keyboardType: TextInputType.number),
                          )
                        : field(
                            'Startguthaben (€)',
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Änderungen über „Guthaben“', style: TextStyle(color: KColors.muted)),
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              field(
                'Lieblingsgetränk (optional)',
                DropdownButtonFormField<int?>(
                  initialValue: beverages.any((b) => b.id == _favorite) ? _favorite : null,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('– keins –')),
                    for (final b in beverages)
                      DropdownMenuItem(
                        value: b.id,
                        child: Row(
                          children: [Icon(beverageIcon(b.icon), size: 18), const SizedBox(width: 8), Text(b.name)],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _favorite = v),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Erscheint als eigener Button auf der Kachel in der Strichliste',
                  style: TextStyle(fontSize: 14, color: KColors.muted),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktiv / Inaktiv'),
                subtitle: const Text(
                  'Für Urlaub oder ausgeschiedene Kollegen, ohne Historie zu löschen',
                  style: TextStyle(fontSize: 14),
                ),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              if (_error != null) Text(_error!, style: const TextStyle(color: KColors.negative)),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Abbrechen')),
        FilledButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;
}
