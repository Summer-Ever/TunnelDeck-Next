import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/models/tunnel_route.dart';
import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../ui/common.dart';

/// One tunnel row: status, name, tags, routes, autostart, actions, errors.
class TunnelRow extends StatelessWidget {
  const TunnelRow({
    super.key,
    required this.tunnel,
    required this.busy,
    required this.onToggle,
    required this.onEdit,
    required this.onLogs,
    required this.onInfo,
    required this.onDelete,
    required this.onAutoStart,
  });

  final TunnelInfo tunnel;
  final bool busy;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onLogs;
  final VoidCallback onInfo;
  final VoidCallback onDelete;
  final ValueChanged<bool> onAutoStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final visibleRoutes = tunnel.routes.where((r) => !r.isCatchAll).toList();

    return SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _StatusDot(running: tunnel.running),
              SizedBox(width: tokens.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            tunnel.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (!tunnel.managed) ...[
                          SizedBox(width: tokens.spacingSm),
                          FBadge(
                            variant: FBadgeVariant.secondary,
                            child: Text(l10n.defaultConfigName),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: tokens.spacingXs),
                    Text(
                      _secondaryLine(l10n, tunnel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spacingMd),
              _AutoStartToggle(value: tunnel.autoStart, onChanged: onAutoStart),
            ],
          ),
          if (visibleRoutes.isNotEmpty) ...[
            SizedBox(height: tokens.spacingSm),
            _RoutesSummary(routes: visibleRoutes, extraLabel: l10n.moreRoutes),
          ],
          if (tunnel.lastError != null) ...[
            SizedBox(height: tokens.spacingSm),
            FAlert(
              variant: FAlertVariant.destructive,
              title: Text(l10n.lastErrorLabel),
              subtitle: Text(tunnel.lastError!),
            ),
          ],
          SizedBox(height: tokens.spacingSm),
          Wrap(
            spacing: tokens.spacingSm,
            runSpacing: tokens.spacingSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FButton(
                variant: tunnel.running ? FButtonVariant.outline : FButtonVariant.primary,
                size: FButtonSizeVariant.sm,
                mainAxisSize: MainAxisSize.min,
                prefix: Icon(tunnel.running ? FLucideIcons.square : FLucideIcons.play),
                onPress: busy ? null : onToggle,
                child: Text(tunnel.running ? l10n.actionStop : l10n.actionStart),
              ),
              _IconAction(icon: FLucideIcons.scrollText, tooltip: l10n.actionLogs, onPress: onLogs),
              _IconAction(icon: FLucideIcons.info, tooltip: l10n.actionInfo, onPress: onInfo),
              _IconAction(icon: FLucideIcons.pencil, tooltip: l10n.actionEdit, onPress: onEdit),
              if (tunnel.managed)
                _IconAction(
                  icon: FLucideIcons.trash2,
                  tooltip: l10n.actionDelete,
                  onPress: busy ? null : onDelete,
                  destructive: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _secondaryLine(AppLocalizations l10n, TunnelInfo tunnel) {
    if (tunnel.running) {
      final uptime = tunnel.startedAt == null ? '' : _formatUptime(l10n, DateTime.now().difference(tunnel.startedAt!));
      final pid = tunnel.pid;
      final parts = <String>[
        if (pid != null) l10n.pidLabel(pid),
        if (uptime.isNotEmpty) uptime,
        if (tunnel.remoteConnections > 0) l10n.connectionsCount(tunnel.remoteConnections),
      ];
      return parts.join(' · ');
    }
    if (tunnel.uuid.isEmpty) return l10n.localConfig;
    return l10n.uuidLabel(tunnel.uuid.length > 13 ? tunnel.uuid.substring(0, 13) : tunnel.uuid);
  }
}

String _formatUptime(AppLocalizations l10n, Duration duration) {
  if (duration.inSeconds < 60) return l10n.uptimeSeconds(duration.inSeconds);
  if (duration.inMinutes < 60) return l10n.uptimeMinutes(duration.inMinutes);
  if (duration.inHours < 24) return l10n.uptimeHoursMinutes(duration.inHours, duration.inMinutes % 60);
  return l10n.uptimeDaysHours(duration.inDays, duration.inHours % 24);
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Container(
      width: tokens.spacingSm,
      height: tokens.spacingSm,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: running ? theme.colors.primary : theme.colors.mutedForeground,
      ),
    );
  }
}

class _AutoStartToggle extends StatelessWidget {
  const _AutoStartToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FTooltip(
      tipBuilder: (context, controller) => Text(l10n.autoStartTooltip),
      child: FSwitch(
        value: value,
        onChange: onChanged,
        label: Text(l10n.autoStartLabel),
      ),
    );
  }
}

class _RoutesSummary extends StatelessWidget {
  const _RoutesSummary({required this.routes, required this.extraLabel});

  final List<TunnelRoute> routes;
  final String Function(int) extraLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final shown = routes.take(2).toList();
    final remaining = routes.length - shown.length;
    return Wrap(
      spacing: tokens.spacingSm,
      runSpacing: tokens.spacingXs,
      children: [
        for (final route in shown)
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.muted,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacingSm, vertical: tokens.spacingXs),
              child: Text(
                '${route.hostname} → ${route.service}',
                style: theme.typography.body.xs.copyWith(color: theme.colors.foreground),
              ),
            ),
          ),
        if (remaining > 0)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
            child: Text(
              extraLabel(remaining),
              style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
            ),
          ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({required this.icon, required this.tooltip, required this.onPress, this.destructive = false});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPress;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return FTooltip(
      tipBuilder: (context, controller) => Text(tooltip),
      child: FButton.icon(
        variant: destructive ? FButtonVariant.destructive : FButtonVariant.ghost,
        size: FButtonSizeVariant.sm,
        semanticsLabel: tooltip,
        onPress: onPress,
        child: Icon(icon),
      ),
    );
  }
}
