import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:tunnel_deck_app/app/app_scope.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/runtime/cloudflared_runtime.dart';
import 'package:tunnel_deck_app/core/tunnel/tunnel_manager.dart';
import 'package:tunnel_deck_app/design/theme/app_theme.dart';
import 'package:tunnel_deck_app/design/theme/appearance_controller.dart';
import 'package:tunnel_deck_app/l10n/app_localizations.dart';

import 'fakes.dart';

/// Everything a widget test needs, wired against fakes and a temp profile.
class Harness {
  Harness._({
    required this.env,
    required this.manager,
    required this.appearance,
    required this.autostart,
    required this.installer,
    required this.shell,
    required this.window,
    required this.tray,
    required this.singleInstance,
  });

  final TestEnv env;
  final TunnelManager manager;
  final AppearanceController appearance;
  final FakeAutostartService autostart;
  final FakeInstallerService installer;
  final FakeShellService shell;
  final FakeWindowService window;
  final FakeTrayService tray;
  final FakeSingleInstanceService singleInstance;

  AppScope scope(Widget child) => AppScope(
    manager: manager,
    appearance: appearance,
    paths: env.paths,
    store: env.store,
    logger: env.logger,
    runtime: CloudflaredRuntime(env.paths, env.gateway),
    gateway: env.gateway,
    autostart: autostart,
    installer: installer,
    shell: shell,
    window: window,
    tray: tray,
    singleInstance: singleInstance,
    trayIconPath: 'assets/app_icon.ico',
    currentExe: 'C:/build/tunnel_deck_app.exe',
    child: child,
  );

  static Future<Harness> create({bool cloudflared = true, bool loggedIn = true}) async {
    final env = await TestEnv.create(
      gateway: FakeProcessGateway(
        responder: (command) => command.last == '--version' ? const CliResult(0, 'cloudflared version 2026.1.1') : const CliResult(0, ''),
      ),
    );
    if (cloudflared) env.writeCloudflared();
    if (loggedIn) env.writeCert();
    final manager = TunnelManager(
      paths: env.paths,
      store: env.store,
      gateway: env.gateway,
      runtime: CloudflaredRuntime(env.paths, env.gateway),
      logger: env.logger,
      settings: const AppSettings(),
      pollingEnabled: false,
    );
    await manager.initialize();
    return Harness._(
      env: env,
      manager: manager,
      appearance: AppearanceController(store: env.store, initial: const AppSettings()),
      autostart: FakeAutostartService(),
      installer: FakeInstallerService(),
      shell: FakeShellService(),
      window: FakeWindowService(),
      tray: FakeTrayService(),
      singleInstance: FakeSingleInstanceService(),
    );
  }

  Future<void> dispose() async {
    manager.dispose();
    await env.dispose();
  }

  /// Pumps [child] inside the real theme + localization stack.
  Future<void> pump(WidgetTester tester, Widget child, {Size size = const Size(1280, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      scope(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          builder: (context, inner) => FTheme(
            data: AppTheme.light(),
            child: FToaster(child: FTooltipGroup(child: inner ?? const SizedBox.shrink())),
          ),
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}
