import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/beverage.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

Future<void> showBeverageDialog(BuildContext context, {Beverage? existing, bool isDefault = false}) =>
    showDialog<void>(context: context, builder: (_) => _BeverageDialog(existing: existing, isDefault: isDefault));

class _BeverageDialog extends ConsumerStatefulWidget {
  const _BeverageDialog({this.existing, required this.isDefault});
  final Beverage? existing;
  final bool isDefault;

  @override
  ConsumerState<_BeverageDialog> createState() => _BeverageDialogState();
}

class _BeverageDialogState extends ConsumerState<_BeverageDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _price = TextEditingController(
      text: widget.existing == null ? '' : formatCents(widget.existing!.priceCents).replaceAll(' €', ''));
  late String _icon = widget.existing?.icon ?? 'coffee';
  late bool _default = widget.isDefault;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _setDefault(int id) async {
    final repo = ref.read(settingsRepoProvider);
    final s = await repo.load();
    await repo.save(AppSettings(
      warnThresholdCents: s.warnThresholdCents,
      keepScreenOn: s.keepScreenOn,
      inactivityTimeoutSeconds: s.inactivityTimeoutSeconds,
      adminPin: s.adminPin,
      defaultBeverageId: id,
      paypalLink: s.paypalLink,
      countedCashCents: s.countedCashCents,
      undoSeconds: s.undoSeconds,
      kioskName: s.kioskName,
    ));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = parseCents(_price.text);
    if (name.isEmpty) return setState(() => _error = 'Bitte einen Namen angeben');
    if (price == null || price < 0) return setState(() => _error = 'Preis ungültig');
    final repo = ref.read(beverageRepoProvider);
    final e = widget.existing;
    int id;
    if (e == null) {
      id = await repo.insert(name: name, priceCents: price, icon: _icon);
    } else {
      id = e.id;
      await repo.update(Beverage(id: e.id, name: name, priceCents: price, icon: _icon, sortOrder: e.sortOrder));
    }
    if (_default && !widget.isDefault) await _setDefault(id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    await ref.read(beverageRepoProvider).deactivate(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.existing == null ? 'Neues Getränk' : 'Getränk bearbeiten'),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(controller: _name, autofocus: true, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            TextField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Preis', suffixText: '€', hintText: '0,50'),
            ),
            const SizedBox(height: 12),
            const Text('Icon', style: TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in beverageIcons.entries)
                ChoiceChip(
                  label: Icon(e.value, size: 20, color: _icon == e.key ? KColors.copper : KColors.text),
                  showCheckmark: false,
                  selected: _icon == e.key,
                  onSelected: (_) => setState(() => _icon = e.key),
                ),
            ]),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Standardgetränk (in der Strichliste vorausgewählt)'),
              value: _default,
              onChanged: widget.isDefault ? null : (v) => setState(() => _default = v ?? false),
            ),
            if (_error != null) Text(_error!, style: const TextStyle(color: KColors.negative)),
          ]),
        ),
        actions: [
          if (widget.existing != null)
            TextButton(
              onPressed: _remove,
              style: TextButton.styleFrom(foregroundColor: KColors.negative),
              child: const Text('Entfernen'),
            ),
          OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Abbrechen')),
          FilledButton(onPressed: _save, child: const Text('Speichern')),
        ],
      );
}
