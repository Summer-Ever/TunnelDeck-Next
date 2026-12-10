import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;

import '../../design/tokens/app_tokens.dart';

/// A small section header with an optional description.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.description, this.trailing});

  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.typography.display.sm.copyWith(fontWeight: FontWeight.w600)),
                if (description != null) ...[
                  SizedBox(height: tokens.spacingXs),
                  Text(
                    description!,
                    style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A card-like grouped container following the "no card stacking" rule: a
/// bordered surface with internal padding and dividers between children.
class SurfacePanel extends StatelessWidget {
  const SurfacePanel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.card,
        borderRadius: BorderRadius.circular(tokens.radiusLg),
        border: Border.all(color: theme.colors.border),
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.all(tokens.spacingLg),
        child: child,
      ),
    );
  }
}

/// Key/value display row used by the info dialog and settings detail blocks.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.selectable = false});

  final String label;
  final String value;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final valueWidget = Text(
      value,
      style: theme.typography.body.sm.copyWith(color: theme.colors.foreground),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
            ),
          ),
          SizedBox(width: tokens.spacingMd),
          Expanded(
            child: selectable ? SelectionArea(child: valueWidget) : valueWidget,
          ),
        ],
      ),
    );
  }
}
