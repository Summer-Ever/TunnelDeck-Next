import 'package:flutter/widgets.dart';

import '../../core/models/app_settings.dart';
import '../../core/storage/settings_store.dart';
import '../tokens/base_tokens.dart';

/// Owns appearance state: theme mode, UI scale, font scale and density.
///
/// The single source of truth for the three independent scaling dimensions.
/// Persists changes through [SettingsStore] and notifies the app shell.
class AppearanceController extends ChangeNotifier {
  AppearanceController({required this.store, required AppSettings initial}) : _settings = initial;

  final SettingsStore store;
  AppSettings _settings;

  AppThemeMode get themeMode => _settings.themeMode;
  double get uiScale => _settings.uiScale;
  double get fontScale => _settings.fontScale;
  ContentDensity get density => _settings.density;
  AppSettings get settings => _settings;

  bool isDark(BuildContext context) => switch (themeMode) {
    AppThemeMode.light => false,
    AppThemeMode.dark => true,
    AppThemeMode.system => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
  };

  Future<void> setThemeMode(AppThemeMode mode) => _update(_settings.copyWith(themeMode: mode));

  Future<void> setUiScale(double value) => _update(_settings.copyWith(uiScale: value.clamp(0.8, 1.5)));

  Future<void> setFontScale(double value) => _update(_settings.copyWith(fontScale: value.clamp(0.8, 2.0)));

  Future<void> setDensity(ContentDensity value) => _update(_settings.copyWith(density: value));

  /// Keeps appearance fields in sync when other code persists settings.
  Future<void> syncFrom(AppSettings settings) async {
    _settings = _settings.copyWith(
      themeMode: settings.themeMode,
      uiScale: settings.uiScale,
      fontScale: settings.fontScale,
      density: settings.density,
    );
    notifyListeners();
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await store.saveSettings(next);
  }

  /// Effective text scale: user font scale combined with the platform's own
  /// accessibility scale, clamped to [0.8, 2.0].
  TextScaler textScaler(BuildContext context) {
    final platform = MediaQuery.textScalerOf(context);
    final combined = platform.scale(1.0) * fontScale;
    return TextScaler.linear(combined.clamp(0.8, 2.0));
  }
}
