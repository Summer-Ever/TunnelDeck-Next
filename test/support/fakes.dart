import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/storage/app_logger.dart';
import 'package:tunnel_deck_app/core/storage/paths.dart';
import 'package:tunnel_deck_app/core/storage/settings_store.dart';
import 'package:tunnel_deck_app/core/system/system_services.dart';

/// Scriptable [ProcessGateway]: tests enqueue command results by matcher.
class FakeProcessGateway implements ProcessGateway {
  final List<List<String>> commands = [];
  final List<String> started = [];
  final List<int> killed = [];
  List<int> externalPids = const [];
  @override
  final Set<int> helperPids = {};
  CliResult Function(List<String> command)? responder;
  final List<FakeTunnelHandle> handles = [];

  FakeProcessGateway({this.responder});

  @override
  Future<CliResult> run(List<String> command, {Duration timeout = const Duration(seconds: 15)}) async {
    commands.add(command);
    return responder?.call(command) ?? const CliResult(0, '');
  }

  @override
  Future<TunnelProcessHandle> startTunnel({
    required String executable,
    required List<String> arguments,
    required String logPath,
    required void Function(String line) onLine,
    required void Function(int exitCode) onExit,
  }) async {
    started.add([executable, ...arguments].join(' '));
    final handle = FakeTunnelHandle(pid: 4000 + handles.length, onLine: onLine, onExit: onExit);
    handles.add(handle);
    return handle;
  }

  @override
  Future<void> killTree(int pid) async => killed.add(pid);

  @override
  Future<List<int>> listCloudflaredPids() async =>
      externalPids.where((pid) => !killed.contains(pid)).toList();

  @override
  Future<void> startDetached(List<String> command) async => commands.add(command);
}

class FakeTunnelHandle implements TunnelProcessHandle {
  FakeTunnelHandle({required this.pid, required this.onLine, required this.onExit});

  @override
  final int pid;
  final void Function(String line) onLine;
  final void Function(int exitCode) onExit;
  bool killed = false;

  void emitLine(String line) => onLine(line);
  void exit(int code) => onExit(code);

  @override
  Future<void> kill() async => killed = true;
}

class FakeAutostartService implements AutostartService {
  FakeAutostartService({this.enabled = false});

  bool enabled;
  String? executable;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> enable(String executable) async {
    enabled = true;
    this.executable = executable;
  }

  @override
  Future<void> disable() async => enabled = false;

  @override
  Future<void> rewriteIfEnabled(String executable) async {
    if (enabled) this.executable = executable;
  }
}

class FakeInstallerService implements InstallerService {
  FakeInstallerService({this.installed = false});

  bool installed;
  int installs = 0;
  int uninstalls = 0;
  bool? lastPurge;
  bool failUninstall = false;

  @override
  Future<bool> isInstalled() async => installed;

  @override
  Future<void> install({required String runningExe, required String autostartExe}) async {
    installs++;
    installed = true;
  }

  @override
  Future<void> uninstall({
    required String runningExe,
    required Future<void> Function() stopTunnels,
    required bool purgeData,
    required String dataDir,
    required String installDir,
    required String startMenuShortcut,
    required String uninstallScript,
  }) async {
    if (failUninstall) throw StateError('uninstall failed');
    uninstalls++;
    lastPurge = purgeData;
    await stopTunnels();
  }
}

class FakeSingleInstanceService implements SingleInstanceService {
  bool primary = true;
  bool released = false;

  @override
  Future<bool> acquire({required void Function() onShow}) async => primary;

  @override
  Future<void> release() async => released = true;
}

class FakeShellService implements ShellService {
  final List<String> opened = [];

  @override
  Future<void> openDirectory(String path) async => opened.add(path);
}

class FakeTrayService implements TrayService {
  String? tooltip;
  List<TrayMenuItem> menu = const [];
  void Function()? onShowWindow;
  void Function(String key)? onMenuSelected;
  int inits = 0;
  int updates = 0;
  int destroys = 0;

  @override
  Future<void> initialize({
    required String tooltip,
    required List<TrayMenuItem> menu,
    required void Function() onShowWindow,
    required void Function(String key) onMenuSelected,
  }) async {
    inits++;
    this.tooltip = tooltip;
    this.menu = menu;
    this.onShowWindow = onShowWindow;
    this.onMenuSelected = onMenuSelected;
  }

  @override
  Future<void> update({
    required String tooltip,
    required List<TrayMenuItem> menu,
    void Function(String key)? onMenuSelected,
  }) async {
    updates++;
    this.tooltip = tooltip;
    this.menu = menu;
    if (onMenuSelected != null) this.onMenuSelected = onMenuSelected;
  }

  @override
  Future<void> destroy() async => destroys++;
}

class FakeWindowService implements WindowService {
  bool visible = true;
  bool maximized = false;
  bool destroyed = false;
  bool hiddenOnStart = false;
  double? minWidth;
  double? minHeight;
  FutureOr<void> Function()? closeHandler;
  int shows = 0;
  int hides = 0;

  @override
  Future<void> initialize({required bool startHidden}) async => hiddenOnStart = startHidden;

  @override
  Future<void> showAndFocus() async {
    shows++;
    visible = true;
  }

  @override
  Future<void> hide() async {
    hides++;
    visible = false;
  }

  @override
  Future<void> minimize() async {}

  @override
  Future<void> toggleMaximize() async => maximized = !maximized;

  @override
  Future<bool> isMaximized() async => maximized;

  @override
  Future<void> setMinimumSize(double width, double height) async {
    minWidth = width;
    minHeight = height;
  }

  @override
  Future<void> close() async => closeHandler?.call();

  @override
  Future<void> destroy() async => destroyed = true;

  @override
  void setCloseHandler(FutureOr<void> Function() handler) => closeHandler = handler;
}

/// A self-contained temp environment: paths, store, logger and gateway.
class TestEnv {
  TestEnv._(this.root, this.paths, this.gateway, this.logger, this.store);

  final Directory root;
  final AppPaths paths;
  FakeProcessGateway gateway;
  final AppLogger logger;
  final SettingsStore store;

  static Future<TestEnv> create({FakeProcessGateway? gateway}) async {
    final root = await Directory.systemTemp.createTemp('tunneldeck_test_');
    final paths = AppPaths(
      dataDir: p.join(root.path, 'data'),
      cloudflaredHome: p.join(root.path, 'cloudflared'),
      installDir: p.join(root.path, 'install'),
      startMenuDir: p.join(root.path, 'startmenu'),
      localAppData: root.path,
      tempDir: p.join(root.path, 'temp'),
    );
    await paths.ensureDirectories();
    await Directory(paths.cloudflaredHome).create(recursive: true);
    await Directory(paths.installDir).create(recursive: true);
    await Directory(paths.startMenuDir).create(recursive: true);
    await Directory(paths.tempDir).create(recursive: true);
    final gatewayFake = gateway ?? FakeProcessGateway();
    final logger = AppLogger(paths.appLogFile);
    final store = SettingsStore(paths.settingsFile, paths.metaFile, logger);
    return TestEnv._(root, paths, gatewayFake, logger, store);
  }

  void writeCloudflared() => File(paths.bundledCloudflared).writeAsStringSync('fake');
  void writeCert() => File(paths.certFile).writeAsStringSync('cert');

  Future<void> dispose() async {
    try {
      await root.delete(recursive: true);
    } catch (_) {}
  }
}
