import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ermittelt plattformabhängig, wo Datenbank, Backups und Exporte liegen.
///
/// Reihenfolge für das Datenverzeichnis:
/// 1. Umgebungsvariable `KAFFEEPOTT_DATA_DIR`
/// 2. Linux: `/wfs/kaffeepott` (ThinClient – persistent, überlebt Neustarts),
///    sofern `/wfs` beschreibbar ist
/// 3. Standard-App-Ordner der Plattform (Android, Windows, macOS, Linux)
class StoragePaths {
  StoragePaths({required this.dataDir, required this.isThinClient});

  final Directory dataDir;
  final bool isThinClient;

  static Future<StoragePaths> resolve() async {
    final env = Platform.environment['KAFFEEPOTT_DATA_DIR'];
    if (env != null && env.isNotEmpty) {
      return StoragePaths(dataDir: Directory(env), isThinClient: false);
    }
    if (Platform.isLinux && _writable('/wfs')) {
      return StoragePaths(dataDir: Directory('/wfs/kaffeepott'), isThinClient: true);
    }
    final support = await getApplicationSupportDirectory();
    return StoragePaths(dataDir: Directory(support.path), isThinClient: false);
  }

  /// Ziel für Backups und CSV-Exporte: bevorzugt ein eingesteckter
  /// USB-Stick, sonst ein Unterordner des Datenverzeichnisses.
  Future<Directory> exportDir() async {
    final env = Platform.environment['KAFFEEPOTT_EXPORT_DIR'];
    if (env != null && env.isNotEmpty) return Directory(env);
    final usb = removableMediaDir();
    if (usb != null) return Directory(p.join(usb.path, 'kaffeepott'));
    if (Platform.isAndroid || Platform.isLinux) {
      return Directory(p.join(dataDir.path, 'export'));
    }
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'Kaffeepott'));
  }

  /// Sucht einen gemounteten Wechseldatenträger (ThinClient: /userhome/media,
  /// Standard-Linux: `/media/<user>`, `/run/media/<user>`).
  Directory? removableMediaDir() {
    if (!Platform.isLinux) return null;
    for (final root in ['/userhome/media', '/media', '/run/media']) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      final candidates = <Directory>[];
      try {
        for (final e in dir.listSync()) {
          if (e is! Directory) continue;
          candidates.add(e);
          // /media/<user>/<label>
          try {
            candidates.addAll(e.listSync().whereType<Directory>());
          } on FileSystemException {
            // ignorieren
          }
        }
      } on FileSystemException {
        continue;
      }
      for (final c in candidates) {
        if (_isMountPoint(c.path) && _writable(c.path)) return c;
      }
    }
    return null;
  }

  static bool _isMountPoint(String path) {
    try {
      final mounts = File('/proc/mounts').readAsLinesSync();
      return mounts.any((l) {
        final parts = l.split(' ');
        return parts.length > 1 && parts[1].replaceAll(r'\040', ' ') == path;
      });
    } on FileSystemException {
      return false;
    }
  }

  static bool _writable(String path) {
    final dir = Directory(path);
    if (!dir.existsSync()) return false;
    try {
      final probe = File(p.join(path, '.kaffeepott_probe'));
      probe.writeAsStringSync('ok');
      probe.deleteSync();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
