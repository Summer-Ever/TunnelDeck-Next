import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../errors.dart';
import '../models/app_settings.dart';
import '../models/tunnel_config.dart';
import '../models/tunnel_route.dart';
import '../process/process_gateway.dart';
import '../runtime/cloudflared_downloader.dart';
import '../runtime/cloudflared_runtime.dart';
import '../storage/app_logger.dart';
import '../storage/paths.dart';
import '../storage/settings_store.dart';

export '../models/app_settings.dart' show TunnelInfo;

class TunnelInfoReport {
  const TunnelInfoReport({
    required this.name,
    required this.managed,
    required this.running,
    required this.pid,
    required this.startedAt,
    required this.connections,
    required this.configPath,
    required this.credentialsFile,
    required this.logPath,
    required this.uuid,
  });

  final String name;
  final bool managed;
  final bool running;
  final int? pid;
  final DateTime? startedAt;
  final int connections;
  final String configPath;
  final String credentialsFile;
  final String logPath;
  final String uuid;
}

/// Central controller: loads tunnels, runs processes, polls state, and
/// owns all tunnel lifecycle operations.
class TunnelManager extends ChangeNotifier {
  TunnelManager({
    required this.paths,
    required this.store,
    required this.gateway,
    required this.runtime,
    required this.logger,
    required this.settings,
    DateTime Function()? clock,
    this.pollingEnabled = true,
    CloudflaredDownloader Function()? downloaderFactory,
  }) : _clock = clock ?? DateTime.now,
       _downloaderFactory =
           downloaderFactory ??
           (() => CloudflaredDownloader(targetPath: paths.bundledCloudflared, runtime: runtime));

  final AppPaths paths;
  final SettingsStore store;
  final ProcessGateway gateway;
  final CloudflaredRuntime runtime;
  final AppLogger logger;
  AppSettings settings;
  final DateTime Function() _clock;
  final bool pollingEnabled;
  final CloudflaredDownloader Function() _downloaderFactory;

  List<TunnelInfo> _tunnels = const [];
  CloudflaredStatus _cloudflared = CloudflaredStatus.missing;
  bool _certExists = false;
  int _externalCount = 0;
  bool _initialized = false;
  bool _initializing = false;
  bool _disposed = false;
  int _tick = 0;
  Timer? _timer;
  final Set<String> _busy = {};
  final Map<String, TunnelProcessHandle> _processes = {};
  final Map<String, DateTime> _startedAt = {};
  final Map<String, String?> _lastError = {};
  final Map<String, int> _remoteConnections = {};

  List<TunnelInfo> get tunnels => List.unmodifiable(_tunnels);
  CloudflaredStatus get cloudflared => _cloudflared;
  bool get cloudflaredReady => _cloudflared.ready;
  String? get cloudflaredPath => _cloudflared.path;
  String? get cloudflaredVersion => _cloudflared.version;
  CloudflaredSource get cloudflaredSource => _cloudflared.source;
  bool get certExists => _certExists;
  int get externalCount => _externalCount;
  int get totalCount => _tunnels.length;
  int get runningCount => _tunnels.where((t) => t.running).length;
  int get routesCount => _tunnels.fold(0, (sum, t) => sum + t.routes.where((r) => !r.isCatchAll).length);
  bool get initialized => _initialized;
  bool isBusy(String id) => _busy.contains(id);

  TunnelInfo? tunnelById(String id) {
    for (final tunnel in _tunnels) {
      if (tunnel.id == id) return tunnel;
    }
    return null;
  }

