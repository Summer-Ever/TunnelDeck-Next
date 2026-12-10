import 'dart:io';

import 'package:flutter/widgets.dart';


import 'app/app.dart';
import 'app/app_scope.dart';
import 'core/process/system_process_gateway.dart';
import 'core/runtime/cloudflared_runtime.dart';
import 'core/storage/app_logger.dart';
import 'core/storage/paths.dart';
import 'core/storage/settings_store.dart';
import 'core/system/native_tray_service.dart';
import 'core/system/native_window_service.dart';
import 'core/system/tcp_single_instance_service.dart';
import 'core/system/windows_autostart_service.dart';
import 'core/system/windows_installer_service.dart';
import 'core/system/windows_shell_service.dart';
import 'core/tunnel/tunnel_manager.dart';
import 'design/theme/appearance_controller.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  final minimized = args.contains('--minimized');
  final uninstall = args.contains('--uninstall');

  final paths = AppPaths.resolve();
  await paths.ensureDirectories();

  final logger = AppLogger(paths.appLogFile);
  logger.info('app', '启动：minimized=$minimized uninstall=$uninstall');

  final store = SettingsStore(paths.settingsFile, paths.metaFile, logger);
  final settings = store.loadSettings();

  final gateway = const SystemProcessGateway();
  final runtime = CloudflaredRuntime(paths, gateway);

  final window = NativeWindowService(logger);
  final singleInstance = TcpSingleInstanceService(logger);

  final primary = await singleInstance.acquire(onShow: () => window.showAndFocus());
  if (!primary) {
    logger.info('app', '已有实例在运行，本实例退出');
    exit(0);
  }

  await window.initialize(startHidden: minimized && !uninstall);

  final manager = TunnelManager(
    paths: paths,
    store: store,
    gateway: gateway,
    runtime: runtime,
    logger: logger,
    settings: settings,
  );
  final appearance = AppearanceController(store: store, initial: settings);

  final autostart = WindowsAutostartService(gateway, logger);
  final installer = WindowsInstallerService(
    gateway: gateway,
    logger: logger,
    installDir: paths.installDir,
    startMenuShortcut: paths.startMenuShortcut,
    uninstallKey: r'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TunnelDeck',
  );
  final shell = WindowsShellService(gateway, logger);
  final tray = NativeTrayService(logger, iconPath: trayIconAsset() ?? 'assets/app_icon.ico');

  await manager.initialize();

  runApp(
    TunnelDeckApp(
      scope: AppScope(
        manager: manager,
        appearance: appearance,
        paths: paths,
        store: store,
        logger: logger,
        runtime: runtime,
        gateway: gateway,
        autostart: autostart,
        installer: installer,
        shell: shell,
        window: window,
        tray: tray,
        singleInstance: singleInstance,
        trayIconPath: trayIconAsset() ?? 'assets/app_icon.ico',
        currentExe: Platform.resolvedExecutable,
        child: const SizedBox.shrink(),
      ),
      uninstallOnStart: uninstall,
    ),
  );
}
