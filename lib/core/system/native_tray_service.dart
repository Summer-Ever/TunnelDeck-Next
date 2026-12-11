import 'dart:async';

import 'package:nativeapi/nativeapi.dart' as na;
import 'package:tray_manager/tray_manager.dart' as tray;

import '../storage/app_logger.dart';
import 'system_services.dart';

/// [TrayService] backed by `tray_manager`'s native API.
///
/// The legacy `trayManager` singleton is intentionally avoided so this layer
/// can be unit-tested with a fake; all native work lives here.
class NativeTrayService implements TrayService {
  NativeTrayService(this.logger, {required this.iconPath});

  final AppLogger logger;
  final String iconPath;

  na.TrayIcon? _trayIcon;
  na.Menu? _menu;
  final List<na.ListenerId> _listeners = [];

  @override
  Future<void> initialize({
    required String tooltip,
    required List<TrayMenuItem> menu,
    required void Function() onShowWindow,
    required void Function(String key) onMenuSelected,
  }) async {
    final icon = na.TrayIcon.create();
    if (icon == null) {
      logger.warn('tray', '创建托盘图标失败');
      return;
    }
    _trayIcon = icon;
    final asset = tray.ImageAsset.fromAsset(iconPath) ?? na.Image.fromFile(iconPath);
    if (asset != null) {
      icon.icon = asset;
    }
    icon.setTooltip(tooltip);
    icon.setContextMenuTrigger(na.ContextMenuTrigger.rightClicked);
    _listeners.add(
      icon.addListener((event) {
        if (event is na.TrayIconClickedEvent) {
          onShowWindow();
        }
      }),
    );
    await update(tooltip: tooltip, menu: menu, onMenuSelected: onMenuSelected);
    icon.setVisible(true);
  }

  @override
  Future<void> update({
    required String tooltip,
    required List<TrayMenuItem> menu,
    void Function(String key)? onMenuSelected,
  }) async {
    final icon = _trayIcon;
    if (icon == null) return;
    icon.setTooltip(tooltip);
    final nativeMenu = na.Menu.create();
    if (nativeMenu == null) return;
    for (final item in menu) {
      if (item.isSeparator) {
        nativeMenu.addSeparator();
        continue;
      }
      final type = item.checked || !item.enabled ? na.MenuItemType.checkbox : na.MenuItemType.normal;
      final menuItem = na.MenuItem.createWithLabelAndType(item.label, type);
      if (menuItem == null) continue;
      menuItem.isEnabled = item.enabled;
      if (type == na.MenuItemType.checkbox) {
        menuItem.state = item.checked ? na.MenuItemState.checked : na.MenuItemState.unchecked;
      }
      final key = item.key;
      menuItem.addListener((event) {
        if (event is na.MenuItemClickedEvent) onMenuSelected?.call(key);
      });
      nativeMenu.addItem(menuItem);
    }
    icon.setContextMenu(nativeMenu);
    _menu = nativeMenu;
  }

  @override
  Future<void> destroy() async {
    final icon = _trayIcon;
    _trayIcon = null;
    if (icon == null) return;
    for (final id in _listeners) {
      icon.removeListener(id);
    }
    _listeners.clear();
    icon.setVisible(false);
    icon.dispose();
    _menu?.dispose();
    _menu = null;
  }
}

/// Tray icon asset path.
///
/// Windows must use the 32px PNG: tray_manager decodes through GDI+
/// `Bitmap::FromFile`, which fails on our PNG-compressed 7-entry ICO
/// (OutOfMemory) and falls back to the generic application icon.
String? trayIconAsset() {
  return 'assets/app_icon_32.png';
}
