import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:window_manager/window_manager.dart' show DragToMoveArea, MaximizeButtonArea;

import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../app_scope.dart';
import '../dialogs/simple_dialogs.dart';
import '../pages/settings_page.dart';
import '../pages/tunnels_page.dart';
import '../ui/feedback.dart';
import 'tray_coordinator.dart';

/// The single app shell: custom title bar + sidebar navigation + page body.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.uninstallOnStart = false});

  /// Launched via `--uninstall`: open settings and run the uninstall flow after
  /// the first frame.
  final bool uninstallOnStart;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _page = 0;
  TrayCoordinator? _tray;
  bool _uninstallHandled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scope = AppScope.read(context);
      scope.window.setCloseHandler(_handleClose);
      unawaited(_startTray());
      if (widget.uninstallOnStart && !_uninstallHandled) {
        _uninstallHandled = true;
        setState(() => _page = 1);
        unawaited(_runUninstallFlow());
      }
    });
  }

  @override
  void dispose() {
    unawaited(_tray?.dispose());
    super.dispose();
  }

  Future<void> _startTray() async {
    final scope = AppScope.read(context);
    final coordinator = TrayCoordinator(
      manager: scope.manager,
      tray: scope.tray,
      l10n: () => AppLocalizations.of(context),
      onReadAutostart: scope.autostart.isEnabled,
      onShowWindow: () => unawaited(scope.window.showAndFocus()),
      onQuit: () => unawaited(_quitFromTray()),
      onToggleAutostart: _toggleAutostartFromTray,
      onError: (error) {
        if (mounted) showToast(context, localizeError(context, error), error: true);
      },
    );
    _tray = coordinator;
    try {
      await coordinator.start();
    } catch (_) {
      // A missing tray icon must never take the app down.
    }
  }

  Future<void> _toggleAutostartFromTray() async {
    final scope = AppScope.read(context);
    final enabled = await scope.autostart.isEnabled();
    if (enabled) {
      await scope.autostart.disable();
    } else {
      await scope.autostart.enable(scope.currentExe);
    }
  }

  Future<void> _runUninstallFlow() async {
    final scope = AppScope.read(context);
    final purge = await showUninstallDialog(context);
    if (purge == null) return;
    try {
      await scope.installer.uninstall(
        runningExe: scope.currentExe,
        stopTunnels: scope.manager.stopAll,
        purgeData: purge,
        dataDir: scope.paths.dataDir,
        installDir: scope.paths.installDir,
        startMenuShortcut: scope.paths.startMenuShortcut,
        uninstallScript: scope.paths.uninstallScript(DateTime.now().millisecondsSinceEpoch),
      );
      await scope.manager.stopAll();
      await scope.tray.destroy();
      await scope.window.destroy();
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    }
  }

  Future<void> _handleClose() async {
    final scope = AppScope.read(context);
    final manager = scope.manager;
    if (manager.settings.closeToTray) {
      await scope.window.hide();
      return;
    }
    if (!mounted) return;
    final confirmed = await showQuitDialog(context);
    if (!confirmed) return;
    await manager.stopAll();
    await scope.tray.destroy();
    await scope.window.destroy();
  }

  Future<void> _quitFromTray() async {
    if (!mounted) return;
    final scope = AppScope.read(context);
    final confirmed = await showQuitDialog(context);
    if (!confirmed) return;
    await scope.manager.stopAll();
    await scope.tray.destroy();
    await scope.window.destroy();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final manager = scope.manager;

    return Column(
      children: [
        _TitleBar(onMaximizeToggle: scope.window.toggleMaximize, onClose: _handleClose, onMinimize: scope.window.minimize),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Sidebar(
                page: _page,
                runningCount: manager.runningCount,
                cloudflaredReady: manager.cloudflaredReady,
                version: manager.cloudflaredVersion,
                onSelect: (index) => setState(() => _page = index),
              ),
              Expanded(
                child: ColoredBox(
                  color: context.theme.colors.background,
                  child: IndexedStack(
                    index: _page,
                    children: [
                      TunnelsPage(onOpenSettings: () => setState(() => _page = 1)),
                      const SettingsPage(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.onMaximizeToggle, required this.onClose, required this.onMinimize});

  final Future<void> Function() onMaximizeToggle;
  final Future<void> Function() onClose;
  final Future<void> Function() onMinimize;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return SizedBox(
      height: tokens.titleBarHeight,
      child: ColoredBox(
        color: theme.colors.background,
        child: Row(
          children: [
            Expanded(
              child: DragToMoveArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.spacingMd),
                  child: Row(
                    children: [
                      Icon(FLucideIcons.cloud, size: tokens.iconSm, color: theme.colors.foreground),
                      SizedBox(width: tokens.spacingSm),
                      Text(
                        'TunnelDeck',
                        style: theme.typography.body.sm.copyWith(color: theme.colors.foreground),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _CaptionButton(icon: FLucideIcons.minus, onPress: onMinimize),
            MaximizeButtonArea(
              child: _CaptionButton(icon: FLucideIcons.square, onPress: onMaximizeToggle),
            ),
            _CaptionButton(icon: FLucideIcons.x, onPress: onClose, closeStyle: true),
          ],
        ),
      ),
    );
  }
}

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({required this.icon, required this.onPress, this.closeStyle = false});

  final IconData icon;
  final Future<void> Function() onPress;
  final bool closeStyle;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final hoverColor = widget.closeStyle
        ? theme.colors.destructive
        : theme.colors.muted;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FTappable(
        onPress: () => widget.onPress(),
        child: Container(
          width: tokens.spacingXxl + tokens.spacingSm,
          height: tokens.titleBarHeight,
          color: _hovered ? hoverColor : null,
          child: Center(
            child: Icon(
              widget.icon,
              size: tokens.iconSm,
              color: _hovered && widget.closeStyle ? theme.colors.destructiveForeground : theme.colors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.page,
    required this.runningCount,
    required this.cloudflaredReady,
    required this.version,
    required this.onSelect,
  });

  final int page;
  final int runningCount;
  final bool cloudflaredReady;
  final String? version;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return SizedBox(
      width: tokens.sidebarWidth,
      child: ColoredBox(
        color: theme.colors.muted,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NavItem(
                icon: FLucideIcons.cloud,
                label: l10n.navTunnels,
                selected: page == 0,
                badge: runningCount > 0 ? '$runningCount' : null,
                onPress: () => onSelect(0),
              ),
              SizedBox(height: tokens.spacingXs),
              _NavItem(
                icon: FLucideIcons.settings,
                label: l10n.navSettings,
                selected: page == 1,
                onPress: () => onSelect(1),
              ),
              const Spacer(),
              _RuntimeStatus(
                ready: cloudflaredReady,
                version: version,
                onPress: () => onSelect(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPress,
    this.badge,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPress;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return FTappable(
      onPress: onPress,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: tokens.spacingMd, vertical: tokens.spacingSm),
        decoration: BoxDecoration(
          color: selected ? theme.colors.card : null,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
        ),
        child: Row(
          children: [
            Icon(icon, size: tokens.iconSm, color: selected ? theme.colors.foreground : theme.colors.mutedForeground),
            SizedBox(width: tokens.spacingSm),
            Expanded(
              child: Text(
                label,
                style: theme.typography.body.sm.copyWith(
                  color: selected ? theme.colors.foreground : theme.colors.mutedForeground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (badge != null)
              FBadge(variant: FBadgeVariant.secondary, child: Text(badge!)),
          ],
        ),
      ),
    );
  }
}

class _RuntimeStatus extends StatelessWidget {
  const _RuntimeStatus({required this.ready, required this.version, required this.onPress});

  final bool ready;
  final String? version;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final text = ready
        ? (version == null ? l10n.runtimeNoVersion : l10n.runtimeReady(version!))
        : l10n.runtimeNotReady;
    return FTappable(
      onPress: onPress,
      child: Container(
        padding: EdgeInsets.all(tokens.spacingSm),
        decoration: BoxDecoration(
          color: theme.colors.card,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          border: Border.all(color: theme.colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: tokens.spacingSm,
              height: tokens.spacingSm,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ready ? theme.colors.primary : theme.colors.destructive,
              ),
            ),
            SizedBox(width: tokens.spacingSm),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
