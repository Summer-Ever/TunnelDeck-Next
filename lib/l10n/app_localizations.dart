import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'TunnelDeck'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In zh, this message translates to:
  /// **'Cloudflare Tunnel 管理面板'**
  String get appTagline;

  /// No description provided for @navTunnels.
  ///
  /// In zh, this message translates to:
  /// **'隧道'**
  String get navTunnels;

  /// No description provided for @navSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get navSettings;

  /// No description provided for @sidebarRuntime.
  ///
  /// In zh, this message translates to:
  /// **'运行时'**
  String get sidebarRuntime;

  /// No description provided for @runtimeReady.
  ///
  /// In zh, this message translates to:
  /// **'cloudflared {version}'**
  String runtimeReady(String version);

  /// No description provided for @runtimeNoVersion.
  ///
  /// In zh, this message translates to:
  /// **'cloudflared 可用'**
  String get runtimeNoVersion;

  /// No description provided for @runtimeNotReady.
  ///
  /// In zh, this message translates to:
  /// **'未找到 cloudflared'**
  String get runtimeNotReady;

  /// No description provided for @statusRunning.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get statusRunning;

  /// No description provided for @statusStopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止'**
  String get statusStopped;

  /// No description provided for @actionRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get actionRefresh;

  /// No description provided for @actionNewTunnel.
  ///
  /// In zh, this message translates to:
  /// **'新建隧道'**
  String get actionNewTunnel;

  /// No description provided for @actionStart.
  ///
  /// In zh, this message translates to:
  /// **'启动'**
  String get actionStart;

  /// No description provided for @actionStop.
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get actionStop;

  /// No description provided for @actionLogs.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get actionLogs;

  /// No description provided for @actionInfo.
  ///
  /// In zh, this message translates to:
  /// **'信息'**
  String get actionInfo;

  /// No description provided for @actionEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get actionDelete;

  /// No description provided for @actionSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get actionCancel;

  /// No description provided for @actionClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get actionConfirm;

  /// No description provided for @actionRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get actionRetry;

  /// No description provided for @actionCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get actionCopy;

  /// No description provided for @actionClear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get actionClear;

  /// No description provided for @actionPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get actionResume;

  /// No description provided for @actionApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get actionApply;

  /// No description provided for @actionOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get actionOpen;

  /// No description provided for @actionMore.
  ///
  /// In zh, this message translates to:
  /// **'更多操作'**
  String get actionMore;

  /// No description provided for @copiedToClipboard.
  ///
  /// In zh, this message translates to:
  /// **'已复制到剪贴板'**
  String get copiedToClipboard;

  /// No description provided for @tunnelsTitle.
  ///
  /// In zh, this message translates to:
  /// **'隧道'**
  String get tunnelsTitle;

  /// No description provided for @tunnelsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'集中管理本机的 Cloudflare Tunnel，实时掌握运行状态与路由。'**
  String get tunnelsSubtitle;

  /// No description provided for @statTotal.
  ///
  /// In zh, this message translates to:
  /// **'隧道总数'**
  String get statTotal;

  /// No description provided for @statRunning.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get statRunning;

  /// No description provided for @statRoutes.
  ///
  /// In zh, this message translates to:
  /// **'域名映射'**
  String get statRoutes;

  /// No description provided for @emptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有隧道'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In zh, this message translates to:
  /// **'创建第一条隧道，把本地服务通过 Cloudflare 安全暴露到公网。'**
  String get emptyBody;

  /// No description provided for @createFirstTunnel.
  ///
  /// In zh, this message translates to:
  /// **'新建第一条隧道'**
  String get createFirstTunnel;

  /// No description provided for @defaultConfigName.
  ///
  /// In zh, this message translates to:
  /// **'默认配置'**
  String get defaultConfigName;

  /// No description provided for @localConfig.
  ///
  /// In zh, this message translates to:
  /// **'本地配置'**
  String get localConfig;

  /// No description provided for @noRoutes.
  ///
  /// In zh, this message translates to:
  /// **'无路由'**
  String get noRoutes;

  /// No description provided for @moreRoutes.
  ///
  /// In zh, this message translates to:
  /// **'还有 {count} 条'**
  String moreRoutes(int count);

  /// No description provided for @autoStartLabel.
  ///
  /// In zh, this message translates to:
  /// **'自启'**
  String get autoStartLabel;

  /// No description provided for @autoStartTooltip.
  ///
  /// In zh, this message translates to:
  /// **'应用启动时自动运行该隧道'**
  String get autoStartTooltip;

  /// No description provided for @uptimeSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{n} 秒'**
  String uptimeSeconds(int n);

  /// No description provided for @uptimeMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{n} 分钟'**
  String uptimeMinutes(int n);

  /// No description provided for @uptimeHoursMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{h} 小时 {m} 分'**
  String uptimeHoursMinutes(int h, int m);

  /// No description provided for @uptimeDaysHours.
  ///
  /// In zh, this message translates to:
  /// **'{d} 天 {h} 小时'**
  String uptimeDaysHours(int d, int h);

  /// No description provided for @connectionsCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条连接'**
  String connectionsCount(int n);

  /// No description provided for @pidLabel.
  ///
  /// In zh, this message translates to:
  /// **'PID {pid}'**
  String pidLabel(int pid);

  /// No description provided for @uuidLabel.
  ///
  /// In zh, this message translates to:
  /// **'ID {uuid}'**
  String uuidLabel(String uuid);

  /// No description provided for @missingCloudflaredTitle.
  ///
  /// In zh, this message translates to:
  /// **'未找到 cloudflared'**
  String get missingCloudflaredTitle;

  /// No description provided for @missingCloudflaredBody.
  ///
  /// In zh, this message translates to:
  /// **'无法启动或创建隧道。请先在设置中下载 cloudflared。'**
  String get missingCloudflaredBody;

  /// No description provided for @goToSettings.
  ///
  /// In zh, this message translates to:
  /// **'前往设置'**
  String get goToSettings;

  /// No description provided for @externalTitle.
  ///
  /// In zh, this message translates to:
  /// **'检测到 {count} 个外部 cloudflared 进程'**
  String externalTitle(int count);

  /// No description provided for @externalBody.
  ///
  /// In zh, this message translates to:
  /// **'这些进程不受 TunnelDeck 管理，仅作提示。'**
  String get externalBody;

  /// No description provided for @refreshDone.
  ///
  /// In zh, this message translates to:
  /// **'已刷新'**
  String get refreshDone;

  /// No description provided for @refreshFailed.
  ///
  /// In zh, this message translates to:
  /// **'刷新失败：{error}'**
  String refreshFailed(String error);

  /// No description provided for @operationFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败：{error}'**
  String operationFailed(String error);

  /// No description provided for @editorCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建隧道'**
  String get editorCreateTitle;

  /// No description provided for @editorEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑隧道'**
  String get editorEditTitle;

  /// No description provided for @editorNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'隧道名称'**
  String get editorNameLabel;

  /// No description provided for @editorNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 my-app'**
  String get editorNameHint;

  /// No description provided for @editorNameHelp.
  ///
  /// In zh, this message translates to:
  /// **'只能包含小写字母、数字与中划线，以字母或数字开头结尾。'**
  String get editorNameHelp;

  /// No description provided for @editorRoutesLabel.
  ///
  /// In zh, this message translates to:
  /// **'域名路由'**
  String get editorRoutesLabel;

  /// No description provided for @editorRoutesHelp.
  ///
  /// In zh, this message translates to:
  /// **'域名需已在 Cloudflare 托管；服务地址示例 http://localhost:8080。'**
  String get editorRoutesHelp;

  /// No description provided for @editorHostnameLabel.
  ///
  /// In zh, this message translates to:
  /// **'域名'**
  String get editorHostnameLabel;

  /// No description provided for @editorHostnameHint.
  ///
  /// In zh, this message translates to:
  /// **'app.example.com'**
  String get editorHostnameHint;

  /// No description provided for @editorServiceLabel.
  ///
  /// In zh, this message translates to:
  /// **'服务地址'**
  String get editorServiceLabel;

  /// No description provided for @editorServiceHint.
  ///
  /// In zh, this message translates to:
  /// **'http://localhost:8080'**
  String get editorServiceHint;

  /// No description provided for @editorAddRoute.
  ///
  /// In zh, this message translates to:
  /// **'添加路由'**
  String get editorAddRoute;

  /// No description provided for @editorRemoveRoute.
  ///
  /// In zh, this message translates to:
  /// **'移除该路由'**
  String get editorRemoveRoute;

  /// No description provided for @editorAutoDns.
  ///
  /// In zh, this message translates to:
  /// **'自动创建 DNS 记录'**
  String get editorAutoDns;

  /// No description provided for @editorAutoDnsHelp.
  ///
  /// In zh, this message translates to:
  /// **'使用 cloudflared tunnel route dns 为每条路由创建记录。'**
  String get editorAutoDnsHelp;

  /// No description provided for @editorCreate.
  ///
  /// In zh, this message translates to:
  /// **'创建隧道'**
  String get editorCreate;

  /// No description provided for @editorSaveChanges.
  ///
  /// In zh, this message translates to:
  /// **'保存更改'**
  String get editorSaveChanges;

  /// No description provided for @editorCreated.
  ///
  /// In zh, this message translates to:
  /// **'隧道已创建'**
  String get editorCreated;

  /// No description provided for @editorSaved.
  ///
  /// In zh, this message translates to:
  /// **'配置已保存'**
  String get editorSaved;

  /// No description provided for @editorRoutesRequired.
  ///
  /// In zh, this message translates to:
  /// **'至少需要一条路由'**
  String get editorRoutesRequired;

  /// No description provided for @editorRouteIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'每条路由都需要填写域名与服务地址'**
  String get editorRouteIncomplete;

  /// No description provided for @editorServiceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'服务地址需以 http:// 或 https:// 开头'**
  String get editorServiceInvalid;

  /// No description provided for @editorLegacyNotice.
  ///
  /// In zh, this message translates to:
  /// **'这是 cloudflared 的默认配置（~/.cloudflared/config.yml）。保存会直接写入该文件，并保留其中的其他字段。'**
  String get editorLegacyNotice;

  /// No description provided for @editorNameInvalid.
  ///
  /// In zh, this message translates to:
  /// **'名称只能包含小写字母、数字与中划线，且以字母或数字开头结尾'**
  String get editorNameInvalid;

  /// No description provided for @editorNameReserved.
  ///
  /// In zh, this message translates to:
  /// **'该名称为保留名称'**
  String get editorNameReserved;

  /// No description provided for @editorNameExists.
  ///
  /// In zh, this message translates to:
  /// **'已存在同名隧道'**
  String get editorNameExists;

  /// No description provided for @editorNotLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'尚未登录 Cloudflare，请先在设置中点击「登录 Cloudflare」'**
  String get editorNotLoggedIn;

  /// No description provided for @editorSaving.
  ///
  /// In zh, this message translates to:
  /// **'保存中…'**
  String get editorSaving;

  /// No description provided for @logsTitle.
  ///
  /// In zh, this message translates to:
  /// **'运行日志 · {name}'**
  String logsTitle(String name);

  /// No description provided for @logsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get logsEmpty;

  /// No description provided for @logsLive.
  ///
  /// In zh, this message translates to:
  /// **'每 2 秒自动刷新'**
  String get logsLive;

  /// No description provided for @logsPaused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停自动刷新'**
  String get logsPaused;

  /// No description provided for @logsCleared.
  ///
  /// In zh, this message translates to:
  /// **'日志已清空'**
  String get logsCleared;

  /// No description provided for @infoTitle.
  ///
  /// In zh, this message translates to:
  /// **'隧道信息'**
  String get infoTitle;

  /// No description provided for @infoName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get infoName;

  /// No description provided for @infoId.
  ///
  /// In zh, this message translates to:
  /// **'ID'**
  String get infoId;

  /// No description provided for @infoType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get infoType;

  /// No description provided for @infoTypeManaged.
  ///
  /// In zh, this message translates to:
  /// **'TunnelDeck 托管'**
  String get infoTypeManaged;

  /// No description provided for @infoTypeLegacy.
  ///
  /// In zh, this message translates to:
  /// **'本地默认配置'**
  String get infoTypeLegacy;

  /// No description provided for @infoStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get infoStatus;

  /// No description provided for @infoStatusRunning.
  ///
  /// In zh, this message translates to:
  /// **'运行中（PID {pid}）'**
  String infoStatusRunning(int pid);

  /// No description provided for @infoStartedAt.
  ///
  /// In zh, this message translates to:
  /// **'启动时间'**
  String get infoStartedAt;

  /// No description provided for @infoConnections.
  ///
  /// In zh, this message translates to:
  /// **'云端连接'**
  String get infoConnections;

  /// No description provided for @infoConfigFile.
  ///
  /// In zh, this message translates to:
  /// **'配置文件'**
  String get infoConfigFile;

  /// No description provided for @infoCredentialsFile.
  ///
  /// In zh, this message translates to:
  /// **'凭据文件'**
  String get infoCredentialsFile;

  /// No description provided for @infoLogFile.
  ///
  /// In zh, this message translates to:
  /// **'日志文件'**
  String get infoLogFile;

  /// No description provided for @infoCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制信息'**
  String get infoCopy;

  /// No description provided for @emptyValue.
  ///
  /// In zh, this message translates to:
  /// **'—'**
  String get emptyValue;

  /// No description provided for @deleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除隧道'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In zh, this message translates to:
  /// **'将停止该隧道并删除本地配置、日志与元数据，此操作不可撤销。'**
  String get deleteBody;

  /// No description provided for @deleteRemote.
  ///
  /// In zh, this message translates to:
  /// **'同时从 Cloudflare 云端删除该隧道'**
  String get deleteRemote;

  /// No description provided for @deleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get deleteConfirm;

  /// No description provided for @deleteDone.
  ///
  /// In zh, this message translates to:
  /// **'已删除 {name}'**
  String deleteDone(String name);

  /// No description provided for @quitTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出 TunnelDeck'**
  String get quitTitle;

  /// No description provided for @quitBody.
  ///
  /// In zh, this message translates to:
  /// **'退出后，由 TunnelDeck 启动的隧道都会停止。确定要退出吗？'**
  String get quitBody;

  /// No description provided for @quitConfirm.
  ///
  /// In zh, this message translates to:
  /// **'停止并退出'**
  String get quitConfirm;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'调整外观、启动行为与 cloudflared 运行时。'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeMode.
  ///
  /// In zh, this message translates to:
  /// **'主题模式'**
  String get settingsThemeMode;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get settingsThemeDark;

  /// No description provided for @settingsUiScale.
  ///
  /// In zh, this message translates to:
  /// **'界面缩放'**
  String get settingsUiScale;

  /// No description provided for @settingsFontScale.
  ///
  /// In zh, this message translates to:
  /// **'字体缩放'**
  String get settingsFontScale;

  /// No description provided for @settingsDensity.
  ///
  /// In zh, this message translates to:
  /// **'内容密度'**
  String get settingsDensity;

  /// No description provided for @settingsDensityCompact.
  ///
  /// In zh, this message translates to:
  /// **'紧凑'**
  String get settingsDensityCompact;

  /// No description provided for @settingsDensityStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get settingsDensityStandard;

  /// No description provided for @settingsDensityComfortable.
  ///
  /// In zh, this message translates to:
  /// **'宽松'**
  String get settingsDensityComfortable;

  /// No description provided for @settingsGeneral.
  ///
  /// In zh, this message translates to:
  /// **'常规'**
  String get settingsGeneral;

  /// No description provided for @settingsCloseToTray.
  ///
  /// In zh, this message translates to:
  /// **'关闭窗口时最小化到托盘'**
  String get settingsCloseToTray;

  /// No description provided for @settingsCloseToTrayHelp.
  ///
  /// In zh, this message translates to:
  /// **'关闭后点击窗口关闭按钮将询问是否退出。'**
  String get settingsCloseToTrayHelp;

  /// No description provided for @settingsAutostart.
  ///
  /// In zh, this message translates to:
  /// **'开机自启'**
  String get settingsAutostart;

  /// No description provided for @settingsAutostartLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在读取开机自启状态…'**
  String get settingsAutostartLoading;

  /// No description provided for @settingsAutostartNotInstalled.
  ///
  /// In zh, this message translates to:
  /// **'当前从构建目录运行，建议先安装到本机再开启自启。'**
  String get settingsAutostartNotInstalled;

  /// No description provided for @settingsAutostartOn.
  ///
  /// In zh, this message translates to:
  /// **'已开启开机自启'**
  String get settingsAutostartOn;

  /// No description provided for @settingsAutostartOff.
  ///
  /// In zh, this message translates to:
  /// **'已关闭开机自启'**
  String get settingsAutostartOff;

  /// No description provided for @settingsStartOnLaunch.
  ///
  /// In zh, this message translates to:
  /// **'启动时自动运行隧道'**
  String get settingsStartOnLaunch;

  /// No description provided for @settingsStartOnLaunchHelp.
  ///
  /// In zh, this message translates to:
  /// **'仅启动已标记「自启」的隧道。'**
  String get settingsStartOnLaunchHelp;

  /// No description provided for @settingsRuntime.
  ///
  /// In zh, this message translates to:
  /// **'cloudflared 运行时'**
  String get settingsRuntime;

  /// No description provided for @settingsPath.
  ///
  /// In zh, this message translates to:
  /// **'可执行文件'**
  String get settingsPath;

  /// No description provided for @settingsVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get settingsVersion;

  /// No description provided for @settingsSource.
  ///
  /// In zh, this message translates to:
  /// **'来源'**
  String get settingsSource;

  /// No description provided for @settingsLoginState.
  ///
  /// In zh, this message translates to:
  /// **'登录状态'**
  String get settingsLoginState;

  /// No description provided for @settingsLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'已登录 Cloudflare'**
  String get settingsLoggedIn;

  /// No description provided for @settingsNotLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'未登录 Cloudflare'**
  String get settingsNotLoggedIn;

  /// No description provided for @settingsSourceCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义路径'**
  String get settingsSourceCustom;

  /// No description provided for @settingsSourceBundled.
  ///
  /// In zh, this message translates to:
  /// **'应用内下载'**
  String get settingsSourceBundled;

  /// No description provided for @settingsSourceUserDir.
  ///
  /// In zh, this message translates to:
  /// **'~/.cloudflared'**
  String get settingsSourceUserDir;

  /// No description provided for @settingsSourcePath.
  ///
  /// In zh, this message translates to:
  /// **'系统 PATH'**
  String get settingsSourcePath;

  /// No description provided for @settingsSourceMissing.
  ///
  /// In zh, this message translates to:
  /// **'未找到'**
  String get settingsSourceMissing;

  /// No description provided for @settingsDownload.
  ///
  /// In zh, this message translates to:
  /// **'下载 cloudflared'**
  String get settingsDownload;

  /// No description provided for @settingsUpdate.
  ///
  /// In zh, this message translates to:
  /// **'更新 cloudflared'**
  String get settingsUpdate;

  /// No description provided for @settingsDownloading.
  ///
  /// In zh, this message translates to:
  /// **'下载中 {percent}%'**
  String settingsDownloading(int percent);

  /// No description provided for @settingsDownloadDone.
  ///
  /// In zh, this message translates to:
  /// **'cloudflared 已下载并启用'**
  String get settingsDownloadDone;

  /// No description provided for @settingsLoginButton.
  ///
  /// In zh, this message translates to:
  /// **'登录 Cloudflare'**
  String get settingsLoginButton;

  /// No description provided for @settingsLoginDone.
  ///
  /// In zh, this message translates to:
  /// **'已登录 Cloudflare'**
  String get settingsLoginDone;

  /// No description provided for @settingsLoginFailed.
  ///
  /// In zh, this message translates to:
  /// **'登录未完成，请重试'**
  String get settingsLoginFailed;

  /// No description provided for @settingsSpecifyPath.
  ///
  /// In zh, this message translates to:
  /// **'指定路径'**
  String get settingsSpecifyPath;

  /// No description provided for @settingsRedetect.
  ///
  /// In zh, this message translates to:
  /// **'重新检测'**
  String get settingsRedetect;

  /// No description provided for @settingsRedetected.
  ///
  /// In zh, this message translates to:
  /// **'已重新检测'**
  String get settingsRedetected;

  /// No description provided for @settingsApp.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get settingsApp;

  /// No description provided for @settingsInstall.
  ///
  /// In zh, this message translates to:
  /// **'安装到本机'**
  String get settingsInstall;

  /// No description provided for @settingsInstalled.
  ///
  /// In zh, this message translates to:
  /// **'已安装到本机'**
  String get settingsInstalled;

  /// No description provided for @settingsInstallDone.
  ///
  /// In zh, this message translates to:
  /// **'安装完成，可从开始菜单启动'**
  String get settingsInstallDone;

  /// No description provided for @settingsInstallConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'安装到本机'**
  String get settingsInstallConfirmTitle;

  /// No description provided for @settingsInstallConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'将程序复制到 %LOCALAPPDATA%\\Programs\\TunnelDeck，并创建开始菜单快捷方式与卸载项。'**
  String get settingsInstallConfirmBody;

  /// No description provided for @settingsOpenDataDir.
  ///
  /// In zh, this message translates to:
  /// **'打开数据目录'**
  String get settingsOpenDataDir;

  /// No description provided for @settingsOpenConfigDir.
  ///
  /// In zh, this message translates to:
  /// **'打开配置目录'**
  String get settingsOpenConfigDir;

  /// No description provided for @settingsOpenLogDir.
  ///
  /// In zh, this message translates to:
  /// **'打开日志目录'**
  String get settingsOpenLogDir;

  /// No description provided for @settingsUninstall.
  ///
  /// In zh, this message translates to:
  /// **'卸载 TunnelDeck'**
  String get settingsUninstall;

  /// No description provided for @settingsAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get settingsAbout;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In zh, this message translates to:
  /// **'v1.0.1 · Flutter Windows · 本地管理模式'**
  String get settingsAboutVersion;

  /// No description provided for @settingsAboutBody.
  ///
  /// In zh, this message translates to:
  /// **'直接管理 cloudflared 本地配置（config.yml 与凭据文件），不依赖 Zero Trust 远程管理。应用退出时会停止它启动的所有隧道。'**
  String get settingsAboutBody;

  /// No description provided for @versionUnknown.
  ///
  /// In zh, this message translates to:
  /// **'版本未知'**
  String get versionUnknown;

  /// No description provided for @notSet.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get notSet;

  /// No description provided for @uninstallTitle.
  ///
  /// In zh, this message translates to:
  /// **'卸载 TunnelDeck'**
  String get uninstallTitle;

  /// No description provided for @uninstallBody.
  ///
  /// In zh, this message translates to:
  /// **'将从本机移除程序、开始菜单快捷方式与注册表项；卸载会停止所有正在运行的隧道；程序目录将在应用退出后自动删除。'**
  String get uninstallBody;

  /// No description provided for @uninstallPurge.
  ///
  /// In zh, this message translates to:
  /// **'同时删除所有隧道配置、日志与设置（不可恢复）'**
  String get uninstallPurge;

  /// No description provided for @uninstallConfirm.
  ///
  /// In zh, this message translates to:
  /// **'卸载'**
  String get uninstallConfirm;

  /// No description provided for @uninstallNotInstalled.
  ///
  /// In zh, this message translates to:
  /// **'当前不是从安装目录运行，无需卸载'**
  String get uninstallNotInstalled;

  /// No description provided for @uninstallAlreadyInstalled.
  ///
  /// In zh, this message translates to:
  /// **'当前已经在安装目录中运行'**
  String get uninstallAlreadyInstalled;

  /// No description provided for @pathDialogTitle.
  ///
  /// In zh, this message translates to:
  /// **'cloudflared 路径'**
  String get pathDialogTitle;

  /// No description provided for @pathDialogLabel.
  ///
  /// In zh, this message translates to:
  /// **'可执行文件路径'**
  String get pathDialogLabel;

  /// No description provided for @pathDialogHelp.
  ///
  /// In zh, this message translates to:
  /// **'留空并应用可恢复自动查找。查找顺序：自定义路径 → 应用内下载 → ~/.cloudflared → 系统 PATH。'**
  String get pathDialogHelp;

  /// No description provided for @pathDialogClear.
  ///
  /// In zh, this message translates to:
  /// **'清除自定义'**
  String get pathDialogClear;

  /// No description provided for @trayOpenPanel.
  ///
  /// In zh, this message translates to:
  /// **'打开控制面板'**
  String get trayOpenPanel;

  /// No description provided for @trayNoTunnels.
  ///
  /// In zh, this message translates to:
  /// **'还没有隧道'**
  String get trayNoTunnels;

  /// No description provided for @trayQuit.
  ///
  /// In zh, this message translates to:
  /// **'退出 TunnelDeck'**
  String get trayQuit;

  /// No description provided for @trayTooltip.
  ///
  /// In zh, this message translates to:
  /// **'TunnelDeck · {running}/{total} 运行中'**
  String trayTooltip(int running, int total);

  /// No description provided for @trayToggleAutostart.
  ///
  /// In zh, this message translates to:
  /// **'开机自启'**
  String get trayToggleAutostart;

  /// No description provided for @errorGeneric.
  ///
  /// In zh, this message translates to:
  /// **'操作失败：{error}'**
  String errorGeneric(String error);

  /// No description provided for @errorCloudflaredMissing.
  ///
  /// In zh, this message translates to:
  /// **'未找到 cloudflared，请先在设置中下载'**
  String get errorCloudflaredMissing;

  /// No description provided for @errorConfigMissing.
  ///
  /// In zh, this message translates to:
  /// **'配置文件不存在：{path}'**
  String errorConfigMissing(String path);

  /// No description provided for @errorInvalidName.
  ///
  /// In zh, this message translates to:
  /// **'名称只能包含小写字母、数字与中划线，且以字母或数字开头结尾'**
  String get errorInvalidName;

  /// No description provided for @errorReservedName.
  ///
  /// In zh, this message translates to:
  /// **'legacy 为保留名称'**
  String get errorReservedName;

  /// No description provided for @errorNameExists.
  ///
  /// In zh, this message translates to:
  /// **'已存在同名隧道'**
  String get errorNameExists;

  /// No description provided for @errorRoutesRequired.
  ///
  /// In zh, this message translates to:
  /// **'至少需要一条路由'**
  String get errorRoutesRequired;

  /// No description provided for @errorRouteIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'每条路由都需要填写域名与服务地址'**
  String get errorRouteIncomplete;

  /// No description provided for @errorServiceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'服务地址需以 http 开头'**
  String get errorServiceInvalid;

  /// No description provided for @errorNotLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'尚未登录 Cloudflare，请先在设置中登录'**
  String get errorNotLoggedIn;

  /// No description provided for @errorCreateFailed.
  ///
  /// In zh, this message translates to:
  /// **'创建失败：{detail}'**
  String errorCreateFailed(String detail);

  /// No description provided for @errorUuidParseFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法解析隧道 ID：{detail}'**
  String errorUuidParseFailed(String detail);

  /// No description provided for @errorValidateFailed.
  ///
  /// In zh, this message translates to:
  /// **'配置校验失败：{detail}'**
  String errorValidateFailed(String detail);

  /// No description provided for @errorDeleteRemoteFailed.
  ///
  /// In zh, this message translates to:
  /// **'云端删除失败：{detail}'**
  String errorDeleteRemoteFailed(String detail);

  /// No description provided for @errorLegacyNotDeletable.
  ///
  /// In zh, this message translates to:
  /// **'默认配置不可删除，可在设置中打开其所在目录手动处理'**
  String get errorLegacyNotDeletable;

  /// No description provided for @errorDownloadHttp.
  ///
  /// In zh, this message translates to:
  /// **'请求失败（HTTP {detail}）'**
  String errorDownloadHttp(String detail);

  /// No description provided for @errorDownloadAssetMissing.
  ///
  /// In zh, this message translates to:
  /// **'发布列表中找不到 windows-amd64 版本'**
  String get errorDownloadAssetMissing;

  /// No description provided for @errorDownloadIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'下载不完整：{detail}'**
  String errorDownloadIncomplete(String detail);

  /// No description provided for @errorLoginIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'登录未完成，请重试'**
  String get errorLoginIncomplete;

  /// No description provided for @errorAutostartFailed.
  ///
  /// In zh, this message translates to:
  /// **'写入注册表失败：{detail}'**
  String errorAutostartFailed(String detail);

  /// No description provided for @errorAlreadyInstalled.
  ///
  /// In zh, this message translates to:
  /// **'当前已经在安装目录中运行'**
  String get errorAlreadyInstalled;

  /// No description provided for @startedToast.
  ///
  /// In zh, this message translates to:
  /// **'已启动 {name}'**
  String startedToast(String name);

  /// No description provided for @stoppedToast.
  ///
  /// In zh, this message translates to:
  /// **'已停止 {name}'**
  String stoppedToast(String name);

  /// No description provided for @lastErrorLabel.
  ///
  /// In zh, this message translates to:
  /// **'最近错误'**
  String get lastErrorLabel;

  /// No description provided for @windowMinimize.
  ///
  /// In zh, this message translates to:
  /// **'最小化'**
  String get windowMinimize;

  /// No description provided for @windowMaximize.
  ///
  /// In zh, this message translates to:
  /// **'最大化'**
  String get windowMaximize;

  /// No description provided for @windowRestore.
  ///
  /// In zh, this message translates to:
  /// **'还原'**
  String get windowRestore;

  /// No description provided for @windowClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get windowClose;

  /// No description provided for @settingsUiScaleValue.
  ///
  /// In zh, this message translates to:
  /// **'{percent}%'**
  String settingsUiScaleValue(int percent);

  /// No description provided for @settingsFontScaleValue.
  ///
  /// In zh, this message translates to:
  /// **'{percent}%'**
  String settingsFontScaleValue(int percent);

  /// No description provided for @settingsDensityHelp.
  ///
  /// In zh, this message translates to:
  /// **'仅影响垂直节奏，不改变字号与组件高度。'**
  String get settingsDensityHelp;

  /// No description provided for @settingsScaleHelp.
  ///
  /// In zh, this message translates to:
  /// **'80%–150%，只影响布局间距与容器尺寸。'**
  String get settingsScaleHelp;

  /// No description provided for @settingsFontScaleHelp.
  ///
  /// In zh, this message translates to:
  /// **'80%–200%，只影响文字大小。'**
  String get settingsFontScaleHelp;

  /// No description provided for @settingsInstallNotInstalled.
  ///
  /// In zh, this message translates to:
  /// **'当前从构建目录运行，可安装到本机以获得开始菜单入口与稳定自启路径。'**
  String get settingsInstallNotInstalled;

  /// No description provided for @errorInstallFailed.
  ///
  /// In zh, this message translates to:
  /// **'安装失败：{detail}'**
  String errorInstallFailed(String detail);

  /// No description provided for @errorUninstallFailed.
  ///
  /// In zh, this message translates to:
  /// **'卸载失败：{detail}'**
  String errorUninstallFailed(String detail);

  /// No description provided for @errorOpenDirectory.
  ///
  /// In zh, this message translates to:
  /// **'无法打开目录：{detail}'**
  String errorOpenDirectory(String detail);

  /// No description provided for @loginInProgress.
  ///
  /// In zh, this message translates to:
  /// **'登录中，请在浏览器完成授权…'**
  String get loginInProgress;

  /// No description provided for @deleteRemoteHelp.
  ///
  /// In zh, this message translates to:
  /// **'勾选后将调用 cloudflared tunnel delete 从云端删除，失败时本地文件保留。'**
  String get deleteRemoteHelp;

  /// No description provided for @editorRoutesHint.
  ///
  /// In zh, this message translates to:
  /// **'每条路由需填写域名与服务地址，服务地址以 http:// 或 https:// 开头。'**
  String get editorRoutesHint;

  /// No description provided for @infoUuidEmpty.
  ///
  /// In zh, this message translates to:
  /// **'—'**
  String get infoUuidEmpty;

  /// No description provided for @statusStarting.
  ///
  /// In zh, this message translates to:
  /// **'启动中'**
  String get statusStarting;

  /// No description provided for @statusStopping.
  ///
  /// In zh, this message translates to:
  /// **'停止中'**
  String get statusStopping;

  /// No description provided for @settingsAutostartFailed.
  ///
  /// In zh, this message translates to:
  /// **'开机自启操作失败：{detail}'**
  String settingsAutostartFailed(String detail);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