  Future<void> initialize() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    try {
      await paths.ensureDirectories();
      await refreshCloudflared();
      await loadTunnels();
      await _checkCert();
      await _cleanupOrphanedProcesses();
      if (pollingEnabled && !_disposed) {
        _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
      }
      _initialized = true;
      _notify();
      unawaited(_refreshExternalCount());
      if (settings.startTunnelsOnLaunch) {
        unawaited(_autoStartMarkedTunnels());
      }
    } finally {
      _initializing = false;
    }
  }

  Future<void> refreshCloudflared() async {
    _cloudflared = await runtime.inspect(settings);
    _notify();
  }

  Future<void> refreshAll() async {
    await refreshCloudflared();
    await loadTunnels();
    await _checkCert();
    await _refreshExternalCount();
    _notify();
  }

  Future<void> loadTunnels() async {
    final metas = store.loadMeta();
    final result = <TunnelInfo>[];
    final keptMeta = <ManagedMeta>[];

    for (final meta in metas) {
      if (!File(meta.configFile).existsSync()) continue;
      final autoStart = meta.autoStart || (settings.tunnelAutoStart[meta.id] ?? false);
      try {
        final config = TunnelConfig.parse(File(meta.configFile).readAsStringSync());
        result.add(
          _buildInfo(
            id: meta.id,
            name: meta.name.isEmpty ? meta.id : meta.name,
            uuid: meta.uuid.isNotEmpty ? meta.uuid : config.uuidHint,
            configPath: meta.configFile,
            credentialsFile: config.credentialsFile ?? '',
            managed: true,
            routes: config.routes,
            autoStart: autoStart,
          ),
        );
      } catch (e) {
        result.add(
          _buildInfo(
            id: meta.id,
            name: meta.name.isEmpty ? meta.id : meta.name,
            uuid: meta.uuid,
            configPath: meta.configFile,
            credentialsFile: '',
            managed: true,
            routes: const [],
            autoStart: autoStart,
            lastError: '配置读取失败：$e',
          ),
        );
      }
      keptMeta.add(meta.copyWith(autoStart: autoStart));
    }

    // Auto-adopt yml files placed in the tunnels directory.
    final knownIds = keptMeta.map((m) => m.id).toSet();
    final dir = Directory(paths.tunnelsDir);
    if (dir.existsSync()) {
      final files = dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.yml')).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final id = p.basenameWithoutExtension(file.path);
        if (knownIds.contains(id)) continue;
        String uuid = '';
        List<TunnelRoute> routes = const [];
        String credentials = '';
        try {
          final config = TunnelConfig.parse(file.readAsStringSync());
          uuid = config.uuidHint;
          routes = config.routes;
          credentials = config.credentialsFile ?? '';
        } catch (e) {
          logger.warn('tunnels', '自动导入解析失败 $id: $e');
        }
        keptMeta.add(
          ManagedMeta(
            id: id,
            name: id,
            uuid: uuid,
            configFile: file.path,
            createdAt: _clock(),
            autoStart: settings.tunnelAutoStart[id] ?? false,
          ),
        );
        result.add(
          _buildInfo(
            id: id,
            name: id,
            uuid: uuid,
            configPath: file.path,
            credentialsFile: credentials,
            managed: true,
            routes: routes,
            autoStart: settings.tunnelAutoStart[id] ?? false,
          ),
        );
        knownIds.add(id);
      }
    }

    await store.saveMeta(keptMeta);

    final legacyConfig = File(paths.legacyConfigFile);
    if (legacyConfig.existsSync()) {
      try {
        final config = TunnelConfig.parse(legacyConfig.readAsStringSync());
        result.add(
          _buildInfo(
            id: 'legacy',
            name: 'legacy',
            uuid: config.uuidHint,
            configPath: legacyConfig.path,
            credentialsFile: config.credentialsFile ?? '',
            managed: false,
            routes: config.routes,
            autoStart: settings.tunnelAutoStart['legacy'] ?? false,
          ),
        );
      } catch (e) {
        result.add(
          _buildInfo(
            id: 'legacy',
            name: 'legacy',
            uuid: '',
            configPath: legacyConfig.path,
            credentialsFile: '',
            managed: false,
            routes: const [],
            autoStart: settings.tunnelAutoStart['legacy'] ?? false,
            lastError: '配置读取失败：$e',
          ),
        );
      }
    }

    _tunnels = result;
    _notify();
  }

  TunnelInfo _buildInfo({
    required String id,
    required String name,
    required String uuid,
    required String configPath,
    required String credentialsFile,
    required bool managed,
    required List<TunnelRoute> routes,
    required bool autoStart,
    String? lastError,
  }) {
    final process = _processes[id];
    return TunnelInfo(
      id: id,
      name: name,
      uuid: uuid,
      configPath: configPath,
      credentialsFile: credentialsFile,
      managed: managed,
      routes: routes,
      autoStart: autoStart,
      running: process != null,
      pid: process?.pid,
      startedAt: _startedAt[id],
      lastError: _lastError[id] ?? lastError,
      remoteConnections: _remoteConnections[id] ?? 0,
    );
  }

  Future<void> toggle(String id) async {
    final tunnel = tunnelById(id);
    if (tunnel == null) return;
    if (tunnel.running) {
      await stop(id);
    } else {
      await start(id);
    }
  }

  Future<void> start(String id) async {
    final tunnel = tunnelById(id);
    if (tunnel == null || tunnel.running || _busy.contains(id)) return;
    _busy.add(id);
    _notify();
    try {
      final exe = _cloudflared.path;
      if (exe == null) throw const TunnelException(ErrorCode.cloudflaredMissing);
      if (!File(tunnel.configPath).existsSync()) {
        throw TunnelException(ErrorCode.configMissing, detail: tunnel.configPath);
      }
      final logPath = paths.tunnelLog(id);
      _rotateLog(logPath);
      _appendSeparator(logPath, '--- ${_clock().toIso8601String()} 启动 ---');

      final process = await gateway.startTunnel(
        executable: exe,
        arguments: ['tunnel', '--config', tunnel.configPath, '--no-autoupdate', 'run'],
        logPath: logPath,
        onLine: (line) => _handleLine(id, line),
        onExit: (code) => _handleExit(id, code),
      );
      _processes[id] = process;
      _startedAt[id] = _clock();
      _lastError[id] = null;
      _updateTunnel(
        id,
        (t) => t.copyWith(running: true, pid: () => process.pid, startedAt: () => _startedAt[id], lastError: () => null),
      );
      logger.info('tunnel', '启动隧道 $id (pid ${process.pid})');
      if (pollingEnabled) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (!_disposed) _notify();
        });
      }
    } on TunnelException {
      if (_lastError[id] == null) {
        _updateTunnel(id, (t) => t.copyWith(running: false, pid: () => null, startedAt: () => null));
      }
      rethrow;
    } catch (e) {
      _lastError[id] = '启动失败：$e';
      _updateTunnel(id, (t) => t.copyWith(running: false, pid: () => null, startedAt: () => null, lastError: () => _lastError[id]));
      throw TunnelException(ErrorCode.startFailed, detail: '$e');
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  Future<void> stop(String id) async {
    final process = _processes[id];
    if (process == null) return;
    _busy.add(id);
    _notify();
    try {
      try {
        await gateway.killTree(process.pid);
      } catch (_) {}
      await process.kill();
      _processes.remove(id);
      _startedAt.remove(id);
      _appendSeparator(paths.tunnelLog(id), '--- ${_clock().toIso8601String()} 已停止 ---');
      _updateTunnel(id, (t) => t.copyWith(running: false, pid: () => null, startedAt: () => null));
      logger.info('tunnel', '停止隧道 $id');
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  Future<void> stopAll() async {
    final running = _processes.keys.toList();
    for (final id in running) {
      try {
        await stop(id);
      } catch (e) {
        logger.warn('tunnel', '停止 $id 失败：$e');
      }
    }
  }

  void _handleLine(String id, String line) {
    if (line.contains('Registered tunnel connection')) {
      if (_lastError[id] != null) {
        _lastError[id] = null;
        _updateTunnel(id, (t) => t.copyWith(lastError: () => null));
      }
      return;
    }
    final fatal = _matchFatal(line);
    if (fatal != null) {
      _lastError[id] = fatal;
      _updateTunnel(id, (t) => t.copyWith(lastError: () => fatal));
    }
  }

  static const _fatalKeywords = [
    'failed to run tunnel',
    'failed to start tunnel',
    'failed to create tunnel',
    'failed to parse',
    'failed to read config',
    'failed to load config',
    'unable to determine default configuration',
    'cannot determine tunnel id',
    'no tunnel credentials',
    'credentials file not found',
    'tunnel not found',
    'could not find tunnel',
    'is not a valid tunnel',
    'unauthorized',
    'invalid ingress',
    'error validating ingress',
    'cert.pem not found',
  ];

  static String? _matchFatal(String line) {
    final lower = line.toLowerCase();
    if (!_fatalKeywords.any(lower.contains)) return null;
    var cleaned = line.replaceFirst(RegExp(r'^\d{4}-\d{2}-\d{2}T\S+\s+\w+\s+'), '').trim();
    if (cleaned.length > 240) cleaned = '${cleaned.substring(0, 240)}…';
    return cleaned;
  }

  void _handleExit(String id, int code) {
    if (_processes[id] == null && !_initialized) {
      return;
    }
    _processes.remove(id);
    _startedAt.remove(id);
    _appendSeparator(paths.tunnelLog(id), '--- 进程退出 · code $code · ${_clock().toIso8601String()} ---');
    if (code != 0 && _lastError[id] == null) {
      _lastError[id] = '进程意外退出（代码 $code）';
    }
    _updateTunnel(
      id,
      (t) => t.copyWith(running: false, pid: () => null, startedAt: () => null, lastError: () => _lastError[id]),
    );
    _notify();
  }

  Future<void> setAutoStart(String id, bool value) async {
    final tunnel = tunnelById(id);
    if (tunnel == null) return;
    _updateTunnel(id, (t) => t.copyWith(autoStart: value));
    final autoStartMap = Map<String, bool>.from(settings.tunnelAutoStart)..[id] = value;
    settings = settings.copyWith(tunnelAutoStart: autoStartMap);
    await store.saveSettings(settings);
    if (tunnel.managed) {
      final meta = store.loadMeta();
      final updated = [
        for (final m in meta) m.id == id ? m.copyWith(autoStart: value) : m,
      ];
      await store.saveMeta(updated);
    }
    _notify();
  }

  Future<void> create(
    String name,
    List<TunnelRoute> routes, {
    bool autoDns = true,
  }) async {
    final exe = _cloudflared.path;
    if (exe == null) throw const TunnelException(ErrorCode.cloudflaredMissing);
    if (!_isValidName(name)) throw const TunnelException(ErrorCode.invalidName);
    if (name == 'legacy') throw const TunnelException(ErrorCode.reservedName);
    if (_tunnels.any((t) => t.id == name)) throw const TunnelException(ErrorCode.nameExists);
    _validateRoutes(routes);
    if (!_certExists) throw const TunnelException(ErrorCode.notLoggedIn);

    String? createdUuid;
    String? configPath;
    try {
      final createResult = await gateway.run(
        [exe, 'tunnel', 'create', name],
        timeout: const Duration(seconds: 90),
      );
      if (!createResult.ok) {
        throw TunnelException(ErrorCode.createFailed, detail: createResult.output.trim());
      }
      final uuid = _parseUuid(createResult.output);
      if (uuid == null) {
        throw TunnelException(ErrorCode.uuidParseFailed, detail: createResult.output.trim());
      }
      createdUuid = uuid;
      final credentials = paths.credentialsFile(uuid);
      configPath = paths.tunnelConfig(name);
      final content = TunnelConfig.render(
        tunnel: uuid,
        credentialsFile: credentials,
        routes: routes,
      );
      await File(configPath).writeAsString(content, flush: true);

      final validation = await gateway.run(
        [exe, '--config', configPath, 'tunnel', 'ingress', 'validate'],
        timeout: const Duration(seconds: 30),
      );
      if (!validation.ok) {
        throw TunnelException(ErrorCode.validateFailed, detail: validation.output.trim());
      }

      if (autoDns) {
        for (final route in routes) {
          if (route.hostname.isEmpty) continue;
          final dns = await gateway.run(
            [exe, 'tunnel', 'route', 'dns', name, route.hostname],
            timeout: const Duration(seconds: 60),
          );
          if (!dns.ok && !dns.output.toLowerCase().contains('already exists')) {
            logger.warn('tunnel', 'DNS 记录创建失败 ${route.hostname}: ${dns.output.trim()}');
          }
        }
      }

      final meta = store.loadMeta()
        ..add(
          ManagedMeta(
            id: name,
            name: name,
            uuid: uuid,
            configFile: configPath,
            createdAt: _clock(),
            autoStart: false,
          ),
        );
      await store.saveMeta(meta);
      await loadTunnels();
      logger.info('tunnel', '创建隧道 $name ($uuid)');
    } catch (e) {
      logger.warn('tunnel', '创建隧道失败，回滚：$e');
      if (configPath != null) {
        try {
          final file = File(configPath);
          if (file.existsSync()) await file.delete();
        } catch (_) {}
      }
      if (createdUuid != null) {
        try {
          await gateway.run([exe, 'tunnel', 'delete', '-f', createdUuid], timeout: const Duration(seconds: 60));
        } catch (_) {}
      }
      if (e is TunnelException) rethrow;
      throw TunnelException(ErrorCode.createFailed, detail: '$e');
    }
  }

  Future<void> update(String id, List<TunnelRoute> routes) async {
    final tunnel = tunnelById(id);
    if (tunnel == null) return;
    _validateRoutes(routes);
    final wasRunning = tunnel.running;
    if (wasRunning) await stop(id);

    final configFile = File(tunnel.configPath);
    final original = configFile.readAsStringSync();
    final parsed = TunnelConfig.parse(original);
    final content = TunnelConfig.render(
      tunnel: tunnel.uuid.isNotEmpty ? tunnel.uuid : (parsed.tunnel ?? tunnel.id),
      credentialsFile: parsed.credentialsFile ?? (tunnel.credentialsFile.isEmpty ? null : tunnel.credentialsFile),
      routes: routes,
      extraTopLevel: parsed.extraTopLevel,
      catchAllService: parsed.catchAllService,
    );
    final tmp = File('${tunnel.configPath}.tmp');
    await tmp.writeAsString(content, flush: true);

    final exe = _cloudflared.path;
    if (exe != null) {
      final validation = await gateway.run(
        [exe, '--config', tmp.path, 'tunnel', 'ingress', 'validate'],
        timeout: const Duration(seconds: 30),
      );
      if (!validation.ok) {
        try {
          if (await tmp.exists()) await tmp.delete();
        } catch (_) {}
        if (wasRunning) await _restartQuietly(id);
        throw TunnelException(ErrorCode.validateFailed, detail: validation.output.trim());
      }
    }

    try {
      await configFile.copy('${tunnel.configPath}.bak');
      if (await configFile.exists()) await configFile.delete();
      await tmp.rename(tunnel.configPath);
    } catch (e) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      if (wasRunning) await _restartQuietly(id);
      throw TunnelException(ErrorCode.validateFailed, detail: '$e');
    }

    await loadTunnels();
    if (wasRunning) {
      await _restartQuietly(id);
    }
    logger.info('tunnel', '保存隧道配置 $id');
  }

  Future<void> delete(String id, {bool removeRemote = false}) async {
    final tunnel = tunnelById(id);
    if (tunnel == null) return;
    if (!tunnel.managed) throw const TunnelException(ErrorCode.legacyNotDeletable);
    if (tunnel.running) await stop(id);

    if (removeRemote && tunnel.uuid.isNotEmpty) {
      final exe = _cloudflared.path;
      if (exe != null) {
        final result = await gateway.run(
          [exe, 'tunnel', 'delete', '-f', tunnel.uuid],
          timeout: const Duration(seconds: 60),
        );
        if (!result.ok) {
          throw TunnelException(ErrorCode.deleteRemoteFailed, detail: result.output.trim());
        }
      }
    }

    for (final path in [tunnel.configPath, paths.tunnelLog(id)]) {
      try {
        final file = File(path);
        if (file.existsSync()) await file.delete();
      } catch (_) {}
    }

    final meta = store.loadMeta()..removeWhere((m) => m.id == id);
    await store.saveMeta(meta);
    if (settings.tunnelAutoStart.containsKey(id)) {
      final map = Map<String, bool>.from(settings.tunnelAutoStart)..remove(id);
      settings = settings.copyWith(tunnelAutoStart: map);
      await store.saveSettings(settings);
    }
    _lastError.remove(id);
    _remoteConnections.remove(id);
    await loadTunnels();
    logger.info('tunnel', '删除隧道 $id');
  }

  Future<String> readLog(String id, {int maxLines = 500}) async {
    try {
      final file = File(paths.tunnelLog(id));
      if (!file.existsSync()) return '';
      final lines = await file.readAsLines();
      if (lines.length <= maxLines) return lines.join('\n');
      return lines.sublist(lines.length - maxLines).join('\n');
    } catch (e) {
      logger.warn('tunnel', '读取日志失败 $id: $e');
      return '';
    }
  }

  Future<void> clearLog(String id) async {
    try {
      final file = File(paths.tunnelLog(id));
      if (file.existsSync()) await file.delete();
    } catch (e) {
      logger.warn('tunnel', '清空日志失败 $id: $e');
    }
    _notify();
  }

  TunnelInfoReport infoOf(String id) {
    final tunnel = tunnelById(id)!;
    return TunnelInfoReport(
      name: tunnel.name,
      managed: tunnel.managed,
      running: tunnel.running,
      pid: tunnel.pid,
      startedAt: tunnel.startedAt,
      connections: tunnel.remoteConnections,
      configPath: tunnel.configPath,
      credentialsFile: tunnel.credentialsFile,
      logPath: paths.tunnelLog(id),
      uuid: tunnel.uuid,
    );
  }

  Future<bool> loginCloudflare() async {
    final exe = _cloudflared.path;
    if (exe == null) throw const TunnelException(ErrorCode.cloudflaredMissing);
    final result = await gateway.run([exe, 'tunnel', 'login'], timeout: const Duration(minutes: 5));
    await _checkCert();
    final success = result.ok && _certExists;
    _notify();
    if (!success) throw const TunnelException(ErrorCode.loginIncomplete);
    return true;
  }

  Future<String?> downloadCloudflared({void Function(double progress)? onProgress}) async {
    final downloader = _downloaderFactory();
    final tag = await downloader.download(onProgress: onProgress);
    settings = settings.copyWith(cloudflaredPath: () => paths.bundledCloudflared);
    await store.saveSettings(settings);
    runtime.invalidate(paths.bundledCloudflared);
    await refreshCloudflared();
    _notify();
    return tag;
  }

  Future<void> setCloudflaredPath(String? path) async {
    final normalized = (path == null || path.trim().isEmpty) ? null : path.trim();
    settings = settings.copyWith(cloudflaredPath: () => normalized);
    await store.saveSettings(settings);
    runtime.invalidate(_cloudflared.path);
    await refreshCloudflared();
    _notify();
  }

  Future<void> updateSettings(AppSettings next) async {
    settings = next;
    await store.saveSettings(next);
    _notify();
  }

  Future<void> _restartQuietly(String id) async {
    try {
      await start(id);
    } catch (e) {
      logger.warn('tunnel', '重启 $id 失败：$e');
    }
  }

  Future<void> _autoStartMarkedTunnels() async {
    for (final tunnel in List<TunnelInfo>.from(_tunnels)) {
      if (!tunnel.autoStart) continue;
      try {
        await start(tunnel.id);
      } catch (e) {
        logger.warn('tunnel', '自动启动 ${tunnel.id} 失败：$e');
      }
    }
  }

  Future<void> _checkCert() async {
    final exists = File(paths.certFile).existsSync();
    if (exists != _certExists) {
      _certExists = exists;
      _notify();
    } else {
      _certExists = exists;
    }
  }

  void _poll() {
    if (_disposed) return;
    _tick++;
    unawaited(_checkCert());
    if (_tick % 2 == 0) unawaited(_refreshExternalCount());
    if (_tick % 4 == 0) unawaited(_refreshRemoteConnections());
    if (_tick % 10 == 0) unawaited(refreshCloudflared());
  }

  Future<void> _refreshExternalCount() async {
    try {
      final pids = await gateway.listCloudflaredPids();
      final owned = <int>{
        ..._processes.values.map((p) => p.pid),
        ...gateway.helperPids,
      };
      final count = pids.where((pid) => !owned.contains(pid)).length;
      if (count != _externalCount) {
        _externalCount = count;
        _notify();
      }
    } catch (_) {}
  }

  /// Kills cloudflared processes left behind by previous sessions (e.g. when
  /// the installer force-closed the app and orphaned its children). Runs
  /// before auto-start so only processes owned by this instance survive.
  Future<void> _cleanupOrphanedProcesses() async {
    try {
      final pids = await gateway.listCloudflaredPids();
      final owned = <int>{
        ..._processes.values.map((p) => p.pid),
        ...gateway.helperPids,
      };
      final orphans = pids.where((pid) => !owned.contains(pid)).toList();
      if (orphans.isEmpty) return;
      for (final pid in orphans) {
        try {
          await gateway.killTree(pid);
        } catch (e) {
          logger.warn('tunnel', '清理遗留 cloudflared 进程 $pid 失败：$e');
        }
      }
      logger.info('tunnel', '清理遗留 cloudflared 进程 ${orphans.length} 个：${orphans.join(', ')}');
      _externalCount = 0;
    } catch (e) {
      logger.warn('tunnel', '枚举 cloudflared 进程失败：$e');
    }
  }

  Future<void> _refreshRemoteConnections() async {
    final exe = _cloudflared.path;
    if (exe == null || !_certExists) return;
    final result = await gateway.run(
      [exe, 'tunnel', 'list', '--output', 'json'],
      timeout: const Duration(seconds: 15),
    );
    if (!result.ok) return;
    try {
      final data = jsonDecode(result.output);
      if (data is! List) return;
      final byUuid = <String, int>{};
      for (final item in data.whereType<Map>()) {
        final id = item['id']?.toString() ?? '';
        final connections = item['connections'];
        byUuid[id] = connections is List ? connections.length : 0;
      }
      var changed = false;
      for (final tunnel in _tunnels) {
        if (tunnel.uuid.isEmpty) continue;
        final count = byUuid[tunnel.uuid] ?? 0;
        if ((_remoteConnections[tunnel.id] ?? 0) != count) {
          _remoteConnections[tunnel.id] = count;
          changed = true;
        }
      }
      if (changed) {
        _tunnels = [
          for (final t in _tunnels) t.copyWith(remoteConnections: _remoteConnections[t.id] ?? t.remoteConnections),
        ];
        _notify();
      }
    } catch (_) {}
  }

  void _updateTunnel(String id, TunnelInfo Function(TunnelInfo) transform) {
    _tunnels = [for (final t in _tunnels) t.id == id ? transform(t) : t];
    _notify();
  }

  void _validateRoutes(List<TunnelRoute> routes) {
    if (routes.isEmpty) throw const TunnelException(ErrorCode.routesRequired);
    for (final route in routes) {
      if (route.hostname.trim().isEmpty || route.service.trim().isEmpty) {
        throw const TunnelException(ErrorCode.routeIncomplete);
      }
      if (!route.service.trim().startsWith('http')) {
        throw TunnelException(ErrorCode.serviceInvalid, detail: route.service);
      }
    }
  }

  static final _namePattern = RegExp(r'^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$');
  static bool _isValidName(String name) => _namePattern.hasMatch(name);

  static String? _parseUuid(String output) {
    final match = RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}').firstMatch(output);
    return match?.group(0);
  }

  void _rotateLog(String logPath) {
    try {
      final file = File(logPath);
      if (!file.existsSync()) return;
      if (file.lengthSync() <= 4 * 1024 * 1024) return;
      final backup = File('$logPath.1');
      try {
        if (backup.existsSync()) backup.deleteSync();
        file.renameSync(backup.path);
      } catch (_) {
        file.deleteSync();
      }
    } catch (_) {}
  }

  void _appendSeparator(String logPath, String line) {
    try {
      final file = File(logPath);
      file.parent.createSync(recursive: true);
      file.writeAsStringSync('$line\n', mode: FileMode.append, flush: false);
    } catch (_) {}
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
