import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/design/tokens/app_tokens.dart';
import 'package:tunnel_deck_app/design/tokens/base_tokens.dart';

void main() {
  group('AppTokens.resolve', () {
    test('spacing and radius scale linearly with uiScale', () {
      final base = AppTokens.resolve(uiScale: 1.0, density: ContentDensity.standard);
      final large = AppTokens.resolve(uiScale: 1.5, density: ContentDensity.standard);
      expect(base.spacingMd, 12);
      expect(large.spacingMd, 18);
      expect(base.radiusLg, 16);
      expect(large.radiusLg, 24);
      expect(large.windowMinWidth, (BaseTokens.windowMinWidth * 1.5).roundToDouble());
    });

    test('density only affects vertical rhythm, not spacing', () {
      final compact = AppTokens.resolve(uiScale: 1.0, density: ContentDensity.compact);
      final comfortable = AppTokens.resolve(uiScale: 1.0, density: ContentDensity.comfortable);
      expect(compact.spacingMd, comfortable.spacingMd);
      expect(compact.sectionGap, lessThan(comfortable.sectionGap));
      expect(compact.sectionGap, closeTo(BaseTokens.sectionGap * 0.85, 0.001));
    });

    test('icon sizes clamp to [16, 32]', () {
      final small = AppTokens.resolve(uiScale: 0.8, density: ContentDensity.standard);
      final large = AppTokens.resolve(uiScale: 1.5, density: ContentDensity.standard);
      expect(small.iconSm, 16);
      expect(large.iconLg, 32);
    });

    test('sidebar width stays within its clamp', () {
      final small = AppTokens.resolve(uiScale: 0.8, density: ContentDensity.standard);
      final large = AppTokens.resolve(uiScale: 1.5, density: ContentDensity.standard);
      expect(small.sidebarWidth, greaterThanOrEqualTo(210));
      expect(large.sidebarWidth, lessThanOrEqualTo(310));
    });

    test('copyWith and lerp preserve fields', () {
      final tokens = AppTokens.resolve(uiScale: 1.0, density: ContentDensity.standard);
      expect(tokens.copyWith(spacingMd: 99).spacingMd, 99);
      expect(tokens.copyWith(spacingMd: 99).spacingSm, tokens.spacingSm);
      final other = tokens.copyWith(spacingMd: 24);
      expect(tokens.lerp(other, 0.5).spacingMd, 18);
      expect(tokens.lerp(null, 0.5), tokens);
    });
  });
}
