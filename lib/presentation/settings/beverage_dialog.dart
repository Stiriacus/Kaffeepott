import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../common/l10n.dart';

import '../../core/money.dart';
import '../../domain/entities/beverage.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

Future<void> showBeverageDialog(BuildContext context, {Beverage? existing, bool isDefault = false}) => showDialog<void>(
  context: context,
  builder: (_) => _BeverageDialog(existing: existing, isDefault: isDefault),
);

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
    text: widget.existing == null ? '' : formatCentsPlain(widget.existing!.priceCents),
  );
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
    await repo.save(s.copyWith(defaultBeverageId: id));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = parseCents(_price.text);
    if (name.isEmpty) return setState(() => _error = context.l10n.errNameRequired);
    if (price == null || price < 0) return setState(() => _error = context.l10n.beveragePriceInvalid);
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
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.removeBeverageTitle(widget.existing!.name)),
        content: Text(l.removeBeverageHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KColors.negative),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.remove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(beverageRepoProvider).deactivate(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? context.l10n.newBeverage : context.l10n.editBeverage),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: context.l10n.colName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _price,
              decoration: InputDecoration(
                labelText: context.l10n.beveragePrice,
                suffixText: currencySymbol,
                hintText: context.l10n.beveragePriceExample,
              ),
            ),
            const SizedBox(height: 12),
            Text(context.l10n.beverageIcon, style: TextStyle(fontSize: 15)),
            const SizedBox(height: 6),
            // Alle Icons vollständig sichtbar – kein verstecktes Scrollen.
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 6,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.95,
              children: [
                for (final e in beverageIconChoices.entries)
                  Material(
                    color: _icon == e.key ? KColors.espressoDark : KColors.surfaceAlt,
                    borderRadius: KRadius.controlBorder,
                    child: InkWell(
                      borderRadius: KRadius.controlBorder,
                      onTap: () => setState(() => _icon = e.key),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(e.value, size: 28, color: _icon == e.key ? KColors.brass : KColors.text),
                          const SizedBox(height: 2),
                          Text(
                            iconLabel(context.l10n, e.key),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: _icon == e.key ? Colors.white : KColors.text),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.defaultBeverage),
              value: _default,
              onChanged: widget.isDefault ? null : (v) => setState(() => _default = v ?? false),
            ),
            if (_error != null) Text(_error!, style: const TextStyle(color: KColors.negative)),
          ],
        ),
      ),
    ),
    actions: [
      if (widget.existing != null)
        TextButton(
          onPressed: _remove,
          style: TextButton.styleFrom(foregroundColor: KColors.negative),
          child: Text(context.l10n.remove),
        ),
      OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
      FilledButton(onPressed: _save, child: Text(context.l10n.save)),
    ],
  );
}
