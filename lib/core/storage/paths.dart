import 'dart:io';

import 'package:path/path.dart' as p;

/// Resolves every storage location used by the app.
/// All locations are overridable so tests never touch the real profile.
class AppPaths {
  AppPaths({
    required this.dataDir,
    required this.cloudflaredHome,
    required this.installDir,
    required this.startMenuDir,
    required this.localAppData,
    required this.tempDir,
  });

  factory AppPaths.resolve() {
    final env = Platform.environment;
    final appData = env['APPDATA'] ?? p.join(env['USERPROFILE'] ?? '.', 'AppData', 'Roaming');
    final localAppData = env['LOCALAPPDATA'] ?? p.join(env['USERPROFILE'] ?? '.', 'AppData', 'Local');
    final profile = env['USERPROFILE'] ?? env['HOME'] ?? '.';
    final temp = env['TEMP'] ?? Directory.systemTemp.path;
    return AppPaths(
      dataDir: p.join(appData, 'TunnelDeck'),
      cloudflaredHome: p.join(profile, '.cloudflared'),
      installDir: p.join(localAppData, 'Programs', 'TunnelDeck'),
      startMenuDir: p.join(appData, 'Microsoft', 'Windows', 'Start Menu', 'Programs'),
      localAppData: localAppData,
      tempDir: temp,
    );
  }

  final String dataDir;
  final String cloudflaredHome;
  final String installDir;
  final String startMenuDir;
  final String localAppData;
  final String tempDir;

  String get tunnelsDir => p.join(dataDir, 'tunnels');
  String get logsDir => p.join(dataDir, 'logs');
  String get settingsFile => p.join(dataDir, 'settings.json');
  String get metaFile => p.join(dataDir, 'tunnels.json');
  String get appLogFile => p.join(dataDir, 'app.log');
  String get bundledDir => p.join(dataDir, 'bin');
  String get bundledCloudflared => p.join(bundledDir, 'cloudflared.exe');
  String get legacyConfigFile => p.join(cloudflaredHome, 'config.yml');
  String get certFile => p.join(cloudflaredHome, 'cert.pem');
  String credentialsFile(String uuid) => p.join(cloudflaredHome, '$uuid.json');
  String tunnelConfig(String id) => p.join(tunnelsDir, '$id.yml');
  String tunnelLog(String id) => p.join(logsDir, '$id.log');
  String get startMenuShortcut => p.join(startMenuDir, 'TunnelDeck.lnk');
  String get installedExe => p.join(installDir, 'tunnel_deck_app.exe');
  String uninstallScript(int stamp) => p.join(tempDir, 'tunneldeck_uninstall_$stamp.bat');

  /// True when the running executable already lives in the install directory.
  bool isInstalled({String? executablePath}) {
    final exe = executablePath ?? Platform.resolvedExecutable;
    final normalizedExe = p.normalize(exe).toLowerCase();
    final normalizedInstall = p.normalize(installDir).toLowerCase();
    return p.isWithin(normalizedInstall, normalizedExe);
  }

  Future<void> ensureDirectories() async {
    for (final dir in [dataDir, tunnelsDir, logsDir, bundledDir]) {
      await Directory(dir).create(recursive: true);
    }
  }
}
