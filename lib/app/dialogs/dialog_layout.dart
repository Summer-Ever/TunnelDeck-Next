import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';

/// Shared dialog scaffold: title, scrollable body, right-aligned actions.
class DialogLayout extends StatelessWidget {
  const DialogLayout({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
    this.errorText,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Padding(
      padding: EdgeInsets.all(tokens.spacingXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.typography.display.sm.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: tokens.dialogGap),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  body,
                  if (errorText != null) ...[
                    SizedBox(height: tokens.spacingMd),
                    FAlert(
                      variant: FAlertVariant.destructive,
                      title: Text(errorText!),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: tokens.spacingXl),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) SizedBox(width: tokens.spacingSm),
                actions[i],
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Shows a modal dialog using Forui and returns its result.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required Widget body,
  required List<Widget> actions,
  bool barrierDismissible = true,
}) {
  return showFDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      builder: (context, style) => DialogLayout(title: title, body: body, actions: actions),
    ),
  );
}

/// Generic confirm dialog returning true/false (null on cancel).
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppDialog<bool>(
    context: context,
    title: title,
    body: Text(
      message,
      style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
    ),
    actions: [
      FButton(
        variant: FButtonVariant.outline,
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(false),
        child: Text(cancelLabel ?? l10n.actionCancel),
      ),
      FButton(
        variant: destructive ? FButtonVariant.destructive : FButtonVariant.primary,
        mainAxisSize: MainAxisSize.min,
        onPress: () => Navigator.of(context).pop(true),
        child: Text(confirmLabel),
      ),
    ],
  );
}
