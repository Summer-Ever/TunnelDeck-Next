import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeMode;

import '../core/models/app_settings.dart';
import '../design/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'app_scope.dart';
import 'shell/app_shell.dart';

/// Root widget: a Material shell that mounts the Forui theme and the app shell.
///
/// Material is used only as the routing/overlay host; every visible widget is
/// Forui. The [AppearanceController] drives theme mode and text scaling.
class TunnelDeckApp extends StatelessWidget {
  const TunnelDeckApp({super.key, required this.scope, this.uninstallOnStart = false});

  final AppScope scope;

  /// When launched with `--uninstall`, the shell opens the uninstall flow once
  /// the first frame is rendered.
  final bool uninstallOnStart;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      manager: scope.manager,
      appearance: scope.appearance,
      paths: scope.paths,
      store: scope.store,
      logger: scope.logger,
      runtime: scope.runtime,
      gateway: scope.gateway,
      autostart: scope.autostart,
      installer: scope.installer,
      shell: scope.shell,
      window: scope.window,
      tray: scope.tray,
      singleInstance: scope.singleInstance,
      trayIconPath: scope.trayIconPath,
      currentExe: scope.currentExe,
      child: ListenableBuilder(
        listenable: scope.appearance,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TunnelDeck',
          theme: AppTheme.materialShell(
            dark: false,
            uiScale: scope.appearance.uiScale,
            density: scope.appearance.density,
          ),
          darkTheme: AppTheme.materialShell(
            dark: true,
            uiScale: scope.appearance.uiScale,
            density: scope.appearance.density,
          ),
          themeMode: switch (scope.appearance.themeMode) {
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
            AppThemeMode.system => ThemeMode.system,
          },
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          builder: (context, child) {
            final dark = scope.appearance.isDark(context);
            final scaler = scope.appearance.textScaler(context);
            return FTheme(
              data: dark ? AppTheme.dark() : AppTheme.light(),
              child: MediaQuery.withClampedTextScaling(
                minScaleFactor: 0.8,
                maxScaleFactor: 2.0,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: scaler),
                  child: FToaster(child: FTooltipGroup(child: child ?? const SizedBox.shrink())),
                ),
              ),
            );
          },
          home: AppShell(uninstallOnStart: uninstallOnStart),
        ),
      ),
    );
  }
}
