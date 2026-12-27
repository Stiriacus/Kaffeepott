import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import 'database.dart';

/// Öffnet die Datenbank als einzelne Datei `kaffeepott.db` in [directory].
KaffeepottDatabase openDatabaseIn(Directory directory) {
  directory.createSync(recursive: true);
  final file = File(p.join(directory.path, 'kaffeepott.db'));
  return KaffeepottDatabase(NativeDatabase.createInBackground(file));
}

/// In-Memory-Datenbank für Tests.
KaffeepottDatabase openInMemoryDatabase() =>
    KaffeepottDatabase(DatabaseConnection(NativeDatabase.memory()));
