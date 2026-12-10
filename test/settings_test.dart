import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/design/tokens/base_tokens.dart';

void main() {
  group('AppSettings', () {
    test('defaults match product expectations', () {
      const settings = AppSettings();
      expect(settings.closeToTray, isTrue);
      expect(settings.startTunnelsOnLaunch, isFalse);
      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.uiScale, 1.0);
      expect(settings.fontScale, 1.0);
      expect(settings.density, ContentDensity.standard);
      expect(settings.tunnelAutoStart, isEmpty);
    });

    test('json round-trip preserves values', () {
      const settings = AppSettings(
        cloudflaredPath: 'C:/bin/cloudflared.exe',
        closeToTray: false,
        startTunnelsOnLaunch: true,
        themeMode: AppThemeMode.dark,
        tunnelAutoStart: {'a': true, 'b': false},
        uiScale: 1.25,
        fontScale: 1.5,
        density: ContentDensity.compact,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.cloudflaredPath, 'C:/bin/cloudflared.exe');
      expect(restored.closeToTray, isFalse);
      expect(restored.startTunnelsOnLaunch, isTrue);
      expect(restored.themeMode, AppThemeMode.dark);
      expect(restored.tunnelAutoStart, {'a': true, 'b': false});
      expect(restored.uiScale, 1.25);
      expect(restored.fontScale, 1.5);
      expect(restored.density, ContentDensity.compact);
    });

    test('clamps scales and tolerates malformed values', () {
      final settings = AppSettings.fromJson({
        'uiScale': 9.0,
        'fontScale': 0.1,
        'themeMode': 'bogus',
        'density': 'roomy',
        'tunnelAutoStart': {'ok': true, 'bad': 'not bool'},
      });
      expect(settings.uiScale, 1.5);
      expect(settings.fontScale, 0.8);
      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.density, ContentDensity.standard);
      expect(settings.tunnelAutoStart, {'ok': true});
    });

    test('copyWith(cloudflaredPath) supports clearing', () {
      const settings = AppSettings(cloudflaredPath: 'x');
      expect(settings.copyWith(cloudflaredPath: () => null).cloudflaredPath, isNull);
      expect(settings.copyWith(closeToTray: false).cloudflaredPath, 'x');
    });
  });

  group('ManagedMeta', () {
    test('json round-trip', () {
      final meta = ManagedMeta(
        id: 'demo',
        name: 'demo',
        uuid: 'u-1',
        configFile: 'C:/data/tunnels/demo.yml',
        createdAt: DateTime.parse('2026-01-02T03:04:05Z'),
        autoStart: true,
      );
      final restored = ManagedMeta.fromJson(meta.toJson());
      expect(restored.id, 'demo');
      expect(restored.uuid, 'u-1');
      expect(restored.configFile, 'C:/data/tunnels/demo.yml');
      expect(restored.autoStart, isTrue);
      expect(restored.createdAt, meta.createdAt);
    });

    test('copyWith updates autoStart', () {
      final meta = ManagedMeta(
        id: 'a',
        name: 'a',
        uuid: '',
        configFile: 'f',
        createdAt: DateTime.utc(2026),
      );
      expect(meta.copyWith(autoStart: true).autoStart, isTrue);
    });
  });
}
