import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/models/app_settings.dart';
import '../../core/runtime/cloudflared_runtime.dart';
import '../../core/tunnel/tunnel_manager.dart';
import '../../design/tokens/app_tokens.dart';
import '../../design/tokens/base_tokens.dart';
import '../../design/theme/appearance_controller.dart';
import '../../l10n/app_localizations.dart';
import '../app_scope.dart';
import '../dialogs/simple_dialogs.dart';
import '../ui/common.dart';
import '../ui/feedback.dart';

/// Settings page: appearance, general behavior, cloudflared runtime, app, about.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool? _autostartEnabled;
  bool _autostartBusy = false;
  bool _installed = false;
  bool _downloadBusy = false;
  double _downloadProgress = 0;
  bool _loginBusy = false;
  bool _installBusy = false;
  bool _uninstallBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadState());
  }

  Future<void> _loadState() async {
    final scope = AppScope.read(context);
    final enabled = await scope.autostart.isEnabled();
    final installed = await scope.installer.isInstalled();
    if (!mounted) return;
    setState(() {
      _autostartEnabled = enabled;
      _installed = installed;
    });
  }

  Future<void> _toggleAutostart(bool value) async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _autostartBusy = true);
    try {
      if (value) {
        await scope.autostart.enable(scope.currentExe);
      } else {
        await scope.autostart.disable();
      }
      if (!mounted) return;
      setState(() => _autostartEnabled = value);
      showToast(context, value ? l10n.settingsAutostartOn : l10n.settingsAutostartOff);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _autostartBusy = false);
    }
  }

  Future<void> _download() async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    setState(() {
      _downloadBusy = true;
      _downloadProgress = 0;
    });
    try {
      await scope.manager.downloadCloudflared(
        onProgress: (progress) {
          if (mounted) setState(() => _downloadProgress = progress);
        },
      );
      if (mounted) showToast(context, l10n.settingsDownloadDone);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _downloadBusy = false);
    }
  }

  Future<void> _login() async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _loginBusy = true);
    try {
      await scope.manager.loginCloudflare();
      if (mounted) showToast(context, l10n.settingsLoginDone);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _loginBusy = false);
    }
  }

  Future<void> _specifyPath() async {
    final scope = AppScope.read(context);
    final result = await showCloudflaredPathDialog(context, scope.manager.settings.cloudflaredPath);
    if (result == null) return;
    try {
      await scope.manager.setCloudflaredPath(result);
      if (mounted) showToast(context, AppLocalizations.of(context).refreshDone);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    }
  }

  Future<void> _redetect() async {
    final scope = AppScope.read(context);
    try {
      await scope.manager.refreshAll();
      if (mounted) showToast(context, AppLocalizations.of(context).settingsRedetected);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    }
  }

  Future<void> _install() async {
    final scope = AppScope.read(context);
    final l10n = AppLocalizations.of(context);
    if (!await showInstallDialog(context)) return;
    setState(() => _installBusy = true);
    try {
      await scope.installer.install(runningExe: scope.currentExe, autostartExe: scope.currentExe);
      await scope.autostart.rewriteIfEnabled(scope.paths.installedExe);
      if (!mounted) return;
      setState(() => _installed = true);
      showToast(context, l10n.settingsInstallDone);
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _installBusy = false);
    }
  }

  Future<void> _uninstall() async {
    final scope = AppScope.read(context);
    final purge = await showUninstallDialog(context);
    if (purge == null) return;
    setState(() => _uninstallBusy = true);
    try {
      await scope.installer.uninstall(
        runningExe: scope.currentExe,
        stopTunnels: scope.manager.stopAll,
        purgeData: purge,
        dataDir: scope.paths.dataDir,
        installDir: scope.paths.installDir,
        startMenuShortcut: scope.paths.startMenuShortcut,
        uninstallScript: scope.paths.uninstallScript(DateTime.now().millisecondsSinceEpoch),
      );
      await scope.manager.stopAll();
      await scope.tray.destroy();
      await scope.window.destroy();
    } catch (e) {
      if (mounted) showToast(context, localizeError(context, e), error: true);
      if (mounted) setState(() => _uninstallBusy = false);
    }
  }

  Future<void> _openDir(String path) async {
    final scope = AppScope.read(context);
    try {
      await scope.shell.openDirectory(path);
    } catch (e) {
      if (mounted) {
        showToast(context, AppLocalizations.of(context).errorOpenDirectory('$e'), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final manager = scope.manager;
    final appearance = scope.appearance;
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsTitle,
            style: theme.typography.display.lg.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: tokens.spacingXs),
          Text(
            l10n.settingsSubtitle,
            style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
          ),
          SizedBox(height: tokens.sectionGap),
          _AppearanceSection(appearance: appearance),
          SizedBox(height: tokens.sectionGap),
          _GeneralSection(
            settings: manager.settings,
            onChanged: (next) => scope.manager.updateSettings(next),
            autostartEnabled: _autostartEnabled,
            autostartBusy: _autostartBusy,
            installed: _installed,
            onToggleAutostart: _toggleAutostart,
          ),
          SizedBox(height: tokens.sectionGap),
          _RuntimeSection(
            manager: manager,
            downloadBusy: _downloadBusy,
            downloadProgress: _downloadProgress,
            loginBusy: _loginBusy,
            onDownload: _download,
            onLogin: _login,
            onSpecifyPath: _specifyPath,
            onRedetect: _redetect,
          ),
          SizedBox(height: tokens.sectionGap),
          _AppSection(
            installed: _installed,
            installBusy: _installBusy,
            uninstallBusy: _uninstallBusy,
            onInstall: _install,
            onUninstall: _uninstall,
            onOpenData: () => _openDir(scope.paths.dataDir),
            onOpenConfig: () => _openDir(scope.paths.tunnelsDir),
            onOpenLogs: () => _openDir(scope.paths.logsDir),
          ),
          SizedBox(height: tokens.sectionGap),
          _AboutSection(),
          SizedBox(height: tokens.spacingXl),
        ],
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({required this.appearance});

  final AppearanceController appearance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settingsAppearance),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.settingsThemeMode, style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: tokens.spacingSm),
              FSelectGroup<AppThemeMode>(
                control: FMultiValueControl.managedRadio(
                  initial: appearance.themeMode,
                  onChange: (values) {
                    if (values.isNotEmpty) appearance.setThemeMode(values.first);
                  },
                ),
                children: [
                  FSelectGroupItemMixin.radio(
                    value: AppThemeMode.system,
                    label: Text(l10n.settingsThemeSystem),
                  ),
                  FSelectGroupItemMixin.radio(
                    value: AppThemeMode.light,
                    label: Text(l10n.settingsThemeLight),
                  ),
                  FSelectGroupItemMixin.radio(
                    value: AppThemeMode.dark,
                    label: Text(l10n.settingsThemeDark),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingLg),
              FDivider(),
              SizedBox(height: tokens.spacingLg),
              _SliderSetting(
                label: l10n.settingsUiScale,
                help: l10n.settingsScaleHelp,
                value: appearance.uiScale,
                min: 0.8,
                max: 1.5,
                display: l10n.settingsUiScaleValue((appearance.uiScale * 100).round()),
                onChanged: appearance.setUiScale,
              ),
              SizedBox(height: tokens.spacingLg),
              _SliderSetting(
                label: l10n.settingsFontScale,
                help: l10n.settingsFontScaleHelp,
                value: appearance.fontScale,
                min: 0.8,
                max: 2.0,
                display: l10n.settingsFontScaleValue((appearance.fontScale * 100).round()),
                onChanged: appearance.setFontScale,
              ),
              SizedBox(height: tokens.spacingLg),
              FDivider(),
              SizedBox(height: tokens.spacingLg),
              Text(l10n.settingsDensity, style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: tokens.spacingXs),
              Text(
                l10n.settingsDensityHelp,
                style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingSm),
              FSelectGroup<ContentDensity>(
                control: FMultiValueControl.managedRadio(
                  initial: appearance.density,
                  onChange: (values) {
                    if (values.isNotEmpty) appearance.setDensity(values.first);
                  },
                ),
                children: [
                  FSelectGroupItemMixin.radio(value: ContentDensity.compact, label: Text(l10n.settingsDensityCompact)),
                  FSelectGroupItemMixin.radio(value: ContentDensity.standard, label: Text(l10n.settingsDensityStandard)),
                  FSelectGroupItemMixin.radio(
                    value: ContentDensity.comfortable,
                    label: Text(l10n.settingsDensityComfortable),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.label,
    required this.help,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final String help;
  final double value;
  final double min;
  final double max;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600)),
            ),
            Text(display, style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground)),
          ],
        ),
        Text(help, style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground)),
        SizedBox(height: tokens.spacingSm),
        FSlider(
          control: FSliderControl.liftedContinuous(
            value: FSliderValue(max: fraction),
            onChange: (sliderValue) => onChanged(min + sliderValue.max * (max - min)),
          ),
        ),
      ],
    );
  }
}

