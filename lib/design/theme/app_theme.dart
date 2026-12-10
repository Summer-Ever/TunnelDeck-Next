import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show ThemeData, ThemeExtension;

import '../tokens/app_tokens.dart';
import '../tokens/base_tokens.dart';

/// Builds the Forui theme for this app.
///
/// Themes are created through cached top-level values so that [FThemeData]
/// stays equal across rebuilds (avoids theme-switch flicker). Only two
/// variants exist here — light and dark — because TunnelDeck is a desktop
/// Windows app; the platform variant resolves to desktop automatically.
abstract final class AppTheme {
  /// Body typeface: ForUI's bundled Inter with a Noto Sans SC fallback.
  static const _bodyFont = FTypeface.defaultFontFamily;
  static const _bodyFallback = ['NotoSansSC'];

  /// Display typeface: bundled Source Serif 4 with a Noto Serif SC fallback.
  static const _displayFont = 'SourceSerif4';
  static const _displayFallback = ['NotoSerifSC'];

  static FThemeData light() => _light;
  static FThemeData dark() => _dark;

  static final FThemeData _light = _build(FColors.neutralLight, touch: false, label: 'TunnelDeck Light');
  static final FThemeData _dark = _build(FColors.neutralDark, touch: false, label: 'TunnelDeck Dark');

  static FThemeData _build(FColors colors, {required bool touch, required String label}) {
    final body = FTypeface.inherit(
      colors: colors,
      touch: touch,
      fontFamily: _bodyFont,
      fontFamilyFallback: _bodyFallback,
    );
    final display = FTypeface.inherit(
      colors: colors,
      touch: touch,
      fontFamily: _displayFont,
      fontFamilyFallback: _displayFallback,
    );
    return FThemeData(
      touch: touch,
      debugLabel: label,
      colors: colors,
      typography: FTypography(display: display, body: body),
      icons: const FIcons.lucide(),
    );
  }

  /// Material shell theme carrying the layout-layer [AppTokens] extension.
  /// Only used for the `MaterialApp` chrome; pages draw with Forui tokens.
  static ThemeData materialShell({required bool dark, required double uiScale, required ContentDensity density}) {
    final base = dark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[AppTokens.resolve(uiScale: uiScale, density: density)],
    );
  }
}
