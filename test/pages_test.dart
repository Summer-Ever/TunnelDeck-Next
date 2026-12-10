import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:tunnel_deck_app/app/pages/settings_page.dart';
import 'package:tunnel_deck_app/app/pages/tunnels_page.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/models/tunnel_config.dart';
import 'package:tunnel_deck_app/core/models/tunnel_route.dart';

import 'support/harness.dart';

void main() {
  late Harness h;

  // Real file I/O must run outside the widget-test fake-async zone.
  Future<void> writeTunnel(WidgetTester tester, String id, {bool legacy = false}) async {
    await tester.runAsync(() async {
      if (legacy) {
        File(h.env.paths.legacyConfigFile).writeAsStringSync(
          TunnelConfig.render(tunnel: 'u-legacy', routes: const [TunnelRoute(hostname: 'legacy.example.com', service: 'http://localhost:2')]),
        );
      } else {
        final configPath = h.env.paths.tunnelConfig(id);
        File(configPath).writeAsStringSync(
          TunnelConfig.render(tunnel: 'u-$id', routes: const [TunnelRoute(hostname: 'app.example.com', service: 'http://localhost:8080')]),
        );
        await h.env.store.saveMeta([
          ...h.env.store.loadMeta(),
          ManagedMeta(id: id, name: id, uuid: 'u-$id', configFile: configPath, createdAt: DateTime.utc(2026)),
        ]);
      }
      await h.manager.loadTunnels();
    });
  }

  setUp(() async => h = await Harness.create());
  tearDown(() async => h.dispose());

  testWidgets('tunnels page shows empty state with create CTA', (tester) async {
    await h.pump(tester, TunnelsPage(onOpenSettings: () {}));
    expect(find.text('还没有隧道'), findsOneWidget);
    expect(find.text('新建隧道'), findsWidgets);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('tunnels page lists tunnels and routes', (tester) async {
    await writeTunnel(tester, 'demo');
    await h.pump(tester, TunnelsPage(onOpenSettings: () {}));
    expect(find.text('demo'), findsOneWidget);
    expect(find.textContaining('app.example.com'), findsOneWidget);
    expect(find.text('启动'), findsOneWidget);
  });

  testWidgets('missing cloudflared shows a danger banner linking to settings', (tester) async {
    await tester.runAsync(() async {
      await h.dispose();
      h = await Harness.create(cloudflared: false);
    });
    var opened = false;
    await h.pump(tester, TunnelsPage(onOpenSettings: () => opened = true));
    expect(find.text('未找到 cloudflared'), findsOneWidget);
    await tester.tap(find.text('前往设置'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
  });

  testWidgets('legacy tunnel has no delete action', (tester) async {
    await writeTunnel(tester, 'legacy', legacy: true);
    await h.pump(tester, TunnelsPage(onOpenSettings: () {}));
    expect(find.text('默认配置'), findsOneWidget);
    expect(find.byIcon(FLucideIcons.pencil), findsOneWidget);
    expect(find.byIcon(FLucideIcons.trash2), findsNothing);
  });

  testWidgets('create dialog validates that routes are required', (tester) async {
    await h.pump(tester, TunnelsPage(onOpenSettings: () {}));
    await tester.tap(find.text('新建隧道').last);
    await tester.pumpAndSettle();

    expect(find.text('隧道名称'), findsOneWidget);
    await tester.tap(find.text('创建隧道'));
    await tester.pumpAndSettle();
    expect(find.text('至少需要一条路由'), findsOneWidget);
  });

  testWidgets('settings page renders every section', (tester) async {
    await h.pump(tester, const SettingsPage());
    expect(find.text('外观'), findsOneWidget);
    expect(find.text('常规'), findsOneWidget);
    expect(find.text('cloudflared 运行时'), findsOneWidget);
    expect(find.text('应用'), findsOneWidget);
    expect(find.text('关于'), findsOneWidget);
  });

  testWidgets('settings toggles persist closeToTray', (tester) async {
    await h.pump(tester, const SettingsPage());
    final switchFinder = find.ancestor(
      of: find.text('关闭窗口时最小化到托盘'),
      matching: find.byType(FSwitch),
    );
    expect(switchFinder, findsOneWidget);
    final toggle = tester.widget<FSwitch>(switchFinder);
    expect(toggle.value, isTrue);
    // Drive the control's callback on the real event loop so file I/O completes.
    await tester.runAsync(() async {
      toggle.onChange!(!toggle.value);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(h.env.store.loadSettings().closeToTray, isFalse);
  });

  testWidgets('settings reflects runtime state', (tester) async {
    await h.pump(tester, const SettingsPage());
    expect(find.textContaining('cloudflared'), findsWidgets);
    expect(find.text('已登录 Cloudflare'), findsOneWidget);
  });
}
