import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/errors.dart';
import '../../l10n/app_localizations.dart';

/// Localizes a [TunnelException] (or any error) into a user-facing message.
String localizeError(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  if (error is TunnelException) {
    return switch (error.code) {
      ErrorCode.cloudflaredMissing => l10n.errorCloudflaredMissing,
      ErrorCode.configMissing => l10n.errorConfigMissing(error.detail ?? ''),
      ErrorCode.invalidName => l10n.errorInvalidName,
      ErrorCode.reservedName => l10n.errorReservedName,
      ErrorCode.nameExists => l10n.errorNameExists,
      ErrorCode.routesRequired => l10n.errorRoutesRequired,
      ErrorCode.routeIncomplete => l10n.errorRouteIncomplete,
      ErrorCode.serviceInvalid => l10n.errorServiceInvalid,
      ErrorCode.notLoggedIn => l10n.errorNotLoggedIn,
      ErrorCode.createFailed => l10n.errorCreateFailed(error.detail ?? ''),
      ErrorCode.uuidParseFailed => l10n.errorUuidParseFailed(error.detail ?? ''),
      ErrorCode.validateFailed => l10n.errorValidateFailed(error.detail ?? ''),
      ErrorCode.deleteRemoteFailed => l10n.errorDeleteRemoteFailed(error.detail ?? ''),
      ErrorCode.legacyNotDeletable => l10n.errorLegacyNotDeletable,
      ErrorCode.downloadHttp => l10n.errorDownloadHttp(error.detail ?? ''),
      ErrorCode.downloadAssetMissing => l10n.errorDownloadAssetMissing,
      ErrorCode.downloadIncomplete => l10n.errorDownloadIncomplete(error.detail ?? ''),
      ErrorCode.loginIncomplete => l10n.errorLoginIncomplete,
      ErrorCode.installerAlreadyInstalled => l10n.errorAlreadyInstalled,
      ErrorCode.installerNotInstalled => l10n.uninstallNotInstalled,
      ErrorCode.installFailed => l10n.errorInstallFailed(error.detail ?? ''),
      ErrorCode.uninstallFailed => l10n.errorUninstallFailed(error.detail ?? ''),
      ErrorCode.autostartFailed => l10n.errorAutostartFailed(error.detail ?? ''),
      ErrorCode.openDirectoryFailed => l10n.errorOpenDirectory(error.detail ?? ''),
      _ => l10n.errorGeneric(error.detail ?? error.code),
    };
  }
  return l10n.errorGeneric('$error');
}

/// Shows a transient toast. Errors are destructive and linger longer.
void showToast(BuildContext context, String message, {bool error = false}) {
  showFToast(
    context: context,
    title: Text(message),
    variant: error ? FToastVariant.destructive : FToastVariant.primary,
    duration: Duration(seconds: error ? 6 : 3),
  );
}

Future<void> copyToClipboard(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    showToast(context, AppLocalizations.of(context).copiedToClipboard);
  }
}
