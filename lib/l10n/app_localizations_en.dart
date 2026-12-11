// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TunnelDeck';

  @override
  String get appTagline => 'Cloudflare Tunnel manager';

  @override
  String get navTunnels => 'Tunnels';

  @override
  String get navSettings => 'Settings';

  @override
  String get sidebarRuntime => 'Runtime';

  @override
  String runtimeReady(String version) {
    return 'cloudflared $version';
  }

  @override
  String get runtimeNoVersion => 'cloudflared available';

  @override
  String get runtimeNotReady => 'cloudflared not found';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusStopped => 'Stopped';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get actionNewTunnel => 'New tunnel';

  @override
  String get actionStart => 'Start';

  @override
  String get actionStop => 'Stop';

  @override
  String get actionLogs => 'Logs';

  @override
  String get actionInfo => 'Info';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionApply => 'Apply';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionMore => 'More actions';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get tunnelsTitle => 'Tunnels';

  @override
  String get tunnelsSubtitle =>
      'Manage Cloudflare Tunnels on this machine and watch their state live.';

  @override
  String get statTotal => 'Total';

  @override
  String get statRunning => 'Running';

  @override
  String get statRoutes => 'Routes';

  @override
  String get emptyTitle => 'No tunnels yet';

  @override
  String get emptyBody =>
      'Create your first tunnel to expose a local service through Cloudflare.';

  @override
  String get createFirstTunnel => 'Create first tunnel';

  @override
  String get defaultConfigName => 'Default config';

  @override
  String get localConfig => 'Local config';

  @override
  String get noRoutes => 'No routes';

  @override
  String moreRoutes(int count) {
    return '$count more';
  }

  @override
  String get autoStartLabel => 'Auto start';

  @override
  String get autoStartTooltip => 'Start this tunnel when the app launches';

  @override
  String uptimeSeconds(int n) {
    return '${n}s';
  }

  @override
  String uptimeMinutes(int n) {
    return '$n min';
  }

  @override
  String uptimeHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String uptimeDaysHours(int d, int h) {
    return '$d d $h h';
  }

  @override
  String connectionsCount(int n) {
    return '$n connections';
  }

  @override
  String pidLabel(int pid) {
    return 'PID $pid';
  }

  @override
  String uuidLabel(String uuid) {
    return 'ID $uuid';
  }

  @override
  String get missingCloudflaredTitle => 'cloudflared not found';

  @override
  String get missingCloudflaredBody =>
      'Tunnels cannot be started or created. Download cloudflared in Settings first.';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String externalTitle(int count) {
    return '$count external cloudflared processes detected';
  }

  @override
  String get externalBody => 'These processes are not managed by TunnelDeck.';

  @override
  String get refreshDone => 'Refreshed';

  @override
  String refreshFailed(String error) {
    return 'Refresh failed: $error';
  }

  @override
  String operationFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get editorCreateTitle => 'New tunnel';

  @override
  String get editorEditTitle => 'Edit tunnel';

  @override
  String get editorNameLabel => 'Tunnel name';

  @override
  String get editorNameHint => 'e.g. my-app';

  @override
  String get editorNameHelp =>
      'Lowercase letters, digits and hyphens; must start and end with a letter or digit.';

  @override
  String get editorRoutesLabel => 'Routes';

  @override
  String get editorRoutesHelp =>
      'Hostnames must be on Cloudflare; service example http://localhost:8080.';

  @override
  String get editorHostnameLabel => 'Hostname';

  @override
  String get editorHostnameHint => 'app.example.com';

  @override
  String get editorServiceLabel => 'Service';

  @override
  String get editorServiceHint => 'http://localhost:8080';

  @override
  String get editorAddRoute => 'Add route';

  @override
  String get editorRemoveRoute => 'Remove route';

  @override
  String get editorAutoDns => 'Create DNS records automatically';

  @override
  String get editorAutoDnsHelp =>
      'Runs cloudflared tunnel route dns for each route.';

  @override
  String get editorCreate => 'Create tunnel';

  @override
  String get editorSaveChanges => 'Save changes';

  @override
  String get editorCreated => 'Tunnel created';

  @override
  String get editorSaved => 'Configuration saved';

  @override
  String get editorRoutesRequired => 'At least one route is required';

  @override
  String get editorRouteIncomplete =>
      'Every route needs both a hostname and a service';

  @override
  String get editorServiceInvalid =>
      'Service must start with http:// or https://';

  @override
  String get editorLegacyNotice =>
      'This is cloudflared\'s default config (~/.cloudflared/config.yml). Saving writes directly to it and keeps its other fields.';

  @override
  String get editorNameInvalid =>
      'Name may contain only lowercase letters, digits and hyphens, starting and ending with a letter or digit';

  @override
  String get editorNameReserved => 'This name is reserved';

  @override
  String get editorNameExists => 'A tunnel with this name already exists';

  @override
  String get editorNotLoggedIn =>
      'Not signed in to Cloudflare. Click \"Sign in to Cloudflare\" in Settings first.';

  @override
  String get editorSaving => 'Saving…';

  @override
  String logsTitle(String name) {
    return 'Logs · $name';
  }

  @override
  String get logsEmpty => 'No logs yet';

  @override
  String get logsLive => 'Refreshing every 2 seconds';

  @override
  String get logsPaused => 'Auto refresh paused';

  @override
  String get logsCleared => 'Logs cleared';

  @override
  String get infoTitle => 'Tunnel info';

  @override
  String get infoName => 'Name';

  @override
  String get infoId => 'ID';

  @override
  String get infoType => 'Type';

  @override
  String get infoTypeManaged => 'Managed by TunnelDeck';

  @override
  String get infoTypeLegacy => 'Local default config';

  @override
  String get infoStatus => 'Status';

  @override
  String infoStatusRunning(int pid) {
    return 'Running (PID $pid)';
  }

  @override
  String get infoStartedAt => 'Started at';

  @override
  String get infoConnections => 'Cloud connections';

  @override
  String get infoConfigFile => 'Config file';

  @override
  String get infoCredentialsFile => 'Credentials file';

  @override
  String get infoLogFile => 'Log file';

  @override
  String get infoCopy => 'Copy info';

  @override
  String get emptyValue => '—';

  @override
  String get deleteTitle => 'Delete tunnel';

  @override
  String get deleteBody =>
      'Stops the tunnel and deletes its local config, logs and metadata. This cannot be undone.';

  @override
  String get deleteRemote => 'Also delete this tunnel from Cloudflare';

  @override
  String get deleteConfirm => 'Delete';

  @override
  String deleteDone(String name) {
    return 'Deleted $name';
  }

  @override
  String get quitTitle => 'Quit TunnelDeck';

  @override
  String get quitBody =>
      'Tunnels started by TunnelDeck will stop when you quit. Quit now?';

  @override
  String get quitConfirm => 'Stop and quit';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Tune appearance, startup behavior and the cloudflared runtime.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeMode => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsUiScale => 'UI scale';

  @override
  String get settingsFontScale => 'Text scale';

  @override
  String get settingsDensity => 'Density';

  @override
  String get settingsDensityCompact => 'Compact';

  @override
  String get settingsDensityStandard => 'Standard';

  @override
  String get settingsDensityComfortable => 'Comfortable';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsCloseToTray => 'Minimize to tray on close';

  @override
  String get settingsCloseToTrayHelp =>
      'When off, closing the window asks whether to quit.';

  @override
  String get settingsAutostart => 'Start with Windows';

  @override
  String get settingsAutostartLoading => 'Reading autostart state…';

  @override
  String get settingsAutostartNotInstalled =>
      'Running from a build folder. Install to this machine before enabling autostart.';

  @override
  String get settingsAutostartOn => 'Autostart enabled';

  @override
  String get settingsAutostartOff => 'Autostart disabled';

  @override
  String get settingsStartOnLaunch => 'Start marked tunnels on launch';

  @override
  String get settingsStartOnLaunchHelp =>
      'Only tunnels marked as auto start are launched.';

  @override
  String get settingsRuntime => 'cloudflared runtime';

  @override
  String get settingsPath => 'Executable';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsSource => 'Source';

  @override
  String get settingsLoginState => 'Sign-in state';

  @override
  String get settingsLoggedIn => 'Signed in to Cloudflare';

  @override
  String get settingsNotLoggedIn => 'Not signed in';

  @override
  String get settingsSourceCustom => 'Custom path';

  @override
  String get settingsSourceBundled => 'Downloaded in app';

  @override
  String get settingsSourceUserDir => '~/.cloudflared';

  @override
  String get settingsSourcePath => 'System PATH';

  @override
  String get settingsSourceMissing => 'Not found';

  @override
  String get settingsDownload => 'Download cloudflared';

  @override
  String get settingsUpdate => 'Update cloudflared';

  @override
  String settingsDownloading(int percent) {
    return 'Downloading $percent%';
  }

  @override
  String get settingsDownloadDone => 'cloudflared downloaded and enabled';

  @override
  String get settingsLoginButton => 'Sign in to Cloudflare';

  @override
  String get settingsLoginDone => 'Signed in to Cloudflare';

  @override
  String get settingsLoginFailed => 'Sign-in incomplete, please retry';

  @override
  String get settingsSpecifyPath => 'Specify path';

  @override
  String get settingsRedetect => 'Re-detect';

  @override
  String get settingsRedetected => 'Re-detected';

  @override
  String get settingsApp => 'Application';

  @override
  String get settingsInstall => 'Install to this machine';

  @override
  String get settingsInstalled => 'Installed';

  @override
  String get settingsInstallDone => 'Installed. Launch it from the Start menu';

  @override
  String get settingsInstallConfirmTitle => 'Install to this machine';

  @override
  String get settingsInstallConfirmBody =>
      'Copies the program to %LOCALAPPDATA%\\Programs\\TunnelDeck and creates a Start menu shortcut and uninstall entry.';

  @override
  String get settingsOpenDataDir => 'Open data folder';

  @override
  String get settingsOpenConfigDir => 'Open config folder';

  @override
  String get settingsOpenLogDir => 'Open log folder';

  @override
  String get settingsUninstall => 'Uninstall TunnelDeck';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutVersion => 'v1.0.2 · Flutter Windows · Local mode';

  @override
  String get settingsAboutBody =>
      'Manages cloudflared\'s local config (config.yml and credentials) directly, without Zero Trust remote management. Quitting stops every tunnel it started.';

  @override
  String get versionUnknown => 'Unknown version';

  @override
  String get notSet => 'Not set';

  @override
  String get uninstallTitle => 'Uninstall TunnelDeck';

  @override
  String get uninstallBody =>
      'Removes the program, Start menu shortcut and registry entry; stops all running tunnels; the program folder is deleted after exit.';

  @override
  String get uninstallPurge =>
      'Also delete all tunnel configs, logs and settings (irreversible)';

  @override
  String get uninstallConfirm => 'Uninstall';

  @override
  String get uninstallNotInstalled =>
      'Not running from the install folder, nothing to uninstall';

  @override
  String get uninstallAlreadyInstalled =>
      'Already running from the install folder';

  @override
  String get pathDialogTitle => 'cloudflared path';

  @override
  String get pathDialogLabel => 'Executable path';

  @override
  String get pathDialogHelp =>
      'Leave empty and apply to restore auto-detection: custom path → downloaded → ~/.cloudflared → system PATH.';

  @override
  String get pathDialogClear => 'Clear custom path';

  @override
  String get trayOpenPanel => 'Open dashboard';

  @override
  String get trayNoTunnels => 'No tunnels yet';

  @override
  String get trayQuit => 'Quit TunnelDeck';

  @override
  String trayTooltip(int running, int total) {
    return 'TunnelDeck · $running/$total running';
  }

  @override
  String get trayToggleAutostart => 'Start with Windows';

  @override
  String errorGeneric(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get errorCloudflaredMissing =>
      'cloudflared not found. Download it in Settings first';

  @override
  String errorConfigMissing(String path) {
    return 'Config file missing: $path';
  }

  @override
  String get errorInvalidName =>
      'Name may contain only lowercase letters, digits and hyphens, starting and ending with a letter or digit';

  @override
  String get errorReservedName => 'legacy is a reserved name';

  @override
  String get errorNameExists => 'A tunnel with this name already exists';

  @override
  String get errorRoutesRequired => 'At least one route is required';

  @override
  String get errorRouteIncomplete =>
      'Every route needs both a hostname and a service';

  @override
  String get errorServiceInvalid => 'Service must start with http';

  @override
  String get errorNotLoggedIn =>
      'Not signed in to Cloudflare. Sign in from Settings first';

  @override
  String errorCreateFailed(String detail) {
    return 'Create failed: $detail';
  }

  @override
  String errorUuidParseFailed(String detail) {
    return 'Could not parse tunnel ID: $detail';
  }

  @override
  String errorValidateFailed(String detail) {
    return 'Config validation failed: $detail';
  }

  @override
  String errorDeleteRemoteFailed(String detail) {
    return 'Remote delete failed: $detail';
  }

  @override
  String get errorLegacyNotDeletable =>
      'The default config cannot be deleted here; open its folder from Settings and remove it manually';

  @override
  String errorDownloadHttp(String detail) {
    return 'Request failed (HTTP $detail)';
  }

  @override
  String get errorDownloadAssetMissing =>
      'No windows-amd64 asset in the release';

  @override
  String errorDownloadIncomplete(String detail) {
    return 'Download incomplete: $detail';
  }

  @override
  String get errorLoginIncomplete => 'Sign-in incomplete, please retry';

  @override
  String errorAutostartFailed(String detail) {
    return 'Registry write failed: $detail';
  }

  @override
  String get errorAlreadyInstalled => 'Already running from the install folder';

  @override
  String startedToast(String name) {
    return 'Started $name';
  }

  @override
  String stoppedToast(String name) {
    return 'Stopped $name';
  }

  @override
  String get lastErrorLabel => 'Last error';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowRestore => 'Restore';

  @override
  String get windowClose => 'Close';

  @override
  String settingsUiScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String settingsFontScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String get settingsDensityHelp =>
      'Affects vertical rhythm only, not font size or component height.';

  @override
  String get settingsScaleHelp =>
      '80%–150%, affects layout spacing and container sizes only.';

  @override
  String get settingsFontScaleHelp => '80%–200%, affects text size only.';

  @override
  String get settingsInstallNotInstalled =>
      'Running from a build directory. Install to get a Start Menu entry and a stable autostart path.';

  @override
  String errorInstallFailed(String detail) {
    return 'Install failed: $detail';
  }

  @override
  String errorUninstallFailed(String detail) {
    return 'Uninstall failed: $detail';
  }

  @override
  String errorOpenDirectory(String detail) {
    return 'Could not open folder: $detail';
  }

  @override
  String get loginInProgress =>
      'Signing in, complete the authorization in your browser…';

  @override
  String get deleteRemoteHelp =>
      'Calls cloudflared tunnel delete for the remote tunnel; local files are kept if it fails.';

  @override
  String get editorRoutesHint =>
      'Each route needs a hostname and a service starting with http:// or https://.';

  @override
  String get infoUuidEmpty => '—';

  @override
  String get statusStarting => 'Starting';

  @override
  String get statusStopping => 'Stopping';

  @override
  String settingsAutostartFailed(String detail) {
    return 'Autostart operation failed: $detail';
  }
}
