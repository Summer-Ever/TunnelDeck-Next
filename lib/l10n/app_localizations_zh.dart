// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'TunnelDeck';

  @override
  String get appTagline => 'Cloudflare Tunnel 管理面板';

  @override
  String get navTunnels => '隧道';

  @override
  String get navSettings => '设置';

  @override
  String get sidebarRuntime => '运行时';

  @override
  String runtimeReady(String version) {
    return 'cloudflared $version';
  }

  @override
  String get runtimeNoVersion => 'cloudflared 可用';

  @override
  String get runtimeNotReady => '未找到 cloudflared';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusStopped => '已停止';

  @override
  String get actionRefresh => '刷新';

  @override
  String get actionNewTunnel => '新建隧道';

  @override
  String get actionStart => '启动';

  @override
  String get actionStop => '停止';

  @override
  String get actionLogs => '日志';

  @override
  String get actionInfo => '信息';

  @override
  String get actionEdit => '编辑';

  @override
  String get actionDelete => '删除';

  @override
  String get actionSave => '保存';

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '关闭';

  @override
  String get actionConfirm => '确认';

  @override
  String get actionRetry => '重试';

  @override
  String get actionCopy => '复制';

  @override
  String get actionClear => '清空';

  @override
  String get actionPause => '暂停';

  @override
  String get actionResume => '继续';

  @override
  String get actionApply => '应用';

  @override
  String get actionOpen => '打开';

  @override
  String get actionMore => '更多操作';

  @override
  String get copiedToClipboard => '已复制到剪贴板';

  @override
  String get tunnelsTitle => '隧道';

  @override
  String get tunnelsSubtitle => '集中管理本机的 Cloudflare Tunnel，实时掌握运行状态与路由。';

  @override
  String get statTotal => '隧道总数';

  @override
  String get statRunning => '运行中';

  @override
  String get statRoutes => '域名映射';

  @override
  String get emptyTitle => '还没有隧道';

  @override
  String get emptyBody => '创建第一条隧道，把本地服务通过 Cloudflare 安全暴露到公网。';

  @override
  String get createFirstTunnel => '新建第一条隧道';

  @override
  String get defaultConfigName => '默认配置';

  @override
  String get localConfig => '本地配置';

  @override
  String get noRoutes => '无路由';

  @override
  String moreRoutes(int count) {
    return '还有 $count 条';
  }

  @override
  String get autoStartLabel => '自启';

  @override
  String get autoStartTooltip => '应用启动时自动运行该隧道';

  @override
  String uptimeSeconds(int n) {
    return '$n 秒';
  }

  @override
  String uptimeMinutes(int n) {
    return '$n 分钟';
  }

  @override
  String uptimeHoursMinutes(int h, int m) {
    return '$h 小时 $m 分';
  }

  @override
  String uptimeDaysHours(int d, int h) {
    return '$d 天 $h 小时';
  }

  @override
  String connectionsCount(int n) {
    return '$n 条连接';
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
  String get missingCloudflaredTitle => '未找到 cloudflared';

  @override
  String get missingCloudflaredBody => '无法启动或创建隧道。请先在设置中下载 cloudflared。';

  @override
  String get goToSettings => '前往设置';

  @override
  String externalTitle(int count) {
    return '检测到 $count 个外部 cloudflared 进程';
  }

  @override
  String get externalBody => '这些进程不受 TunnelDeck 管理，仅作提示。';

  @override
  String get refreshDone => '已刷新';

  @override
  String refreshFailed(String error) {
    return '刷新失败：$error';
  }

  @override
  String operationFailed(String error) {
    return '操作失败：$error';
  }

  @override
  String get editorCreateTitle => '新建隧道';

  @override
  String get editorEditTitle => '编辑隧道';

  @override
  String get editorNameLabel => '隧道名称';

  @override
  String get editorNameHint => '例如 my-app';

  @override
  String get editorNameHelp => '只能包含小写字母、数字与中划线，以字母或数字开头结尾。';

  @override
  String get editorRoutesLabel => '域名路由';

  @override
  String get editorRoutesHelp =>
      '域名需已在 Cloudflare 托管；服务地址示例 http://localhost:8080。';

  @override
  String get editorHostnameLabel => '域名';

  @override
  String get editorHostnameHint => 'app.example.com';

  @override
  String get editorServiceLabel => '服务地址';

  @override
  String get editorServiceHint => 'http://localhost:8080';

  @override
  String get editorAddRoute => '添加路由';

  @override
  String get editorRemoveRoute => '移除该路由';

  @override
  String get editorAutoDns => '自动创建 DNS 记录';

  @override
  String get editorAutoDnsHelp => '使用 cloudflared tunnel route dns 为每条路由创建记录。';

  @override
  String get editorCreate => '创建隧道';

  @override
  String get editorSaveChanges => '保存更改';

  @override
  String get editorCreated => '隧道已创建';

  @override
  String get editorSaved => '配置已保存';

  @override
  String get editorRoutesRequired => '至少需要一条路由';

  @override
  String get editorRouteIncomplete => '每条路由都需要填写域名与服务地址';

  @override
  String get editorServiceInvalid => '服务地址需以 http:// 或 https:// 开头';

  @override
  String get editorLegacyNotice =>
      '这是 cloudflared 的默认配置（~/.cloudflared/config.yml）。保存会直接写入该文件，并保留其中的其他字段。';

  @override
  String get editorNameInvalid => '名称只能包含小写字母、数字与中划线，且以字母或数字开头结尾';

  @override
  String get editorNameReserved => '该名称为保留名称';

  @override
  String get editorNameExists => '已存在同名隧道';

  @override
  String get editorNotLoggedIn => '尚未登录 Cloudflare，请先在设置中点击「登录 Cloudflare」';

  @override
  String get editorSaving => '保存中…';

  @override
  String logsTitle(String name) {
    return '运行日志 · $name';
  }

  @override
  String get logsEmpty => '暂无日志';

  @override
  String get logsLive => '每 2 秒自动刷新';

  @override
  String get logsPaused => '已暂停自动刷新';

  @override
  String get logsCleared => '日志已清空';

  @override
  String get infoTitle => '隧道信息';

  @override
  String get infoName => '名称';

  @override
  String get infoId => 'ID';

  @override
  String get infoType => '类型';

  @override
  String get infoTypeManaged => 'TunnelDeck 托管';

  @override
  String get infoTypeLegacy => '本地默认配置';

  @override
  String get infoStatus => '状态';

  @override
  String infoStatusRunning(int pid) {
    return '运行中（PID $pid）';
  }

  @override
  String get infoStartedAt => '启动时间';

  @override
  String get infoConnections => '云端连接';

  @override
  String get infoConfigFile => '配置文件';

  @override
  String get infoCredentialsFile => '凭据文件';

  @override
  String get infoLogFile => '日志文件';

  @override
  String get infoCopy => '复制信息';

  @override
  String get emptyValue => '—';

  @override
  String get deleteTitle => '删除隧道';

  @override
  String get deleteBody => '将停止该隧道并删除本地配置、日志与元数据，此操作不可撤销。';

  @override
  String get deleteRemote => '同时从 Cloudflare 云端删除该隧道';

  @override
  String get deleteConfirm => '删除';

  @override
  String deleteDone(String name) {
    return '已删除 $name';
  }

  @override
  String get quitTitle => '退出 TunnelDeck';

  @override
  String get quitBody => '退出后，由 TunnelDeck 启动的隧道都会停止。确定要退出吗？';

  @override
  String get quitConfirm => '停止并退出';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSubtitle => '调整外观、启动行为与 cloudflared 运行时。';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsThemeMode => '主题模式';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsUiScale => '界面缩放';

  @override
  String get settingsFontScale => '字体缩放';

  @override
  String get settingsDensity => '内容密度';

  @override
  String get settingsDensityCompact => '紧凑';

  @override
  String get settingsDensityStandard => '标准';

  @override
  String get settingsDensityComfortable => '宽松';

  @override
  String get settingsGeneral => '常规';

  @override
  String get settingsCloseToTray => '关闭窗口时最小化到托盘';

  @override
  String get settingsCloseToTrayHelp => '关闭后点击窗口关闭按钮将询问是否退出。';

  @override
  String get settingsAutostart => '开机自启';

  @override
  String get settingsAutostartLoading => '正在读取开机自启状态…';

  @override
  String get settingsAutostartNotInstalled => '当前从构建目录运行，建议先安装到本机再开启自启。';

  @override
  String get settingsAutostartOn => '已开启开机自启';

  @override
  String get settingsAutostartOff => '已关闭开机自启';

  @override
  String get settingsStartOnLaunch => '启动时自动运行隧道';

  @override
  String get settingsStartOnLaunchHelp => '仅启动已标记「自启」的隧道。';

  @override
  String get settingsRuntime => 'cloudflared 运行时';

  @override
  String get settingsPath => '可执行文件';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsSource => '来源';

  @override
  String get settingsLoginState => '登录状态';

  @override
  String get settingsLoggedIn => '已登录 Cloudflare';

  @override
  String get settingsNotLoggedIn => '未登录 Cloudflare';

  @override
  String get settingsSourceCustom => '自定义路径';

  @override
  String get settingsSourceBundled => '应用内下载';

  @override
  String get settingsSourceUserDir => '~/.cloudflared';

  @override
  String get settingsSourcePath => '系统 PATH';

  @override
  String get settingsSourceMissing => '未找到';

  @override
  String get settingsDownload => '下载 cloudflared';

  @override
  String get settingsUpdate => '更新 cloudflared';

  @override
  String settingsDownloading(int percent) {
    return '下载中 $percent%';
  }

  @override
  String get settingsDownloadDone => 'cloudflared 已下载并启用';

  @override
  String get settingsLoginButton => '登录 Cloudflare';

  @override
  String get settingsLoginDone => '已登录 Cloudflare';

  @override
  String get settingsLoginFailed => '登录未完成，请重试';

  @override
  String get settingsSpecifyPath => '指定路径';

  @override
  String get settingsRedetect => '重新检测';

  @override
  String get settingsRedetected => '已重新检测';

  @override
  String get settingsApp => '应用';

  @override
  String get settingsInstall => '安装到本机';

  @override
  String get settingsInstalled => '已安装到本机';

  @override
  String get settingsInstallDone => '安装完成，可从开始菜单启动';

  @override
  String get settingsInstallConfirmTitle => '安装到本机';

  @override
  String get settingsInstallConfirmBody =>
      '将程序复制到 %LOCALAPPDATA%\\Programs\\TunnelDeck，并创建开始菜单快捷方式与卸载项。';

  @override
  String get settingsOpenDataDir => '打开数据目录';

  @override
  String get settingsOpenConfigDir => '打开配置目录';

  @override
  String get settingsOpenLogDir => '打开日志目录';

  @override
  String get settingsUninstall => '卸载 TunnelDeck';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAboutVersion => 'v1.0.2 · Flutter Windows · 本地管理模式';

  @override
  String get settingsAboutBody =>
      '直接管理 cloudflared 本地配置（config.yml 与凭据文件），不依赖 Zero Trust 远程管理。应用退出时会停止它启动的所有隧道。';

  @override
  String get versionUnknown => '版本未知';

  @override
  String get notSet => '未设置';

  @override
  String get uninstallTitle => '卸载 TunnelDeck';

  @override
  String get uninstallBody =>
      '将从本机移除程序、开始菜单快捷方式与注册表项；卸载会停止所有正在运行的隧道；程序目录将在应用退出后自动删除。';

  @override
  String get uninstallPurge => '同时删除所有隧道配置、日志与设置（不可恢复）';

  @override
  String get uninstallConfirm => '卸载';

  @override
  String get uninstallNotInstalled => '当前不是从安装目录运行，无需卸载';

  @override
  String get uninstallAlreadyInstalled => '当前已经在安装目录中运行';

  @override
  String get pathDialogTitle => 'cloudflared 路径';

  @override
  String get pathDialogLabel => '可执行文件路径';

  @override
  String get pathDialogHelp =>
      '留空并应用可恢复自动查找。查找顺序：自定义路径 → 应用内下载 → ~/.cloudflared → 系统 PATH。';

  @override
  String get pathDialogClear => '清除自定义';

  @override
  String get trayOpenPanel => '打开控制面板';

  @override
  String get trayNoTunnels => '还没有隧道';

  @override
  String get trayQuit => '退出 TunnelDeck';

  @override
  String trayTooltip(int running, int total) {
    return 'TunnelDeck · $running/$total 运行中';
  }

  @override
  String get trayToggleAutostart => '开机自启';

  @override
  String errorGeneric(String error) {
    return '操作失败：$error';
  }

  @override
  String get errorCloudflaredMissing => '未找到 cloudflared，请先在设置中下载';

  @override
  String errorConfigMissing(String path) {
    return '配置文件不存在：$path';
  }

  @override
  String get errorInvalidName => '名称只能包含小写字母、数字与中划线，且以字母或数字开头结尾';

  @override
  String get errorReservedName => 'legacy 为保留名称';

  @override
  String get errorNameExists => '已存在同名隧道';

  @override
  String get errorRoutesRequired => '至少需要一条路由';

  @override
  String get errorRouteIncomplete => '每条路由都需要填写域名与服务地址';

  @override
  String get errorServiceInvalid => '服务地址需以 http 开头';

  @override
  String get errorNotLoggedIn => '尚未登录 Cloudflare，请先在设置中登录';

  @override
  String errorCreateFailed(String detail) {
    return '创建失败：$detail';
  }

  @override
  String errorUuidParseFailed(String detail) {
    return '无法解析隧道 ID：$detail';
  }

  @override
  String errorValidateFailed(String detail) {
    return '配置校验失败：$detail';
  }

  @override
  String errorDeleteRemoteFailed(String detail) {
    return '云端删除失败：$detail';
  }

  @override
  String get errorLegacyNotDeletable => '默认配置不可删除，可在设置中打开其所在目录手动处理';

  @override
  String errorDownloadHttp(String detail) {
    return '请求失败（HTTP $detail）';
  }

  @override
  String get errorDownloadAssetMissing => '发布列表中找不到 windows-amd64 版本';

  @override
  String errorDownloadIncomplete(String detail) {
    return '下载不完整：$detail';
  }

  @override
  String get errorLoginIncomplete => '登录未完成，请重试';

  @override
  String errorAutostartFailed(String detail) {
    return '写入注册表失败：$detail';
  }

  @override
  String get errorAlreadyInstalled => '当前已经在安装目录中运行';

  @override
  String startedToast(String name) {
    return '已启动 $name';
  }

  @override
  String stoppedToast(String name) {
    return '已停止 $name';
  }

  @override
  String get lastErrorLabel => '最近错误';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '还原';

  @override
  String get windowClose => '关闭';

  @override
  String settingsUiScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String settingsFontScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String get settingsDensityHelp => '仅影响垂直节奏，不改变字号与组件高度。';

  @override
  String get settingsScaleHelp => '80%–150%，只影响布局间距与容器尺寸。';

  @override
  String get settingsFontScaleHelp => '80%–200%，只影响文字大小。';

  @override
  String get settingsInstallNotInstalled => '当前从构建目录运行，可安装到本机以获得开始菜单入口与稳定自启路径。';

  @override
  String errorInstallFailed(String detail) {
    return '安装失败：$detail';
  }

  @override
  String errorUninstallFailed(String detail) {
    return '卸载失败：$detail';
  }

  @override
  String errorOpenDirectory(String detail) {
    return '无法打开目录：$detail';
  }

  @override
  String get loginInProgress => '登录中，请在浏览器完成授权…';

  @override
  String get deleteRemoteHelp =>
      '勾选后将调用 cloudflared tunnel delete 从云端删除，失败时本地文件保留。';

  @override
  String get editorRoutesHint => '每条路由需填写域名与服务地址，服务地址以 http:// 或 https:// 开头。';

  @override
  String get infoUuidEmpty => '—';

  @override
  String get statusStarting => '启动中';

  @override
  String get statusStopping => '停止中';

  @override
  String settingsAutostartFailed(String detail) {
    return '开机自启操作失败：$detail';
  }
}
