import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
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

/// Ergebnis der letzten Sicherung.
class BackupStatus {
  const BackupStatus({this.lastSuccess, this.failed = false});
  final DateTime? lastSuccess;

  /// Der jüngste Versuch ist fehlgeschlagen.
  final bool failed;
}

/// Eine wiederherstellbare Sicherungsdatei.
class BackupFile {
  const BackupFile({required this.path, required this.modified, required this.isSafetyCopy});
  final String path;
  final DateTime modified;

  /// Automatische Kopie, die vor einer Wiederherstellung angelegt wurde.
  final bool isSafetyCopy;
  String get name => p.basename(path);
}

enum RestoreError { invalidFile, newerVersion, safetyCopyFailed, failed }

class RestoreException implements Exception {
  const RestoreException(this.error);
  final RestoreError error;
  @override
  String toString() => 'RestoreException(${error.name})';
}

/// Erstellt konsistente Kopien der Datenbank per `VACUUM INTO`.
/// Pro Tag eine Datei, die letzten [keep] Tage bleiben erhalten.
class BackupService {
  BackupService(this._db, this._paths, {this.keep = 14});
  final KaffeepottDatabase _db;
  final StoragePaths _paths;
  final int keep;
  Timer? _debounce;

  static const _dailyPrefix = 'kaffeepott-';
  static const _safetyPrefix = 'vor-wiederherstellung-';
  static const _keepSafety = 5;

  final _status = StreamController<BackupStatus>.broadcast();
  BackupStatus? _current;

  /// Sicherungen und Wiederherstellungen laufen strikt nacheinander.
  Future<void> _queue = Future.value();
  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Letzter Stand und alle Änderungen. Beim Start zählt die jüngste Datei.
  Stream<BackupStatus> watchStatus() => Stream.multi((c) {
    // Erst abonnieren, dann laden: So geht kein Ergebnis dazwischen verloren.
    final sub = _status.stream.listen(c.add, onDone: c.close);
    c.onCancel = sub.cancel;
    if (_current != null) {
      c.add(_current!);
      return;
    }
    listBackups().then((files) {
      if (_current != null || c.isClosed) return;
      final daily = files.where((f) => !f.isSafetyCopy);
      c.add(_current = BackupStatus(lastSuccess: daily.isEmpty ? null : daily.first.modified));
    });
  });

  void _setStatus(BackupStatus s) {
    _current = s;
    if (!_status.isClosed) _status.add(s);
  }