class _GeneralSection extends StatelessWidget {
  const _GeneralSection({
    required this.settings,
    required this.onChanged,
    required this.autostartEnabled,
    required this.autostartBusy,
    required this.installed,
    required this.onToggleAutostart,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;
  final bool? autostartEnabled;
  final bool autostartBusy;
  final bool installed;
  final ValueChanged<bool> onToggleAutostart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settingsGeneral),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FSwitch(
                value: settings.closeToTray,
                label: Text(l10n.settingsCloseToTray),
                description: Text(l10n.settingsCloseToTrayHelp),
                onChange: (value) => onChanged(settings.copyWith(closeToTray: value)),
              ),
              SizedBox(height: tokens.spacingLg),
              FDivider(),
              SizedBox(height: tokens.spacingLg),
              if (autostartEnabled == null)
                Row(
                  children: [
                    Icon(FLucideIcons.loaderCircle, size: tokens.iconSm, color: theme.colors.mutedForeground),
                    SizedBox(width: tokens.spacingSm),
                    Text(
                      l10n.settingsAutostartLoading,
                      style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
                    ),
                  ],
                )
              else
                FSwitch(
                  value: autostartEnabled!,
                  enabled: !autostartBusy,
                  label: Text(l10n.settingsAutostart),
                  description: installed ? null : Text(l10n.settingsAutostartNotInstalled),
                  onChange: onToggleAutostart,
                ),
              SizedBox(height: tokens.spacingLg),
              FDivider(),
              SizedBox(height: tokens.spacingLg),
              FSwitch(
                value: settings.startTunnelsOnLaunch,
                label: Text(l10n.settingsStartOnLaunch),
                description: Text(l10n.settingsStartOnLaunchHelp),
                onChange: (value) => onChanged(settings.copyWith(startTunnelsOnLaunch: value)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RuntimeSection extends StatelessWidget {
  const _RuntimeSection({
    required this.manager,
    required this.downloadBusy,
    required this.downloadProgress,
    required this.loginBusy,
    required this.onDownload,
    required this.onLogin,
    required this.onSpecifyPath,
    required this.onRedetect,
  });

  final TunnelManager manager;
  final bool downloadBusy;
  final double downloadProgress;
  final bool loginBusy;
  final VoidCallback onDownload;
  final VoidCallback onLogin;
  final VoidCallback onSpecifyPath;
  final VoidCallback onRedetect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    final status = manager.cloudflared;
    final sourceLabel = switch (status.source) {
      CloudflaredSource.custom => l10n.settingsSourceCustom,
      CloudflaredSource.bundled => l10n.settingsSourceBundled,
      CloudflaredSource.userDir => l10n.settingsSourceUserDir,
      CloudflaredSource.path => l10n.settingsSourcePath,
      CloudflaredSource.missing => l10n.settingsSourceMissing,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settingsRuntime),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow(label: l10n.settingsPath, value: status.path ?? l10n.notSet, selectable: true),
              InfoRow(
                label: l10n.settingsVersion,
                value: status.version == null ? l10n.versionUnknown : 'v${status.version}',
              ),
              InfoRow(label: l10n.settingsSource, value: sourceLabel),
              InfoRow(
                label: l10n.settingsLoginState,
                value: manager.certExists ? l10n.settingsLoggedIn : l10n.settingsNotLoggedIn,
              ),
              if (downloadBusy) ...[
                SizedBox(height: tokens.spacingSm),
                FDeterminateProgress(value: downloadProgress.clamp(0.0, 1.0)),
                SizedBox(height: tokens.spacingXs),
                Text(
                  l10n.settingsDownloading((downloadProgress * 100).round()),
                  style: theme.typography.body.xs.copyWith(color: theme.colors.mutedForeground),
                ),
              ],
              SizedBox(height: tokens.spacingMd),
              Wrap(
                spacing: tokens.spacingSm,
                runSpacing: tokens.spacingSm,
                children: [
                  FButton(
                    mainAxisSize: MainAxisSize.min,
                    prefix: Icon(FLucideIcons.cloudDownload),
                    onPress: downloadBusy ? null : onDownload,
                    child: Text(status.ready ? l10n.settingsUpdate : l10n.settingsDownload),
                  ),
                  FButton(
                    variant: FButtonVariant.outline,
                    mainAxisSize: MainAxisSize.min,
                    prefix: Icon(FLucideIcons.logIn),
                    onPress: loginBusy ? null : onLogin,
                    child: Text(l10n.settingsLoginButton),
                  ),
                  FButton(
                    variant: FButtonVariant.outline,
                    mainAxisSize: MainAxisSize.min,
                    onPress: onSpecifyPath,
                    child: Text(l10n.settingsSpecifyPath),
                  ),
                  FButton(
                    variant: FButtonVariant.ghost,
                    mainAxisSize: MainAxisSize.min,
                    onPress: onRedetect,
                    child: Text(l10n.settingsRedetect),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppSection extends StatelessWidget {
  const _AppSection({
    required this.installed,
    required this.installBusy,
    required this.uninstallBusy,
    required this.onInstall,
    required this.onUninstall,
    required this.onOpenData,
    required this.onOpenConfig,
    required this.onOpenLogs,
  });

  final bool installed;
  final bool installBusy;
  final bool uninstallBusy;
  final VoidCallback onInstall;
  final VoidCallback onUninstall;
  final VoidCallback onOpenData;
  final VoidCallback onOpenConfig;
  final VoidCallback onOpenLogs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settingsApp),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                installed ? l10n.settingsInstalled : l10n.settingsInstallNotInstalled,
                style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingMd),
              Wrap(
                spacing: tokens.spacingSm,
                runSpacing: tokens.spacingSm,
                children: [
                  if (!installed)
                    FButton(
                      mainAxisSize: MainAxisSize.min,
                      onPress: installBusy ? null : onInstall,
                      child: Text(l10n.settingsInstall),
                    ),
                  FButton(
                    variant: FButtonVariant.outline,
                    mainAxisSize: MainAxisSize.min,
                    prefix: Icon(FLucideIcons.folderOpen),
                    onPress: onOpenData,
                    child: Text(l10n.settingsOpenDataDir),
                  ),
                  FButton(
                    variant: FButtonVariant.outline,
                    mainAxisSize: MainAxisSize.min,
                    onPress: onOpenConfig,
                    child: Text(l10n.settingsOpenConfigDir),
                  ),
                  FButton(
                    variant: FButtonVariant.outline,
                    mainAxisSize: MainAxisSize.min,
                    onPress: onOpenLogs,
                    child: Text(l10n.settingsOpenLogDir),
                  ),
                  if (installed)
                    FButton(
                      variant: FButtonVariant.destructive,
                      mainAxisSize: MainAxisSize.min,
                      prefix: Icon(FLucideIcons.trash2),
                      onPress: uninstallBusy ? null : onUninstall,
                      child: Text(l10n.settingsUninstall),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settingsAbout),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appName,
                style: theme.typography.display.md.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: tokens.spacingXs),
              Text(
                l10n.settingsAboutVersion,
                style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
              ),
              SizedBox(height: tokens.spacingMd),
              Text(
                l10n.settingsAboutBody,
                style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
