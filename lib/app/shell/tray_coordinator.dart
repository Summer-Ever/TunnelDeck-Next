import 'dart:async';

import '../../core/system/system_services.dart';
import '../../core/tunnel/tunnel_manager.dart';
import '../../l10n/app_localizations.dart';

/// Keeps the system tray menu/tooltip in sync with [TunnelManager].
///
/// The menu rebuilds only when the tunnel signature changes (ids + running
/// state) to avoid churning native menus on every poll tick.
class TrayCoordinator {
  TrayCoordinator({
    required this.manager,
    required this.tray,
    required this.l10n,
    required this.onReadAutostart,
    required this.onShowWindow,
    required this.onQuit,
    required this.onToggleAutostart,
    required this.onError,
  });

  final TunnelManager manager;
  final TrayService tray;
  final AppLocalizations Function() l10n;
  final Future<bool> Function() onReadAutostart;
  final void Function() onShowWindow;
  final void Function() onQuit;
  final Future<void> Function() onToggleAutostart;
  final void Function(Object error) onError;

  String _signature = '';
  bool _rebuilding = false;
  bool _pending = false;
  bool _autostart = false;

  Future<void> start() async {
    _autostart = await _readAutostart();
    await tray.initialize(
      tooltip: _tooltip(),
      menu: _menu(),
      onShowWindow: onShowWindow,
      onMenuSelected: _onMenuSelected,
    );
    manager.addListener(_onManagerChanged);
    _signature = _computeSignature();
  }

  Future<bool> _readAutostart() async {
    try {
      return await onReadAutostart();
    } catch (_) {
      return false;
    }
  }

  void _onManagerChanged() {
    final next = _computeSignature();
    if (next == _signature) return;
    _signature = next;
    unawaited(_rebuild());
  }

  String _computeSignature() {
    final buffer = StringBuffer();
    for (final tunnel in manager.tunnels) {
      buffer
        ..write(tunnel.id)
        ..write(tunnel.running ? '1' : '0')
        ..write('|');
    }
    buffer.write(_autostart ? 'A' : 'n');
    return buffer.toString();
  }

  Future<void> _rebuild() async {
    if (_rebuilding) {
      _pending = true;
      return;
    }
    _rebuilding = true;
    try {
      _autostart = await _readAutostart();
      await tray.update(tooltip: _tooltip(), menu: _menu(), onMenuSelected: _onMenuSelected);
    } finally {
      _rebuilding = false;
      if (_pending) {
        _pending = false;
        unawaited(_rebuild());
      }
    }
  }

  String _tooltip() => l10n().trayTooltip(manager.runningCount, manager.totalCount);

  List<TrayMenuItem> _menu() {
    final texts = l10n();
    return [
      TrayMenuItem.item(key: 'show', label: texts.trayOpenPanel),
      const TrayMenuItem.separator(),
      if (manager.tunnels.isEmpty)
        TrayMenuItem.item(key: 'none', label: texts.trayNoTunnels, enabled: false)
      else
        for (final tunnel in manager.tunnels)
          TrayMenuItem.item(
            key: 'toggle:${tunnel.id}',
            label: '${tunnel.running ? '●' : '○'} ${tunnel.name}',
          ),
      const TrayMenuItem.separator(),
      TrayMenuItem.item(key: 'autostart', label: texts.trayToggleAutostart, checked: _autostart),
      TrayMenuItem.item(key: 'quit', label: texts.trayQuit),
    ];
  }

  Future<void> _onMenuSelected(String key) async {
    if (key == 'show') {
      onShowWindow();
      return;
    }
    if (key == 'quit') {
      onQuit();
      return;
    }
    if (key == 'autostart') {
      try {
        await onToggleAutostart();
        _autostart = await _readAutostart();
        _signature = _computeSignature();
        await tray.update(tooltip: _tooltip(), menu: _menu(), onMenuSelected: _onMenuSelected);
      } catch (e) {
        onError(e);
      }
      return;
    }
    if (key.startsWith('toggle:')) {
      try {
        await manager.toggle(key.substring('toggle:'.length));
      } catch (e) {
        onError(e);
      }
    }
  }

  Future<void> dispose() async {
    manager.removeListener(_onManagerChanged);
  }
}
