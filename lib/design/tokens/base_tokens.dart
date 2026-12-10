/// Base layout numbers. The single source of numeric layout values.
/// Multiplied by UI scale at resolution time (see [AppTokens]).
abstract final class BaseTokens {
  // Spacing (4dp grid).
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 24;
  static const double spacingXxl = 32;
  static const double spacingXxxl = 48;

  // Vertical rhythm.
  static const double sectionGap = 24;
  static const double listRowPaddingV = 12;
  static const double formGap = 12;
  static const double dialogGap = 16;

  // Radius.
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 28;

  // Icons.
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  // Container sizes.
  static const double titleBarHeight = 34;
  static const double sidebarWidth = 236;
  static const double contentMaxWidth = 980;
  static const double windowMinWidth = 960;
  static const double windowMinHeight = 620;

  // Motion (ms).
  static const int motionFast = 150;
  static const int motionNormal = 250;
  static const int motionSlow = 400;
}

/// Content density multipliers applied to vertical rhythm only.
enum ContentDensity {
  compact(0.85),
  standard(1.0),
  comfortable(1.15);

  const ContentDensity(this.factor);
  final double factor;
}
