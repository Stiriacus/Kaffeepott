import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/common/ui_scale.dart';
import 'presentation/providers.dart';
import 'presentation/shell/app_shell.dart';
import 'presentation/theme.dart';

class KaffeepottApp extends ConsumerWidget {
  const KaffeepottApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = ref.watch(settingsProvider.select((s) => s.value?.uiScalePercent ?? 100));
    return MaterialApp(
      title: 'Kaffeepott',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scrollBehavior: const KioskScrollBehavior(),
      locale: const Locale('de', 'DE'),
      supportedLocales: const [Locale('de', 'DE')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => UiScale(userFactor: percent / 100, child: child!),
      home: const AppShell(),
    );
  }
}
