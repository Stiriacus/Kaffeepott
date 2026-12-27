import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/connection.dart';
import 'platform/storage_paths.dart';
import 'presentation/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final paths = await StoragePaths.resolve();
  final db = openDatabaseIn(paths.dataDir);

  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      storagePathsProvider.overrideWithValue(paths),
    ],
    child: const KaffeepottApp(),
  ));
}
