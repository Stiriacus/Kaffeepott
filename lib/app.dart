import 'package:material_ui/material_ui.dart';

import 'presentation/shell/app_shell.dart';
import 'presentation/theme.dart';

class KaffeepottApp extends StatelessWidget {
  const KaffeepottApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Kaffeepott',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('de', 'DE'),
        supportedLocales: const [Locale('de', 'DE')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AppShell(),
      );
}
