import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/common/l10n.dart';
import 'presentation/common/ui_scale.dart';
import 'presentation/providers.dart';
import 'presentation/shell/app_shell.dart';
import 'presentation/theme.dart';

class KaffeepottApp extends ConsumerWidget {
  const KaffeepottApp({super.key, this.theme});

  /// Nur für Tests: ersetzt das App-Theme.
  final ThemeData? theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = ref.watch(settingsProvider.select((s) => s.value?.uiScalePercent ?? 100));
    final language = ref.watch(settingsProvider.select((s) => s.value?.localeCode ?? ''));
    final locale = resolveLocale(language, WidgetsBinding.instance.platformDispatcher.locale);
    // Geld- und Zahlenformat (formatCents, parseCents) folgen der App-Sprache.
    Intl.defaultLocale = locale.languageCode;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: theme ?? buildTheme(),
      scrollBehavior: const KioskScrollBehavior(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => UiScale(userFactor: percent / 100, child: child!),
      home: const AppShell(),
    );
  }
}
