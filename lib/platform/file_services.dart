import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../data/db/database.dart';
import 'storage_paths.dart';

/// Schreibt Exportdateien (CSV) in das Exportverzeichnis (USB-Stick oder
/// lokaler Ordner) und liefert den vollständigen Pfad zurück.
abstract interface class ExportService {
  Future<String> writeText(String fileName, String content);
}

class FileExportService implements ExportService {
  FileExportService(this._paths);
  final StoragePaths _paths;

  @override
  Future<String> writeText(String fileName, String content) async {
    final dir = await _paths.exportDir();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    // BOM, damit Excel Umlaute korrekt erkennt.
    await file.writeAsString('\uFEFF$content', flush: true);
    return file.path;
  }
}

/// Erstellt konsistente Kopien der Datenbank per `VACUUM INTO`.
/// Pro Tag eine Datei, die letzten [keep] Tage bleiben erhalten.
class BackupService {
  BackupService(this._db, this._paths, {this.keep = 14});
  final KaffeepottDatabase _db;
  final StoragePaths _paths;
  final int keep;
  Timer? _debounce;

  /// Nach jeder Änderung aufrufen: sichert gebündelt nach [delay].
  void scheduleBackup({Duration delay = const Duration(minutes: 2)}) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => backupNow());
  }

  Future<String?> backupNow() async {
    try {
      final dir = Directory(p.join((await _paths.exportDir()).path, 'backup'));
      await dir.create(recursive: true);
      final now = DateTime.now();
      String two(int v) => v.toString().padLeft(2, '0');
      final target = p.join(dir.path, 'kaffeepott-${now.year}-${two(now.month)}-${two(now.day)}.db');
      final tmp = '$target.tmp';
      final tmpFile = File(tmp);
      if (tmpFile.existsSync()) tmpFile.deleteSync();
      await _db.customStatement('VACUUM INTO ?', [tmp]);
      await tmpFile.rename(target);
      _prune(dir);
      return target;
    } catch (_) {
      return null;
    }
  }

  void _prune(Directory dir) {
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => p.basename(f.path).startsWith('kaffeepott-') && f.path.endsWith('.db'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    for (final f in files.skip(keep)) {
      f.deleteSync();
    }
  }

  void dispose() => _debounce?.cancel();
}
