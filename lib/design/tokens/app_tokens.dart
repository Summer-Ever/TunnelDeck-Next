import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeExtension;

import 'base_tokens.dart';

/// Layout-layer tokens resolved from UI scale and content density.
/// Forui theme data governs what components look like; these tokens govern
/// how pages lay content out.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.uiScale,
    required this.density,
    required this.spacingXs,
    required this.spacingSm,
    required this.spacingMd,
    required this.spacingLg,
    required this.spacingXl,
    required this.spacingXxl,
    required this.spacingXxxl,
    required this.sectionGap,
    required this.listRowPaddingV,
    required this.formGap,
    required this.dialogGap,
    required this.radiusXs,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.iconSm,
    required this.iconMd,
    required this.iconLg,
    required this.titleBarHeight,
    required this.sidebarWidth,
    required this.contentMaxWidth,
    required this.windowMinWidth,
    required this.windowMinHeight,
    required this.motionFast,
    required this.motionNormal,
    required this.motionSlow,
  });

  factory AppTokens.resolve({required double uiScale, required ContentDensity density}) {
    final s = uiScale.clamp(0.8, 1.5);
    final d = density.factor;
    double r(double base) => (base * s);
    double rhythm(double base) => base * s * d;
    double icon(double base) => (base * s).clamp(16, 32);

    return AppTokens(
      uiScale: s,
      density: density,
      spacingXs: r(BaseTokens.spacingXs),
      spacingSm: r(BaseTokens.spacingSm),
      spacingMd: r(BaseTokens.spacingMd),
      spacingLg: r(BaseTokens.spacingLg),
      spacingXl: r(BaseTokens.spacingXl),
      spacingXxl: r(BaseTokens.spacingXxl),
      spacingXxxl: r(BaseTokens.spacingXxxl),
      sectionGap: rhythm(BaseTokens.sectionGap),
      listRowPaddingV: rhythm(BaseTokens.listRowPaddingV),
      formGap: rhythm(BaseTokens.formGap),
      dialogGap: rhythm(BaseTokens.dialogGap),
      radiusXs: r(BaseTokens.radiusXs),
      radiusSm: r(BaseTokens.radiusSm),
      radiusMd: r(BaseTokens.radiusMd),
      radiusLg: r(BaseTokens.radiusLg),
      radiusXl: r(BaseTokens.radiusXl),
      iconSm: icon(BaseTokens.iconSm),
      iconMd: icon(BaseTokens.iconMd),
      iconLg: icon(BaseTokens.iconLg),
      titleBarHeight: BaseTokens.titleBarHeight,
      sidebarWidth: (BaseTokens.sidebarWidth * s).clamp(210, 310),
      contentMaxWidth: BaseTokens.contentMaxWidth,
      windowMinWidth: (BaseTokens.windowMinWidth * s).roundToDouble(),
      windowMinHeight: (BaseTokens.windowMinHeight * s).roundToDouble(),
      motionFast: const Duration(milliseconds: BaseTokens.motionFast),
      motionNormal: const Duration(milliseconds: BaseTokens.motionNormal),
      motionSlow: const Duration(milliseconds: BaseTokens.motionSlow),
    );
  }

  final double uiScale;
  final ContentDensity density;
  final double spacingXs;
  final double spacingSm;
  final double spacingMd;
  final double spacingLg;
  final double spacingXl;
  final double spacingXxl;
  final double spacingXxxl;
  final double sectionGap;
  final double listRowPaddingV;
  final double formGap;
  final double dialogGap;
  final double radiusXs;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double iconSm;
  final double iconMd;
  final double iconLg;
  final double titleBarHeight;
  final double sidebarWidth;
  final double contentMaxWidth;
  final double windowMinWidth;
  final double windowMinHeight;
  final Duration motionFast;
  final Duration motionNormal;
  final Duration motionSlow;

  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ?? AppTokens.resolve(uiScale: 1, density: ContentDensity.standard);

  @override
  AppTokens copyWith({
    double? uiScale,
    ContentDensity? density,
    double? spacingXs,
    double? spacingSm,
    double? spacingMd,
    double? spacingLg,
    double? spacingXl,
    double? spacingXxl,
    double? spacingXxxl,
    double? sectionGap,
    double? listRowPaddingV,
    double? formGap,
    double? dialogGap,
    double? radiusXs,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? iconSm,
    double? iconMd,
    double? iconLg,
    double? titleBarHeight,
    double? sidebarWidth,
    double? contentMaxWidth,
    double? windowMinWidth,
    double? windowMinHeight,
    Duration? motionFast,
    Duration? motionNormal,
    Duration? motionSlow,
  }) => AppTokens(
    uiScale: uiScale ?? this.uiScale,
    density: density ?? this.density,
    spacingXs: spacingXs ?? this.spacingXs,
    spacingSm: spacingSm ?? this.spacingSm,
    spacingMd: spacingMd ?? this.spacingMd,
    spacingLg: spacingLg ?? this.spacingLg,
    spacingXl: spacingXl ?? this.spacingXl,
    spacingXxl: spacingXxl ?? this.spacingXxl,
    spacingXxxl: spacingXxxl ?? this.spacingXxxl,
    sectionGap: sectionGap ?? this.sectionGap,
    listRowPaddingV: listRowPaddingV ?? this.listRowPaddingV,
    formGap: formGap ?? this.formGap,
    dialogGap: dialogGap ?? this.dialogGap,
    radiusXs: radiusXs ?? this.radiusXs,
    radiusSm: radiusSm ?? this.radiusSm,
    radiusMd: radiusMd ?? this.radiusMd,
    radiusLg: radiusLg ?? this.radiusLg,
    radiusXl: radiusXl ?? this.radiusXl,
    iconSm: iconSm ?? this.iconSm,
    iconMd: iconMd ?? this.iconMd,
    iconLg: iconLg ?? this.iconLg,
    titleBarHeight: titleBarHeight ?? this.titleBarHeight,
    sidebarWidth: sidebarWidth ?? this.sidebarWidth,
    contentMaxWidth: contentMaxWidth ?? this.contentMaxWidth,
    windowMinWidth: windowMinWidth ?? this.windowMinWidth,
    windowMinHeight: windowMinHeight ?? this.windowMinHeight,
    motionFast: motionFast ?? this.motionFast,
    motionNormal: motionNormal ?? this.motionNormal,
    motionSlow: motionSlow ?? this.motionSlow,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => a + (b - a) * t;
    return AppTokens(
      uiScale: l(uiScale, other.uiScale),
      density: t < 0.5 ? density : other.density,
      spacingXs: l(spacingXs, other.spacingXs),
      spacingSm: l(spacingSm, other.spacingSm),
      spacingMd: l(spacingMd, other.spacingMd),
      spacingLg: l(spacingLg, other.spacingLg),
      spacingXl: l(spacingXl, other.spacingXl),
      spacingXxl: l(spacingXxl, other.spacingXxl),
      spacingXxxl: l(spacingXxxl, other.spacingXxxl),
      sectionGap: l(sectionGap, other.sectionGap),
      listRowPaddingV: l(listRowPaddingV, other.listRowPaddingV),
      formGap: l(formGap, other.formGap),
      dialogGap: l(dialogGap, other.dialogGap),
      radiusXs: l(radiusXs, other.radiusXs),
      radiusSm: l(radiusSm, other.radiusSm),
      radiusMd: l(radiusMd, other.radiusMd),
      radiusLg: l(radiusLg, other.radiusLg),
      radiusXl: l(radiusXl, other.radiusXl),
      iconSm: l(iconSm, other.iconSm),
      iconMd: l(iconMd, other.iconMd),
      iconLg: l(iconLg, other.iconLg),
      titleBarHeight: l(titleBarHeight, other.titleBarHeight),
      sidebarWidth: l(sidebarWidth, other.sidebarWidth),
      contentMaxWidth: l(contentMaxWidth, other.contentMaxWidth),
      windowMinWidth: l(windowMinWidth, other.windowMinWidth),
      windowMinHeight: l(windowMinHeight, other.windowMinHeight),
      motionFast: Duration(milliseconds: l(motionFast.inMilliseconds.toDouble(), other.motionFast.inMilliseconds.toDouble()).round()),
      motionNormal: Duration(milliseconds: l(motionNormal.inMilliseconds.toDouble(), other.motionNormal.inMilliseconds.toDouble()).round()),
      motionSlow: Duration(milliseconds: l(motionSlow.inMilliseconds.toDouble(), other.motionSlow.inMilliseconds.toDouble()).round()),
    );
  }
}
