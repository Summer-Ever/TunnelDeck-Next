import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../app_scope.dart';
import '../dialogs/logs_info_dialogs.dart';
import '../dialogs/simple_dialogs.dart';
import '../dialogs/tunnel_editor_dialog.dart';
import '../ui/common.dart';
import '../ui/feedback.dart';
import 'tunnel_row.dart';

/// Tunnels page: stats, banners, list of tunnel rows.
class TunnelsPage extends StatefulWidget {
  const TunnelsPage({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<TunnelsPage> createState() => _TunnelsPageState();
}

class _TunnelsPageState extends State<TunnelsPage> {
  final Set<String> _busy = {};
  bool _refreshing = false;

  Future<void> _refresh() async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _refreshing = true);
    try {
      await scope.manager.refreshAll();
      if (mounted) showToast(context, l10n.refreshDone);
    } catch (e) {
      if (mounted) showToast(context, l10n.refreshFailed('$e'), error: true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _toggle(String id) async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _busy.add(id));
    try {
      await scope.manager.toggle(id);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
    if (!mounted) return;
    final tunnel = scope.manager.tunnelById(id);
    if (tunnel != null) {
      showToast(context, tunnel.running ? l10n.startedToast(tunnel.name) : l10n.stoppedToast(tunnel.name));
    }
  }

  Future<void> _delete(TunnelInfo tunnel) async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    final removeRemote = await showDeleteTunnelDialog(context, tunnel);
    if (removeRemote == null) return;
    try {
      await scope.manager.delete(tunnel.id, removeRemote: removeRemote);
      if (mounted) showToast(context, l10n.deleteDone(tunnel.name));
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final manager = scope.manager;
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tunnelsTitle,
                      style: theme.typography.display.lg.copyWith(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: tokens.spacingXs),
                    Text(
                      l10n.tunnelsSubtitle,
                      style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spacingMd),
              FButton(
                variant: FButtonVariant.outline,
                mainAxisSize: MainAxisSize.min,
                prefix: Icon(FLucideIcons.refreshCw),
                onPress: _refreshing ? null : _refresh,
                child: Text(l10n.actionRefresh),
              ),
              SizedBox(width: tokens.spacingSm),
              FButton(
                mainAxisSize: MainAxisSize.min,
                prefix: Icon(FLucideIcons.plus),
                onPress: () => showTunnelEditorDialog(context, manager),
                child: Text(l10n.actionNewTunnel),
              ),
            ],
          ),
          SizedBox(height: tokens.sectionGap),
          _StatsRow(manager: manager),
          SizedBox(height: tokens.sectionGap),
          if (!manager.cloudflaredReady) ...[
            _Banner(
              icon: FLucideIcons.triangleAlert,
              tone: _BannerTone.danger,
              title: l10n.missingCloudflaredTitle,
              body: l10n.missingCloudflaredBody,
              action: FButton(
                variant: FButtonVariant.outline,
                size: FButtonSizeVariant.sm,
                mainAxisSize: MainAxisSize.min,
                onPress: widget.onOpenSettings,
                child: Text(l10n.goToSettings),
              ),
            ),
            SizedBox(height: tokens.spacingMd),
          ],
          if (manager.externalCount > 0) ...[
            _Banner(
              icon: FLucideIcons.info,
              tone: _BannerTone.warning,
              title: l10n.externalTitle(manager.externalCount),
              body: l10n.externalBody,
            ),
            SizedBox(height: tokens.spacingMd),
          ],
          if (manager.tunnels.isEmpty)
            _EmptyState(onCreate: () => showTunnelEditorDialog(context, manager))
          else
            for (final tunnel in manager.tunnels) ...[
              TunnelRow(
                tunnel: tunnel,
                busy: _busy.contains(tunnel.id),
                onToggle: () => _toggle(tunnel.id),
                onEdit: () => showTunnelEditorDialog(context, manager, tunnel: tunnel),
                onLogs: () => showLogsDialog(context, manager, tunnel),
                onInfo: () => showInfoDialog(context, manager, tunnel),
                onDelete: () => _delete(tunnel),
                onAutoStart: (value) => manager.setAutoStart(tunnel.id, value),
              ),
              SizedBox(height: tokens.spacingMd),
            ],
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.manager});

  final TunnelManager manager;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    Widget stat(String label, String value) => Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.card,
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          border: Border.all(color: theme.colors.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingXs),
              Text(
                value,
                style: theme.typography.display.xl2.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );

    return Row(
      children: [
        stat(l10n.statTotal, '${manager.totalCount}'),
        SizedBox(width: tokens.spacingMd),
        stat(l10n.statRunning, '${manager.runningCount}'),
        SizedBox(width: tokens.spacingMd),
        stat(l10n.statRoutes, '${manager.routesCount}'),
      ],
    );
  }
}

enum _BannerTone { danger, warning }

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final _BannerTone tone;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final accent = tone == _BannerTone.danger ? theme.colors.destructive : theme.colors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.card,
        borderRadius: BorderRadius.circular(tokens.radiusMd),
        border: Border.all(color: theme.colors.border),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacingMd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: tokens.spacingXs),
              child: Icon(icon, size: tokens.iconMd, color: accent),
            ),
            SizedBox(width: tokens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: tokens.spacingXs),
                  Text(
                    body,
                    style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
                  ),
                ],
              ),
            ),
            if (action != null) ...[SizedBox(width: tokens.spacingMd), action!],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return SurfacePanel(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXxxl, horizontal: tokens.spacingXl),
      child: Column(
        children: [
          Icon(FLucideIcons.cloud, size: tokens.iconLg, color: theme.colors.mutedForeground),
          SizedBox(height: tokens.spacingMd),
          Text(
            l10n.emptyTitle,
            style: theme.typography.display.sm.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: tokens.spacingXs),
          Text(
            l10n.emptyBody,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
          ),
          SizedBox(height: tokens.spacingLg),
          FButton(
            mainAxisSize: MainAxisSize.min,
            prefix: Icon(FLucideIcons.plus),
            onPress: onCreate,
            child: Text(l10n.createFirstTunnel),
          ),
        ],
      ),
    );
  }
}
