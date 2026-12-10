import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/storage/app_logger.dart';

import 'support/fakes.dart';

void main() {
  group('SettingsStore', () {
    late TestEnv env;

    setUp(() async => env = await TestEnv.create());
    tearDown(() async => env.dispose());

    test('missing files yield defaults', () {
      final settings = env.store.loadSettings();
      expect(settings.uiScale, 1.0);
      expect(env.store.loadMeta(), isEmpty);
    });

    test('round-trips settings through disk', () async {
      const settings = AppSettings(closeToTray: false, themeMode: AppThemeMode.system, uiScale: 1.2);
      await env.store.saveSettings(settings);
      final loaded = env.store.loadSettings();
      expect(loaded.closeToTray, isFalse);
      expect(loaded.themeMode, AppThemeMode.system);
      expect(loaded.uiScale, 1.2);
    });

    test('corrupt settings fall back to defaults', () async {
      File(env.paths.settingsFile).writeAsStringSync('{not json');
      final settings = env.store.loadSettings();
      expect(settings.closeToTray, isTrue);
    });

    test('meta round-trips and drops invalid entries', () async {
      await env.store.saveMeta([
        ManagedMeta(
          id: 'one',
          name: 'one',
          uuid: 'u',
          configFile: 'C:/t/one.yml',
          createdAt: DateTime.utc(2026, 1, 1),
          autoStart: true,
        ),
        ManagedMeta(id: '', name: '', uuid: '', configFile: '', createdAt: DateTime.utc(2026)),
      ]);
      final meta = env.store.loadMeta();
      expect(meta, hasLength(1));
      expect(meta.single.id, 'one');
      expect(meta.single.autoStart, isTrue);
    });

    test('corrupt meta falls back to empty list', () async {
      File(env.paths.metaFile).writeAsStringSync('[]garbage');
      expect(env.store.loadMeta(), isEmpty);
    });
  });

  group('AppLogger', () {
    test('writes formatted lines', () {
      final dir = Directory.systemTemp.createTempSync('td_log_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = '${dir.path}\\app.log';
      final now = DateTime.parse('2026-02-03T04:05:06.789');
      final logger = AppLogger(file, clock: () => now);
      logger.info('tunnel', 'hello');
      logger.warn('store', 'careful');
      final lines = File(file).readAsLinesSync();
      expect(lines, hasLength(2));
      expect(lines[0], contains('[INFO]'));
      expect(lines[0], contains('[tunnel] hello'));
      expect(lines[1], contains('[WARN]'));
    });

    test('deletes the log file when it exceeds the limit', () {
      final dir = Directory.systemTemp.createTempSync('td_log_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = '${dir.path}\\app.log';
      final logger = AppLogger(file, maxBytes: 16);
      File(file)
        ..createSync(recursive: true)
        ..writeAsStringSync('x' * 32);
      logger.info('scope', 'fresh');
      final content = File(file).readAsStringSync();
      expect(content.contains('fresh'), isTrue);
      expect(content.length < 64, isTrue);
    });
  });
}