  /// Nach jeder Änderung aufrufen: sichert gebündelt nach [delay].
  void scheduleBackup({Duration delay = const Duration(minutes: 2)}) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => backupNow());
  }

  Future<Directory> backupDir() async => Directory(p.join((await _paths.exportDir()).path, 'backup'));

  Future<String?> backupNow() => _serial(() async {
    try {
      final now = DateTime.now();
      final path = await _write('$_dailyPrefix${_date(now)}.db');
      _setStatus(BackupStatus(lastSuccess: now));
      return path;
    } catch (_) {
      _setStatus(BackupStatus(lastSuccess: _current?.lastSuccess, failed: true));
      return null;
    }
  });

  Future<String> _write(String name) async {
    final dir = await backupDir();
    await dir.create(recursive: true);
    final target = p.join(dir.path, name);
    final tmpFile = File('$target.tmp');
    if (tmpFile.existsSync()) tmpFile.deleteSync();
    await _db.customStatement('VACUUM INTO ?', [tmpFile.path]);
    await tmpFile.rename(target);
    _prune(dir, _dailyPrefix, keep);
    _prune(dir, _safetyPrefix, _keepSafety);
    return target;
  }

  /// Alle Sicherungen (Export-Ziel und lokaler Ordner), neueste zuerst.
  Future<List<BackupFile>> listBackups() async {
    final result = <String, BackupFile>{};
    for (final path in {(await backupDir()).path, p.join(_paths.dataDir.path, 'export', 'backup')}) {
      final dir = Directory(path);
      try {
        if (!dir.existsSync()) continue;
        for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.db'))) {
          result[f.path] = BackupFile(
            path: f.path,
            modified: f.lastModifiedSync(),
            isSafetyCopy: p.basename(f.path).startsWith(_safetyPrefix),
          );
        }
      } on FileSystemException {
        continue; // z. B. Stick gerade abgezogen
      }
    }
    return result.values.toList()..sort((a, b) => b.modified.compareTo(a.modified));
  }

  /// Ersetzt alle Daten durch die Sicherung [path]. Vorher wird der aktuelle
  /// Stand gesichert. Die Übernahme läuft in einer Transaktion: Sie klappt
  /// ganz oder gar nicht. Die aktuelle Admin-PIN bleibt erhalten.
  Future<void> restore(String path) => _serial(() async {
    final work = Directory(p.join(_paths.dataDir.path, '.kaffeepott-restore'));
    try {
      if (work.existsSync()) work.deleteSync(recursive: true);
      work.createSync(recursive: true);
      final copy = await File(path).copy(p.join(work.path, 'restore.db'));
      await _validate(copy.path);
      // Einmal öffnen: hebt ältere Sicherungen auf das aktuelle Schema.
      final old = KaffeepottDatabase(NativeDatabase.createInBackground(copy));
      try {
        await old.customSelect('SELECT 1').get();
      } finally {
        await old.close();
      }
      try {
        await _write('$_safetyPrefix${_date(DateTime.now(), withTime: true)}.db');
      } catch (_) {
        throw const RestoreException(RestoreError.safetyCopyFailed);
      }
      await _takeOver(copy.path);
    } on RestoreException {
      rethrow;
    } catch (_) {
      throw const RestoreException(RestoreError.failed);
    } finally {
      try {
        if (work.existsSync()) work.deleteSync(recursive: true);
      } on FileSystemException {
        // Reste stören nicht, sie werden beim nächsten Mal entfernt.
      }
    }
  });

  Future<void> _validate(String path) async {
    try {
      await _db.customStatement('ATTACH DATABASE ? AS restore', [path]);
    } catch (_) {
      throw const RestoreException(RestoreError.invalidFile); // keine SQLite-Datei
    }
    try {
      final int version;
      final bool ok;
      try {
        version = (await _db.customSelect('PRAGMA restore.user_version').getSingle()).data.values.first as int;
        final check = await _db.customSelect('PRAGMA restore.integrity_check').get();
        final tables = await _db
            .customSelect(
              "SELECT COUNT(*) AS n FROM restore.sqlite_master WHERE type = 'table' "
              "AND name IN ('members', 'beverages', 'ledger_entries', 'expenses', 'settings')",
            )
            .getSingle();
        ok = check.first.data.values.first == 'ok' && tables.read<int>('n') == 5;
      } catch (_) {
        throw const RestoreException(RestoreError.invalidFile);
      }
      if (version > _db.schemaVersion) throw const RestoreException(RestoreError.newerVersion);
      if (!ok || version < 1) throw const RestoreException(RestoreError.invalidFile);
    } finally {
      await _db.customStatement('DETACH DATABASE restore');
    }
  }

  Future<void> _takeOver(String path) async {
    await _db.customStatement('ATTACH DATABASE ? AS restore', [path]);
    // Fremdschlüssel lassen sich nur außerhalb einer Transaktion umschalten.
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        final pin = await _db.customSelect("SELECT value FROM main.settings WHERE key = 'adminPin'").getSingleOrNull();
        for (final table in _db.allTables) {
          final name = table.actualTableName;
          final columns = table.$columns.map((c) => '"${c.name}"').join(', ');
          await _db.customStatement('DELETE FROM main."$name"');
          await _db.customStatement('INSERT INTO main."$name" ($columns) SELECT $columns FROM restore."$name"');
        }
        await _db.customStatement("INSERT OR REPLACE INTO main.settings (key, value) VALUES ('adminPin', ?)", [
          pin?.readNullable<String>('value'),
        ]);
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
      await _db.customStatement('DETACH DATABASE restore');
    }
    _db.markTablesUpdated(_db.allTables);
  }

  static String _date(DateTime t, {bool withTime = false}) {
    String two(int v) => v.toString().padLeft(2, '0');
    final day = '${t.year}-${two(t.month)}-${two(t.day)}';
    return withTime ? '$day-${two(t.hour)}${two(t.minute)}${two(t.second)}' : day;
  }

  void _prune(Directory dir, String prefix, int keep) {
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => p.basename(f.path).startsWith(prefix) && f.path.endsWith('.db'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    for (final f in files.skip(keep)) {
      f.deleteSync();
    }
  }

  void dispose() {
    _debounce?.cancel();
    _status.close();
  }
}
