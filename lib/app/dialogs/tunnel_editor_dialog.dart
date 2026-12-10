import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/models/tunnel_route.dart';
import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../ui/feedback.dart';
import 'dialog_layout.dart';

class _RouteDraft {
  _RouteDraft({String hostname = '', String service = ''})
    : hostname = TextEditingController(text: hostname),
      service = TextEditingController(text: service);

  final TextEditingController hostname;
  final TextEditingController service;

  bool get isBlank => hostname.text.trim().isEmpty && service.text.trim().isEmpty;

  bool get isPartial =>
      (hostname.text.trim().isEmpty) != (service.text.trim().isEmpty);

  void dispose() {
    hostname.dispose();
    service.dispose();
  }
}

/// New/edit tunnel dialog. Returns true when a save succeeded.
Future<bool?> showTunnelEditorDialog(
  BuildContext context,
  TunnelManager manager, {
  TunnelInfo? tunnel,
}) {
  final l10n = AppLocalizations.of(context);
  final tokens = AppTokens.of(context);
  final theme = context.theme;
  final isEdit = tunnel != null;

  final nameController = TextEditingController(text: tunnel?.name ?? '');
  final routes = <_RouteDraft>[
    if (tunnel != null && tunnel.routes.isNotEmpty)
      for (final route in tunnel.routes.where((r) => !r.isCatchAll))
        _RouteDraft(hostname: route.hostname, service: route.service)
    else
      _RouteDraft(),
  ];
  var autoDns = true;
  var saving = false;
  String? errorText;

  return showFDialog<bool>(
    context: context,
    barrierDismissible: !saving,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      constraints: const BoxConstraints(minWidth: 420, maxWidth: 620),
      builder: (context, style) => StatefulBuilder(
        builder: (context, setState) {
          Future<void> submit() async {
            final collected = <TunnelRoute>[];
            for (final draft in routes) {
              if (draft.isBlank) continue;
              if (draft.isPartial) {
                setState(() => errorText = l10n.editorRouteIncomplete);
                return;
              }
              collected.add(
                TunnelRoute(hostname: draft.hostname.text.trim(), service: draft.service.text.trim()),
              );
            }
            if (collected.isEmpty) {
              setState(() => errorText = l10n.editorRoutesRequired);
              return;
            }
            setState(() {
              saving = true;
              errorText = null;
            });
            try {
              if (isEdit) {
                await manager.update(tunnel.id, collected);
              } else {
                await manager.create(nameController.text.trim(), collected, autoDns: autoDns);
              }
              if (context.mounted) {
                showToast(context, isEdit ? l10n.editorSaved : l10n.editorCreated);
                Navigator.of(context).pop(true);
              }
            } catch (e) {
              if (context.mounted) {
                setState(() {
                  saving = false;
                  errorText = localizeError(context, e);
                });
              }
            }
          }

          return DialogLayout(
            title: isEdit ? l10n.editorEditTitle : l10n.editorCreateTitle,
            errorText: errorText,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isEdit) ...[
                  FTextField(
                    control: FTextFieldControl.managed(controller: nameController),
                    label: Text(l10n.editorNameLabel),
                    hint: l10n.editorNameHint,
                    description: Text(l10n.editorNameHelp),
                  ),
                  SizedBox(height: tokens.spacingLg),
                ],
                Text(
                  l10n.editorRoutesLabel,
                  style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: tokens.spacingXs),
                Text(
                  l10n.editorRoutesHelp,
                  style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
                ),
                SizedBox(height: tokens.spacingSm),
                for (var i = 0; i < routes.length; i++) ...[
                  _RouteRow(
                    draft: routes[i],
                    canRemove: routes.length > 1,
                    onRemove: () {
                      setState(() {
                        routes.removeAt(i).dispose();
                      });
                    },
                  ),
                  SizedBox(height: tokens.spacingSm),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: FButton(
                    variant: FButtonVariant.outline,
                    size: FButtonSizeVariant.sm,
                    mainAxisSize: MainAxisSize.min,
                    prefix: const Icon(FLucideIcons.check),
                    onPress: () => setState(() => routes.add(_RouteDraft())),
                    child: Text(l10n.editorAddRoute),
                  ),
                ),
                if (!isEdit) ...[
                  SizedBox(height: tokens.spacingMd),
                  FCheckbox(
                    value: autoDns,
                    label: Text(l10n.editorAutoDns),
                    description: Text(l10n.editorAutoDnsHelp),
                    onChange: (value) => setState(() => autoDns = value),
                  ),
                ],
                if (isEdit && !tunnel.managed) ...[
                  SizedBox(height: tokens.spacingMd),
                  FAlert(variant: FAlertVariant.primary, title: Text(l10n.editorLegacyNotice)),
                ],
              ],
            ),
            actions: [
              FButton(
                variant: FButtonVariant.outline,
                mainAxisSize: MainAxisSize.min,
                onPress: saving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.actionCancel),
              ),
              FButton(
                mainAxisSize: MainAxisSize.min,
                onPress: saving ? null : submit,
                child: Text(saving ? l10n.editorSaving : (isEdit ? l10n.editorSaveChanges : l10n.editorCreate)),
              ),
            ],
          );
        },
      ),
    ),
  ).whenComplete(() {
    nameController.dispose();
    for (final draft in routes) {
      draft.dispose();
    }
  });
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.draft, required this.canRemove, required this.onRemove});

  final _RouteDraft draft;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: FTextField(
            control: FTextFieldControl.managed(controller: draft.hostname),
            hint: l10n.editorHostnameHint,
            label: Text(l10n.editorHostnameLabel),
          ),
        ),
        SizedBox(width: tokens.spacingSm),
        Expanded(
          child: FTextField(
            control: FTextFieldControl.managed(controller: draft.service),
            hint: l10n.editorServiceHint,
            label: Text(l10n.editorServiceLabel),
          ),
        ),
        if (canRemove) ...[
          SizedBox(width: tokens.spacingXs),
          Padding(
            padding: EdgeInsets.only(top: tokens.spacingLg),
            child: FButton.icon(
              variant: FButtonVariant.ghost,
              semanticsLabel: l10n.editorRemoveRoute,
              onPress: onRemove,
              child: const Icon(FLucideIcons.x),
            ),
          ),
        ],
      ],
    );
  }
}
