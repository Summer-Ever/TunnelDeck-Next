import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;

import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../ui/feedback.dart';
import 'dialog_layout.dart';

/// Live log viewer: refreshes every 2s, supports pause/resume and clear.
Future<void> showLogsDialog(BuildContext context, TunnelManager manager, TunnelInfo tunnel) {
  final l10n = AppLocalizations.of(context);
  return showFDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      constraints: const BoxConstraints(minWidth: 560, maxWidth: 820),
      builder: (context, style) => _LogsBody(manager: manager, tunnel: tunnel, title: l10n.logsTitle(tunnel.name)),
    ),
  );
}

class _LogsBody extends StatefulWidget {
  const _LogsBody({required this.manager, required this.tunnel, required this.title});

  final TunnelManager manager;
  final TunnelInfo tunnel;
  final String title;

  @override
  State<_LogsBody> createState() => _LogsBodyState();
}

class _LogsBodyState extends State<_LogsBody> {
  Timer? _timer;
  String _content = '';
  bool _paused = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!_paused) _refresh();
    });
  }

  Future<void> _refresh() async {
    final content = await widget.manager.readLog(widget.tunnel.id);
    if (!mounted) return;
    setState(() {
      _content = content;
      _loaded = true;
    });
  }

  Future<void> _clear() async {
    await widget.manager.clearLog(widget.tunnel.id);
    await _refresh();
    if (mounted) showToast(context, AppLocalizations.of(context).logsCleared);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final lines = _content.isEmpty ? const <String>[] : _content.split('\n');
    final reversed = lines.reversed.toList();

    return DialogLayout(
      title: widget.title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _paused ? l10n.logsPaused : l10n.logsLive,
            style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
          ),
          SizedBox(height: tokens.spacingSm),
          Container(
            constraints: const BoxConstraints(minHeight: 240, maxHeight: 420),
            decoration: BoxDecoration(
              color: theme.colors.muted,
              borderRadius: BorderRadius.circular(tokens.radiusMd),
              border: Border.all(color: theme.colors.border),
            ),
            padding: EdgeInsets.all(tokens.spacingSm),
            child: SingleChildScrollView(
              child: _loaded && reversed.isEmpty
                  ? Text(
                      l10n.logsEmpty,
                      style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
                    )
                  : SelectionArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final line in reversed)
                            Text(
                              line,
                              style: theme.typography.body.xs.copyWith(
                                fontFamily: 'Consolas',
                                color: theme.colors.foreground,
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          mainAxisSize: MainAxisSize.min,
          prefix: Icon(_paused ? FLucideIcons.play : FLucideIcons.pause),
          onPress: () => setState(() => _paused = !_paused),
          child: Text(_paused ? l10n.actionResume : l10n.actionPause),
        ),        FButton(
          variant: FButtonVariant.outline,
          mainAxisSize: MainAxisSize.min,
          onPress: _clear,
          child: Text(l10n.actionClear),
        ),
        FButton(
          mainAxisSize: MainAxisSize.min,
          onPress: () => Navigator.of(context).pop(),
          child: Text(l10n.actionClose),
        ),
      ],
    );
  }
}

/// Tunnel info dialog with fixed field order and copy-to-clipboard.
Future<void> showInfoDialog(BuildContext context, TunnelManager manager, TunnelInfo tunnel) {
  final l10n = AppLocalizations.of(context);
  final report = manager.infoOf(tunnel.id);
  final empty = l10n.emptyValue;
  final startedAt = report.startedAt;
  final rows = <(String, String)>[
    (l10n.infoName, report.name),
    (l10n.infoId, report.uuid.isEmpty ? empty : report.uuid),
    (l10n.infoType, report.managed ? l10n.infoTypeManaged : l10n.infoTypeLegacy),
    (
      l10n.infoStatus,
      report.running ? l10n.infoStatusRunning(report.pid ?? 0) : l10n.statusStopped,
    ),
    (l10n.infoStartedAt, startedAt == null ? empty : _formatTime(startedAt)),
    (l10n.infoConnections, '${report.connections}'),
    (l10n.infoConfigFile, report.configPath),
    (l10n.infoCredentialsFile, report.credentialsFile.isEmpty ? empty : report.credentialsFile),
    (l10n.infoLogFile, report.logPath),
  ];

  return showFDialog<void>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      constraints: const BoxConstraints(minWidth: 460, maxWidth: 640),
      builder: (context, style) => DialogLayout(
        title: l10n.infoTitle,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final row in rows) _InfoLine(label: row.$1, value: row.$2)],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.outline,
            mainAxisSize: MainAxisSize.min,
            onPress: () => copyToClipboard(
              context,
              rows.map((row) => '${row.$1}: ${row.$2}').join('\n'),
            ),
            child: Text(l10n.infoCopy),
          ),
          FButton(
            mainAxisSize: MainAxisSize.min,
            onPress: () => Navigator.of(context).pop(),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    ),
  );
}

String _formatTime(DateTime time) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
            ),
          ),
          SizedBox(width: tokens.spacingMd),
          Expanded(
            child: SelectionArea(
              child: Text(value, style: theme.typography.body.sm.copyWith(color: theme.colors.foreground)),
            ),
          ),
        ],
      ),
    );
  }
}
