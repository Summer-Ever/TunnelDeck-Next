import 'package:flutter/widgets.dart';

import '../core/process/process_gateway.dart';
import '../core/runtime/cloudflared_runtime.dart';
import '../core/storage/app_logger.dart';
import '../core/storage/paths.dart';
import '../core/storage/settings_store.dart';
import '../core/system/system_services.dart';
import '../core/tunnel/tunnel_manager.dart';
import '../design/theme/appearance_controller.dart';

/// Dependency container shared across the widget tree.
///
/// Holds the manager (tunnel lifecycle), appearance controller and the system
/// integration services. Everything here is injectable so widget tests can run
/// without touching the real OS.
class AppScope extends InheritedNotifier<TunnelManager> {
  const AppScope({
    super.key,
    required TunnelManager manager,
    required this.appearance,
    required this.paths,
    required this.store,
    required this.logger,
    required this.runtime,
    required this.gateway,
    required this.autostart,
    required this.installer,
    required this.shell,
    required this.window,
    required this.tray,
    required this.singleInstance,
    required this.trayIconPath,
    required this.currentExe,
    required super.child,
  }) : super(notifier: manager);

  final AppearanceController appearance;
  final AppPaths paths;
  final SettingsStore store;
  final AppLogger logger;
  final CloudflaredRuntime runtime;
  final ProcessGateway gateway;
  final AutostartService autostart;
  final InstallerService installer;
  final ShellService shell;
  final WindowService window;
  final TrayService tray;
  final SingleInstanceService singleInstance;
  final String trayIconPath;
  final String currentExe;

  TunnelManager get manager => notifier!;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  /// Reads [AppScope] without subscribing to manager notifications.
  static AppScope read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      appearance != oldWidget.appearance || currentExe != oldWidget.currentExe || super.updateShouldNotify(oldWidget);
}
