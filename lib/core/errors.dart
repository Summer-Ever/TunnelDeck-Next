/// Typed business error carrying a stable code that the UI localizes.
class TunnelException implements Exception {
  const TunnelException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? 'TunnelException($code)' : 'TunnelException($code): $detail';
}

abstract final class ErrorCode {
  static const cloudflaredMissing = 'cloudflaredMissing';
  static const configMissing = 'configMissing';
  static const invalidName = 'invalidName';
  static const reservedName = 'reservedName';
  static const nameExists = 'nameExists';
  static const routesRequired = 'routesRequired';
  static const routeIncomplete = 'routeIncomplete';
  static const serviceInvalid = 'serviceInvalid';
  static const notLoggedIn = 'notLoggedIn';
  static const createFailed = 'createFailed';
  static const uuidParseFailed = 'uuidParseFailed';
  static const validateFailed = 'validateFailed';
  static const deleteRemoteFailed = 'deleteRemoteFailed';
  static const legacyNotDeletable = 'legacyNotDeletable';
  static const processExited = 'processExited';
  static const startFailed = 'startFailed';
  static const configReadFailed = 'configReadFailed';
  static const downloadHttp = 'downloadHttp';
  static const downloadAssetMissing = 'downloadAssetMissing';
  static const downloadIncomplete = 'downloadIncomplete';
  static const loginIncomplete = 'loginIncomplete';
  static const installerAlreadyInstalled = 'installerAlreadyInstalled';
  static const installerNotInstalled = 'installerNotInstalled';
  static const installFailed = 'installFailed';
  static const uninstallFailed = 'uninstallFailed';
  static const autostartFailed = 'autostartFailed';
  static const openDirectoryFailed = 'openDirectoryFailed';
  static const refreshFailed = 'refreshFailed';
}
