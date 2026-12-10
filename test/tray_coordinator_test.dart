import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/app/shell/tray_coordinator.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/models/tunnel_config.dart';
import 'package:tunnel_deck_app/core/models/tunnel_route.dart';
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/runtime/cloudflared_runtime.dart';
import 'package:tunnel_deck_app/core/tunnel/tunnel_manager.dart';
import 'package:tunnel_deck_app/l10n/app_localizations_zh.dart';

import 'support/fakes.dart';

void main() {
  late TestEnv env;
  late TunnelManager manager;
  late FakeTrayService tray;
  late FakeAutostartService autostart;
  final l10n = AppLocalizationsZh();

  Future<void> writeTunnel(String id) async {
    final configPath = env.paths.tunnelConfig(id);
    File(configPath).writeAsStringSync(
      TunnelConfig.render(tunnel: 'u-$id', routes: const [TunnelRoute(hostname: 'a.example.com', service: 'http://localhost:1')]),
    );
    await env.store.saveMeta([
      ...env.store.loadMeta(),
      ManagedMeta(id: id, name: id, uuid: 'u-$id', configFile: configPath, createdAt: DateTime.utc(2026)),
    ]);
  }

  setUp(() async {
    env = await TestEnv.create(
      gateway: FakeProcessGateway(
        responder: (command) => command.last == '--version' ? const CliResult(0, 'cloudflared version 1.0.0') : const CliResult(0, ''),
      ),
    );
    env.writeCloudflared();
    tray = FakeTrayService();
    autostart = FakeAutostartService();
    manager = TunnelManager(
      paths: env.paths,
      store: env.store,
      gateway: env.gateway,
      runtime: CloudflaredRuntime(env.paths, env.gateway),
      logger: env.logger,
      settings: const AppSettings(),
      pollingEnabled: false,
    );
  });
  tearDown(() async {
    manager.dispose();
    await env.dispose();
  });

  TrayCoordinator buildCoordinator({void Function()? onQuit, Future<void> Function()? onToggleAutostart}) => TrayCoordinator(
    manager: manager,
    tray: tray,
    l10n: () => l10n,
    onReadAutostart: autostart.isEnabled,
    onShowWindow: () {},
    onQuit: onQuit ?? () {},
    onToggleAutostart: onToggleAutostart ?? () async {},
    onError: (_) {},
  );

  test('builds tooltip and menu from tunnel state', () async {
    await writeTunnel('one');
    await writeTunnel('two');
    await manager.initialize();

    final coordinator = buildCoordinator();
    addTearDown(coordinator.dispose);
    await coordinator.start();

    expect(tray.inits, 1);
    expect(tray.tooltip, 'TunnelDeck · 0/2 运行中');
    final labels = tray.menu.where((i) => !i.isSeparator).map((i) => i.label).toList();
    expect(labels, contains('打开控制面板'));
    expect(labels, contains('○ one'));
    expect(labels, contains('○ two'));
    expect(labels, contains('开机自启'));
    expect(labels, contains('退出 TunnelDeck'));
  });

  test('rebuilds when running state changes', () async {
    await writeTunnel('one');
    await manager.initialize();
    final coordinator = buildCoordinator();
    addTearDown(coordinator.dispose);
    await coordinator.start();
    final initialUpdates = tray.updates;

    await manager.start('one');
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(tray.updates, greaterThan(initialUpdates));
    expect(tray.tooltip, 'TunnelDeck · 1/1 运行中');
    expect(tray.menu.where((i) => !i.isSeparator).map((i) => i.label), contains('● one'));
  });

  test('toggle menu item starts the tunnel', () async {
    await writeTunnel('one');
    await manager.initialize();
    final coordinator = buildCoordinator();
    addTearDown(coordinator.dispose);
    await coordinator.start();

    tray.onMenuSelected!('toggle:one');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(manager.tunnelById('one')!.running, isTrue);
  });

  test('quit and autostart keys dispatch to callbacks', () async {
    var quit = 0;
    var toggled = 0;
    await manager.initialize();
    final coordinator = buildCoordinator(onQuit: () => quit++, onToggleAutostart: () async => toggled++);
    addTearDown(coordinator.dispose);
    await coordinator.start();

    tray.onMenuSelected!('quit');
    tray.onMenuSelected!('autostart');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(quit, 1);
    expect(toggled, 1);
  });

  test('shows a placeholder entry when no tunnels exist', () async {
    await manager.initialize();
    final coordinator = buildCoordinator();
    addTearDown(coordinator.dispose);
    await coordinator.start();
    expect(tray.menu.any((i) => i.key == 'none' && !i.enabled), isTrue);
  });
}
