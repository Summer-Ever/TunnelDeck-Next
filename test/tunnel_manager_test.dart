import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/errors.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/models/tunnel_config.dart';
import 'package:tunnel_deck_app/core/models/tunnel_route.dart';
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/runtime/cloudflared_runtime.dart';
import 'package:tunnel_deck_app/core/tunnel/tunnel_manager.dart';

import 'support/fakes.dart';

void main() {
  late TestEnv env;
  late TunnelManager manager;

  const uuid = '3f1c0c5e-1a2b-4c3d-8e9f-001122334455';

  Future<void> writeManagedTunnel(String id, {String? tunnelUuid}) async {
    final configPath = env.paths.tunnelConfig(id);
    File(configPath).writeAsStringSync(
      TunnelConfig.render(
        tunnel: tunnelUuid ?? uuid,
        credentialsFile: env.paths.credentialsFile(tunnelUuid ?? uuid),
        routes: const [TunnelRoute(hostname: 'app.example.com', service: 'http://localhost:8080')],
      ),
    );
    final meta = env.store.loadMeta()
      ..add(
        ManagedMeta(
          id: id,
          name: id,
          uuid: tunnelUuid ?? uuid,
          configFile: configPath,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
    await env.store.saveMeta(meta);
  }

  TunnelManager buildManager({bool polling = false, AppSettings settings = const AppSettings()}) => TunnelManager(
    paths: env.paths,
    store: env.store,
    gateway: env.gateway,
    runtime: CloudflaredRuntime(env.paths, env.gateway),
    logger: env.logger,
    settings: settings,
    pollingEnabled: polling,
    clock: () => DateTime.utc(2026, 5, 1, 12),
  );

  setUp(() async {
    env = await TestEnv.create(
      gateway: FakeProcessGateway(
        responder: (command) {
          if (command.last == '--version') return const CliResult(0, 'cloudflared version 2026.1.1');
          return const CliResult(0, '');
        },
      ),
    );
    env.writeCloudflared();
    env.writeCert();
    manager = buildManager();
  });

  tearDown(() async {
    manager.dispose();
    await env.dispose();
  });

  group('initialize / loadTunnels', () {
    test('loads managed, auto-adopted and legacy tunnels in order', () async {
      await writeManagedTunnel('managed');
      File(env.paths.tunnelConfig('adopted')).writeAsStringSync(
        TunnelConfig.render(tunnel: 'u-adopt', routes: const [TunnelRoute(hostname: 'a.example.com', service: 'http://localhost:1')]),
      );
      File(env.paths.legacyConfigFile).writeAsStringSync(
        TunnelConfig.render(tunnel: 'u-legacy', routes: const [TunnelRoute(hostname: 'legacy.example.com', service: 'http://localhost:2')]),
      );

      await manager.initialize();

      expect(manager.initialized, isTrue);
      expect(manager.cloudflaredReady, isTrue);
      expect(manager.certExists, isTrue);
      expect(manager.tunnels.map((t) => t.id).toList(), ['managed', 'adopted', 'legacy']);
      expect(manager.tunnelById('legacy')!.managed, isFalse);
      expect(manager.tunnelById('adopted')!.routes, hasLength(1));
      expect(manager.totalCount, 3);
      expect(manager.routesCount, 3);
    });

    test('drops metadata whose config file disappeared', () async {
      await env.store.saveMeta([
        ManagedMeta(id: 'ghost', name: 'ghost', uuid: 'u', configFile: env.paths.tunnelConfig('ghost'), createdAt: DateTime.utc(2026)),
      ]);
      await manager.initialize();
      expect(manager.tunnels, isEmpty);
      expect(env.store.loadMeta(), isEmpty);
    });

    test('startup cleanup kills orphaned cloudflared processes', () async {
      env.gateway.externalPids = [111, 222, 333];
      await manager.initialize();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(env.gateway.killed, containsAll([111, 222, 333]));
      expect(manager.externalCount, 0);
    });

    test('counts external cloudflared processes that appear after startup', () async {
      await manager.initialize();
      env.gateway.externalPids = [111, 222, 333];
      await manager.refreshAll();
      expect(manager.externalCount, 3);
    });

    test('external count excludes helper probe pids', () async {
      await manager.initialize();
      env.gateway.externalPids = [111, 222];
      env.gateway.helperPids.add(111);
      await manager.refreshAll();
      expect(manager.externalCount, 1);
    });

    test('auto-starts marked tunnels when startTunnelsOnLaunch is on', () async {
      await writeManagedTunnel('auto');
      final autoManager = buildManager(settings: const AppSettings(startTunnelsOnLaunch: true, tunnelAutoStart: {'auto': true}));
      addTearDown(autoManager.dispose);
      await autoManager.initialize();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(autoManager.tunnelById('auto')!.running, isTrue);
    });
  });

  group('start / stop', () {
    setUp(() async {
      await writeManagedTunnel('demo');
      await manager.initialize();
    });

    test('start launches process, records pid and clears error', () async {
      await manager.start('demo');
      final tunnel = manager.tunnelById('demo')!;
      expect(tunnel.running, isTrue);
      expect(tunnel.pid, isNotNull);
      expect(env.gateway.started.single, contains('--config'));
      expect(env.gateway.started.single, contains('run'));
      final log = File(env.paths.tunnelLog('demo')).readAsStringSync();
      expect(log, contains('启动'));
    });

    test('start fails without cloudflared', () async {
      File(env.paths.bundledCloudflared).deleteSync();
      await manager.refreshCloudflared();
      expect(
        () => manager.start('demo'),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.cloudflaredMissing)),
      );
    });

    test('start fails when config disappeared', () async {
      File(env.paths.tunnelConfig('demo')).deleteSync();
      expect(
        () => manager.start('demo'),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.configMissing)),
      );
    });

    test('fatal log line sets lastError; Registered tunnel connection clears it', () async {
      await manager.start('demo');
      final handle = env.gateway.handles.single;
      handle.emitLine('2026-05-01T12:00:00Z ERR failed to parse ingress config');
      expect(manager.tunnelById('demo')!.lastError, contains('failed to parse'));
      handle.emitLine('2026-05-01T12:00:01Z INF Registered tunnel connection connIndex=0');
      expect(manager.tunnelById('demo')!.lastError, isNull);
    });

    test('unexpected exit marks the tunnel stopped with an error', () async {
      await manager.start('demo');
      env.gateway.handles.single.exit(2);
      final tunnel = manager.tunnelById('demo')!;
      expect(tunnel.running, isFalse);
      expect(tunnel.lastError, contains('2'));
    });

    test('stop kills the tree and resets state', () async {
      await manager.start('demo');
      final pid = manager.tunnelById('demo')!.pid!;
      await manager.stop('demo');
      expect(env.gateway.killed, contains(pid));
      expect(manager.tunnelById('demo')!.running, isFalse);
      expect(manager.tunnelById('demo')!.pid, isNull);
    });

    test('toggle starts then stops', () async {
      await manager.toggle('demo');
      expect(manager.tunnelById('demo')!.running, isTrue);
      await manager.toggle('demo');
      expect(manager.tunnelById('demo')!.running, isFalse);
    });

    test('rotates tunnel log files larger than 4 MB', () async {
      final log = File(env.paths.tunnelLog('demo'));
      log.writeAsBytesSync(List<int>.filled(4 * 1024 * 1024 + 1, 65));
      await manager.start('demo');
      expect(File('${log.path}.1').existsSync(), isTrue);
    });
  });

  group('create', () {
    test('creates config, registers metadata and validates', () async {
      env.gateway = FakeProcessGateway(
        responder: (command) {
          if (command.contains('create')) return const CliResult(0, 'Created tunnel demo with id $uuid');
          if (command.last == '--version') return const CliResult(0, 'cloudflared version 2026.1.1');
          return const CliResult(0, '');
        },
      );
      manager.dispose();
      manager = buildManager();
      await manager.initialize();

      await manager.create('demo', const [TunnelRoute(hostname: 'app.example.com', service: 'http://localhost:8080')]);

      final tunnel = manager.tunnelById('demo');
      expect(tunnel, isNotNull);
      expect(tunnel!.uuid, uuid);
      expect(File(tunnel.configPath).existsSync(), isTrue);
      final yaml = File(tunnel.configPath).readAsStringSync();
      expect(yaml, contains(uuid));
      expect(env.store.loadMeta().single.id, 'demo');
      expect(env.gateway.commands.any((c) => c.contains('ingress') && c.contains('validate')), isTrue);
      expect(env.gateway.commands.where((c) => c.contains('route') && c.contains('dns')), hasLength(1));
    });

    test('rolls back config and remote tunnel on validation failure', () async {
      env.gateway = FakeProcessGateway(
        responder: (command) {
          if (command.contains('create')) return const CliResult(0, 'Created tunnel demo with id $uuid');
          if (command.contains('validate')) return const CliResult(1, 'invalid config');
          if (command.last == '--version') return const CliResult(0, 'cloudflared version 2026.1.1');
          return const CliResult(0, '');
        },
      );
      manager.dispose();
      manager = buildManager();
      await manager.initialize();

      await expectLater(
        manager.create('demo', const [TunnelRoute(hostname: 'app.example.com', service: 'http://localhost:8080')], autoDns: false),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.validateFailed)),
      );
      expect(File(env.paths.tunnelConfig('demo')).existsSync(), isFalse);
      expect(env.gateway.commands.any((c) => c.contains('delete') && c.contains(uuid)), isTrue);
      expect(env.store.loadMeta(), isEmpty);
    });

    test('rejects duplicate, reserved and invalid names', () async {
      await writeManagedTunnel('taken');
      await manager.initialize();
      const route = [TunnelRoute(hostname: 'a.example.com', service: 'http://localhost:1')];
      await expectLater(
        manager.create('taken', route),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.nameExists)),
      );
      await expectLater(
        manager.create('legacy', route),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.reservedName)),
      );
      await expectLater(
        manager.create('Bad Name', route),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.invalidName)),
      );
    });

    test('validates routes before touching cloudflared', () async {
      await manager.initialize();
      await expectLater(
        manager.create('demo', const []),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.routesRequired)),
      );
      await expectLater(
        manager.create('demo', const [TunnelRoute(hostname: 'a.example.com', service: 'tcp://localhost:1')]),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.serviceInvalid)),
      );
      expect(env.gateway.commands.where((c) => c.contains('create')), isEmpty);
    });

    test('requires login (cert.pem)', () async {
      File(env.paths.certFile).deleteSync();
      await manager.initialize();
      await expectLater(
        manager.create('demo', const [TunnelRoute(hostname: 'a.example.com', service: 'http://localhost:1')]),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.notLoggedIn)),
      );
    });
  });

  group('update', () {
    setUp(() async {
      await writeManagedTunnel('demo');
      await manager.initialize();
    });

    test('writes tmp, backs up and replaces the config', () async {
      const routes = [TunnelRoute(hostname: 'new.example.com', service: 'http://localhost:9090')];
      await manager.update('demo', routes);
      final tunnel = manager.tunnelById('demo')!;
      final yaml = File(tunnel.configPath).readAsStringSync();
      expect(yaml, contains('new.example.com'));
      expect(File('${tunnel.configPath}.bak').existsSync(), isTrue);
      expect(File('${tunnel.configPath}.tmp').existsSync(), isFalse);
      expect(tunnel.routes.single.hostname, 'new.example.com');
    });

    test('validation failure keeps the original and cleans tmp', () async {
      final tunnel = manager.tunnelById('demo')!;
      final before = File(tunnel.configPath).readAsStringSync();
      env.gateway = FakeProcessGateway(
        responder: (command) => command.contains('validate') ? const CliResult(1, 'bad') : const CliResult(0, ''),
      );
      manager.dispose();
      manager = buildManager();
      await manager.initialize();

      await expectLater(
        manager.update('demo', const [TunnelRoute(hostname: 'x.example.com', service: 'http://localhost:1')]),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.validateFailed)),
      );
      expect(File(manager.tunnelById('demo')!.configPath).readAsStringSync(), before);
      expect(File('${manager.tunnelById('demo')!.configPath}.tmp').existsSync(), isFalse);
    });
  });

  group('delete', () {
    setUp(() async {
      await writeManagedTunnel('demo');
      await manager.initialize();
    });

    test('deletes local config, log and metadata', () async {
      File(env.paths.tunnelLog('demo')).writeAsStringSync('log');
      await manager.delete('demo');
      expect(manager.tunnelById('demo'), isNull);
      expect(File(env.paths.tunnelConfig('demo')).existsSync(), isFalse);
      expect(File(env.paths.tunnelLog('demo')).existsSync(), isFalse);
      expect(env.store.loadMeta(), isEmpty);
    });

    test('removeRemote calls cloudflared delete and surfaces failures', () async {
      await manager.delete('demo', removeRemote: true);
      expect(env.gateway.commands.any((c) => c.contains('delete') && c.contains('-f')), isTrue);

      await writeManagedTunnel('demo2', tunnelUuid: 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee');
      await manager.loadTunnels();
      env.gateway = FakeProcessGateway(
        responder: (command) => command.contains('delete') ? const CliResult(1, 'nope') : const CliResult(0, ''),
      );
      manager.dispose();
      manager = buildManager();
      await manager.initialize();
      await expectLater(
        manager.delete('demo2', removeRemote: true),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.deleteRemoteFailed)),
      );
      expect(File(env.paths.tunnelConfig('demo2')).existsSync(), isTrue);
    });

    test('legacy tunnel cannot be deleted', () async {
      File(env.paths.legacyConfigFile).writeAsStringSync(
        TunnelConfig.render(tunnel: 'u', routes: const [TunnelRoute(hostname: 'l.example.com', service: 'http://localhost:1')]),
      );
      await manager.loadTunnels();
      await expectLater(
        manager.delete('legacy'),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.legacyNotDeletable)),
      );
    });
  });

  group('autostart and logs', () {
    setUp(() async {
      await writeManagedTunnel('demo');
      await manager.initialize();
    });

    test('setAutoStart persists to settings and metadata', () async {
      await manager.setAutoStart('demo', true);
      expect(manager.tunnelById('demo')!.autoStart, isTrue);
      expect(env.store.loadSettings().tunnelAutoStart['demo'], isTrue);
      expect(env.store.loadMeta().single.autoStart, isTrue);
      await manager.setAutoStart('demo', false);
      expect(env.store.loadSettings().tunnelAutoStart['demo'], isFalse);
    });

    test('readLog returns only the last N lines', () async {
      final lines = List.generate(20, (i) => 'line $i').join('\n');
      File(env.paths.tunnelLog('demo')).writeAsStringSync(lines);
      final tail = await manager.readLog('demo', maxLines: 5);
      final split = tail.split('\n');
      expect(split, hasLength(5));
      expect(split.first, 'line 15');
      expect(split.last, 'line 19');
    });

    test('clearLog deletes the file', () async {
      File(env.paths.tunnelLog('demo')).writeAsStringSync('x');
      await manager.clearLog('demo');
      expect(File(env.paths.tunnelLog('demo')).existsSync(), isFalse);
    });

    test('infoOf reports runtime paths', () async {
      final info = manager.infoOf('demo');
      expect(info.name, 'demo');
      expect(info.configPath, env.paths.tunnelConfig('demo'));
      expect(info.logPath, env.paths.tunnelLog('demo'));
      expect(info.managed, isTrue);
      expect(info.uuid, uuid);
    });
  });

  group('login', () {
    test('success requires exit 0 and cert.pem', () async {
      File(env.paths.certFile).deleteSync();
      env.gateway = FakeProcessGateway(
        responder: (command) {
          if (command.contains('login')) {
            File(env.paths.certFile).writeAsStringSync('cert');
            return const CliResult(0, 'logged in');
          }
          if (command.last == '--version') return const CliResult(0, 'cloudflared version 2026.1.1');
          return const CliResult(0, '');
        },
      );
      manager.dispose();
      manager = buildManager();
      await manager.initialize();
      expect(manager.certExists, isFalse);
      expect(await manager.loginCloudflare(), isTrue);
      expect(manager.certExists, isTrue);
    });

    test('failure surfaces loginIncomplete', () async {
      File(env.paths.certFile).deleteSync();
      env.gateway = FakeProcessGateway(responder: (command) => command.contains('login') ? const CliResult(1, 'denied') : const CliResult(0, ''));
      manager.dispose();
      manager = buildManager();
      await manager.initialize();
      await expectLater(
        manager.loginCloudflare(),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.loginIncomplete)),
      );
    });
  });

  group('remote connections polling', () {
    test('parses tunnel list JSON and matches by uuid', () async {
      await writeManagedTunnel('demo');
      final polls = FakeProcessGateway(
        responder: (command) {
          if (command.contains('list') && command.contains('json')) {
            return CliResult(
              0,
              jsonEncode([
                {'id': uuid, 'connections': [{'id': 1}, {'id': 2}]},
              ]),
            );
          }
          if (command.last == '--version') return const CliResult(0, 'cloudflared version 2026.1.1');
          return const CliResult(0, '');
        },
      );
      env.gateway = polls;
      manager.dispose();
      manager = buildManager(polling: true);
      await manager.initialize();
      // Poll ticks at 3s; remote connections refresh on every 4th tick (12s).
      await Future<void>.delayed(const Duration(seconds: 13));
      expect(manager.tunnelById('demo')!.remoteConnections, 2);
      expect(polls.commands.any((c) => c.contains('list') && c.contains('json')), isTrue);
    }, timeout: const Timeout(Duration(seconds: 30)));
  });
}
