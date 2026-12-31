import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/file_services.dart';
import '../common/l10n.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

Future<void> showRestoreDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _RestoreDialog());

/// Liste der gefundenen Sicherungen; Antippen stellt nach Rückfrage wieder her.
class _RestoreDialog extends ConsumerStatefulWidget {
  const _RestoreDialog();

  @override
  ConsumerState<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends ConsumerState<_RestoreDialog> {
  late final Future<(List<BackupFile>, String)> _files = _load();
  bool _busy = false;

  Future<(List<BackupFile>, String)> _load() async {
    final service = ref.read(backupServiceProvider);
    return (await service.listBackups(), (await service.backupDir()).path);
  }

  Future<void> _restore(BackupFile file) async {
    final l = context.l10n;
    final service = ref.read(backupServiceProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.restoreConfirmTitle),
        content: SizedBox(width: 420, child: Text(l.restoreConfirmHint(formatDateTime(context, file.modified)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KColors.negative),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.restore),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    String message;
    try {
      await service.restore(file.path);
      message = l.restoreDone;
    } on RestoreException catch (e) {
      message = restoreErrorText(l, e.error);
    }
    if (!mounted) return;
    showMessage(context, message);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.restoreBackup),
      content: SizedBox(
        width: 520,
        child: FutureBuilder(
          future: _files,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(l.errorGeneric('${snapshot.error}'));
            if (_busy || !snapshot.hasData) {
              return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
            }
            final (files, path) = snapshot.data!;
            if (files.isEmpty) return Text(l.restoreEmpty(path), style: const TextStyle(color: KColors.muted));
            return SingleChildScrollView(
              child: Column(
                children: [
                  for (final f in files)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(f.isSafetyCopy ? Icons.history : Icons.backup_outlined, color: KColors.brass),
                      title: Text(formatDateTime(context, f.modified)),
                      subtitle: Text(f.isSafetyCopy ? l.restoreSafetyCopy : f.name),
                      onTap: () => _restore(f),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.close))],
    );
  }
}
