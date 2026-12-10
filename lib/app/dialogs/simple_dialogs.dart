import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'dialog_layout.dart';

/// Delete-tunnel dialog. Returns null (cancel), false (local only) or true
/// (also delete from Cloudflare).
Future<bool?> showDeleteTunnelDialog(BuildContext context, TunnelInfo tunnel) {
  final l10n = AppLocalizations.of(context);
  final tokens = AppTokens.of(context);
  final theme = context.theme;
  var removeRemote = false;

  return showFDialog<bool>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      builder: (context, style) => StatefulBuilder(
        builder: (context, setState) => DialogLayout(
          title: l10n.deleteTitle,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.deleteBody,
                style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingMd),
              FCheckbox(
                value: removeRemote,
                label: Text(l10n.deleteRemote),
                onChange: (value) => setState(() => removeRemote = value),
              ),
            ],
          ),
          actions: [
            FButton(
              variant: FButtonVariant.outline,
              mainAxisSize: MainAxisSize.min,
              onPress: () => Navigator.of(context).pop(),
              child: Text(l10n.actionCancel),
            ),
            FButton(
              variant: FButtonVariant.destructive,
              mainAxisSize: MainAxisSize.min,
              onPress: () => Navigator.of(context).pop(removeRemote),
              child: Text(l10n.deleteConfirm),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Uninstall dialog. Returns null (cancel), false (keep data) or true (purge).
Future<bool?> showUninstallDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final tokens = AppTokens.of(context);
  final theme = context.theme;
  var purge = false;

  return showFDialog<bool>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      builder: (context, style) => StatefulBuilder(
        builder: (context, setState) => DialogLayout(
          title: l10n.uninstallTitle,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.uninstallBody,
                style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingMd),
              FCheckbox(
                value: purge,
                label: Text(l10n.uninstallPurge),
                onChange: (value) => setState(() => purge = value),
              ),
            ],
          ),
          actions: [
            FButton(
              variant: FButtonVariant.outline,
              mainAxisSize: MainAxisSize.min,
              onPress: () => Navigator.of(context).pop(),
              child: Text(l10n.actionCancel),
            ),
            FButton(
              variant: FButtonVariant.destructive,
              mainAxisSize: MainAxisSize.min,
              onPress: () => Navigator.of(context).pop(purge),
              child: Text(l10n.uninstallConfirm),
            ),
          ],
        ),
      ),
    ),
  );
}

/// cloudflared path dialog. Returns the entered path ('' to clear) or null.
Future<String?> showCloudflaredPathDialog(BuildContext context, String? current) {
  final l10n = AppLocalizations.of(context);
  final tokens = AppTokens.of(context);
  final controller = TextEditingController(text: current ?? '');

  return showFDialog<String>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      builder: (context, style) => DialogLayout(
        title: l10n.pathDialogTitle,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FTextField(
              control: FTextFieldControl.managed(controller: controller),
              label: Text(l10n.pathDialogLabel),
              hint: r'C:\path\to\cloudflared.exe',
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              l10n.pathDialogHelp,
              style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            mainAxisSize: MainAxisSize.min,
            onPress: () => Navigator.of(context).pop(''),
            child: Text(l10n.pathDialogClear),
          ),
          FButton(
            variant: FButtonVariant.outline,
            mainAxisSize: MainAxisSize.min,
            onPress: () => Navigator.of(context).pop(),
            child: Text(l10n.actionCancel),
          ),
          FButton(
            mainAxisSize: MainAxisSize.min,
            onPress: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.actionApply),
          ),
        ],
      ),
    ),
  );
}

/// Quit confirmation; returns true when the user confirms.
Future<bool> showQuitDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final result = await showAppDialog<bool>(
    context: context,
    title: l10n.quitTitle,
    body: Text(
      l10n.quitBody,
      style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
    ),
    actions: [
      FButton(
        variant: FButtonVariant.outline,
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(false),
        child: Text(l10n.actionCancel),
      ),
      FButton(
        variant: FButtonVariant.destructive,
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(true),
        child: Text(l10n.quitConfirm),
      ),
    ],
  );
  return result ?? false;
}

/// Simple install confirmation.
Future<bool> showInstallDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final result = await showAppDialog<bool>(
    context: context,
    title: l10n.settingsInstallConfirmTitle,
    body: Text(
      l10n.settingsInstallConfirmBody,
      style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
    ),
    actions: [
      FButton(
        variant: FButtonVariant.outline,
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(false),
        child: Text(l10n.actionCancel),
      ),
      FButton(
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(true),
        child: Text(l10n.settingsInstall),
      ),
    ],
  );
  return result ?? false;
}
