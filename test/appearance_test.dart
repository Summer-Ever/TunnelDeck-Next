import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/design/theme/appearance_controller.dart';
import 'package:tunnel_deck_app/design/tokens/base_tokens.dart';

import 'support/fakes.dart';

void main() {
  late TestEnv env;
  late AppearanceController controller;

  setUp(() async {
    env = await TestEnv.create();
    controller = AppearanceController(store: env.store, initial: const AppSettings());
  });
  tearDown(() async => env.dispose());

  test('setters clamp values and persist', () async {
    await controller.setUiScale(2.0);
    await controller.setFontScale(0.1);
    expect(controller.uiScale, 1.5);
    expect(controller.fontScale, 0.8);

    final persisted = env.store.loadSettings();
    expect(persisted.uiScale, 1.5);
    expect(persisted.fontScale, 0.8);
  });

  test('setDensity and setThemeMode persist', () async {
    await controller.setDensity(ContentDensity.comfortable);
    await controller.setThemeMode(AppThemeMode.dark);
    final persisted = env.store.loadSettings();
    expect(persisted.density, ContentDensity.comfortable);
    expect(persisted.themeMode, AppThemeMode.dark);
  });

  test('notifies listeners on change', () async {
    var notifications = 0;
    controller.addListener(() => notifications++);
    await controller.setThemeMode(AppThemeMode.system);
    expect(notifications, 1);
  });

  test('syncFrom copies appearance fields without touching others', () {
    controller.syncFrom(
      const AppSettings(closeToTray: false, uiScale: 1.3, fontScale: 1.4, density: ContentDensity.compact),
    );
    expect(controller.uiScale, 1.3);
    expect(controller.fontScale, 1.4);
    expect(controller.density, ContentDensity.compact);
    expect(controller.settings.closeToTray, isTrue);
  });
}
