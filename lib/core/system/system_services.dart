import 'dart:async';

/// Autostart (HKCU Run) abstraction. All methods are safe to call from tests.
abstract class AutostartService {
  Future<bool> isEnabled();

  /// Enables autostart pointing at [executable] with `--minimized`.
  Future<void> enable(String executable);

  Future<void> disable();

  /// Rewrites the autostart entry to [executable] when already enabled.
  Future<void> rewriteIfEnabled(String executable);
}

/// Installer / uninstaller abstraction (copy files, shortcuts, registry).
abstract class InstallerService {
  Future<bool> isInstalled();

  /// Copies the current build into the install directory and registers it.
  Future<void> install({required String runningExe, required String autostartExe});

  /// Removes shortcuts/registry entries, stops tunnels via [stopTunnels],
  /// optionally purges data, and schedules self-deletion.
  Future<void> uninstall({
    required String runningExe,
    required Future<void> Function() stopTunnels,
    required bool purgeData,
    required String dataDir,
    required String installDir,
    required String startMenuShortcut,
    required String uninstallScript,
  });
}

/// Single-instance guard over a loopback TCP port.
abstract class SingleInstanceService {
  /// Returns true when this process is the primary instance. When another
  /// instance owns the port, [onShow] is signalled via the peer and false is
  /// returned.
  Future<bool> acquire({required void Function() onShow});

  Future<void> release();
}

/// Opens directories / URLs via the OS shell.
abstract class ShellService {
  Future<void> openDirectory(String path);
}

/// Tray icon surface; implemented natively and by a no-op test double.
abstract class TrayService {
  Future<void> initialize({
    required String tooltip,
    required List<TrayMenuItem> menu,
    required void Function() onShowWindow,
    required void Function(String key) onMenuSelected,
  });

  Future<void> update({
    required String tooltip,
    required List<TrayMenuItem> menu,
    void Function(String key)? onMenuSelected,
  });

  Future<void> destroy();
}

/// One tray menu entry. [key] is dispatched back through `onMenuSelected`.
class TrayMenuItem {
  const TrayMenuItem.item({required this.key, required this.label, this.checked = false, this.enabled = true})
    : isSeparator = false;

  const TrayMenuItem.separator() : key = '', label = '', checked = false, enabled = true, isSeparator = true;

  final String key;
  final String label;
  final bool checked;
  final bool enabled;
  final bool isSeparator;
}

/// Window controller abstraction (minimize/maximize/close/hide/show).
abstract class WindowService {
  Future<void> initialize({required bool startHidden});

  Future<void> showAndFocus();

  Future<void> hide();

  Future<void> minimize();

  Future<void> toggleMaximize();

  Future<bool> isMaximized();

  /// Applies a minimum window size derived from the UI scale.
  Future<void> setMinimumSize(double width, double height);

  /// Requests window close; the close listener decides what happens.
  Future<void> close();

  Future<void> destroy();

  /// Registers a callback for the native close request.
  void setCloseHandler(FutureOr<void> Function() handler);
}
