import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

void main() {
  group('SeedColors', () {
    test('exposes source-backed light and dark semantic colors', () {
      expect(SeedColors.light.bgLayer, const Color(0xFFFFFFFF));
      expect(SeedColors.light.bgLayer, SeedColors.light.bgLayerDefault);
      expect(SeedColors.light.bgLayerDefaultPressed, const Color(0xFFF7F8F9));
      expect(SeedColors.light.bgLayerFloating, const Color(0xFFFFFFFF));
      expect(SeedColors.light.bgLayerBasement, const Color(0xFFF3F4F5));
      expect(SeedColors.light.fgNeutral, const Color(0xFF1A1C20));
      expect(SeedColors.light.fgNeutralMuted, const Color(0xFF555D6D));
      expect(SeedColors.light.bgBrandSolid, const Color(0xFFFF6600));
      expect(SeedColors.light.bgCriticalSolid, const Color(0xFFFA342C));
      expect(SeedColors.light.bgOverlay, const Color(0x74000000));
      expect(SeedColors.light.strokeNeutralWeak, const Color(0x23000F33));
      expect(SeedColors.light.bgTransparent, const Color(0x00000000));
      expect(SeedColors.light.palette.gray00, const Color(0xFFFFFFFF));
      expect(SeedColors.light.palette.carrot600, const Color(0xFFFF6600));

      expect(SeedColors.dark.bgLayer, const Color(0xFF16171B));
      expect(SeedColors.dark.bgLayer, SeedColors.dark.bgLayerDefault);
      expect(SeedColors.dark.bgLayerDefaultPressed, const Color(0xFF2B2E35));
      expect(SeedColors.dark.bgLayerFloating, const Color(0xFF1D2025));
      expect(SeedColors.dark.fgNeutral, const Color(0xFFF3F4F5));
      expect(SeedColors.dark.bgNeutralSolid, const Color(0xFFF3F4F5));
      expect(SeedColors.dark.bgCriticalSolid, const Color(0xFFF73526));
      expect(SeedColors.dark.strokeNeutralWeak, const Color(0x46D0DEFF));
      expect(SeedColors.dark.bgTransparent, const Color(0x00FFFFFF));
      expect(SeedColors.dark.palette.gray00, const Color(0xFF000000));
    });

    test('forBrightness resolves both themes', () {
      expect(
          SeedColors.forBrightness(Brightness.light), same(SeedColors.light));
      expect(SeedColors.forBrightness(Brightness.dark), same(SeedColors.dark));
    });

    test('copyWith only overrides requested fields', () {
      final SeedColors changed = SeedColors.light.copyWith(
        bgLayer: const Color(0xFF123456),
        fgNeutral: const Color(0xFF654321),
      );
      expect(changed.bgLayer, const Color(0xFF123456));
      expect(changed.bgLayerDefault, const Color(0xFF123456));
      expect(changed.fgNeutral, const Color(0xFF654321));
      expect(changed.bgBrandSolid, SeedColors.light.bgBrandSolid);
      expect(changed.palette, same(SeedColors.light.palette));
    });

    test('lerp interpolates semantic colors and palette', () {
      final SeedColors mid = SeedColors.light.lerp(SeedColors.dark, 0.5);
      expect(
        mid.bgLayer,
        Color.lerp(SeedColors.light.bgLayer, SeedColors.dark.bgLayer, 0.5),
      );
      expect(
        mid.palette.carrot600,
        Color.lerp(SeedColors.light.palette.carrot600,
            SeedColors.dark.palette.carrot600, 0.5),
      );
      expect(SeedColors.light.lerp(null, 0.5), same(SeedColors.light));
      expect(SeedColors.light.lerp(SeedColors.dark, 1).bgLayer,
          SeedColors.dark.bgLayer);
    });

    test('palette supports copyWith and lerp', () {
      final SeedPalette changed =
          SeedPalette.light.copyWith(gray00: const Color(0xFF010203));
      expect(changed.gray00, const Color(0xFF010203));
      expect(changed.gray100, SeedPalette.light.gray100);
      final SeedPalette mid = SeedPalette.light.lerp(SeedPalette.dark, 0.5);
      expect(
        mid.gray00,
        Color.lerp(SeedPalette.light.gray00, SeedPalette.dark.gray00, 0.5),
      );
      expect(SeedPalette.light.lerp(null, 0.5), same(SeedPalette.light));
    });

    test('supports value equality and hashCode', () {
      expect(SeedColors.light.copyWith(), SeedColors.light);
      expect(SeedColors.light.copyWith().hashCode, SeedColors.light.hashCode);
      expect(SeedColors.light.lerp(SeedColors.dark, 1), SeedColors.dark);
      expect(SeedColors.light == SeedColors.dark, isFalse);
      expect(SeedColors.light.copyWith(bgLayer: const Color(0xFF010203)),
          isNot(SeedColors.light));
      expect(SeedPalette.light.copyWith(), SeedPalette.light);
      expect(SeedPalette.light.copyWith().hashCode, SeedPalette.light.hashCode);
      expect(SeedPalette.light.lerp(SeedPalette.dark, 1), SeedPalette.dark);
      expect(SeedPalette.light == SeedPalette.dark, isFalse);
    });
  });

  group('SeedRadii', () {
    test('exposes source radius values and aliases', () {
      const SeedRadii radii = SeedRadii();
      expect(radii.r05, 2);
      expect(radii.r1, 4);
      expect(radii.r15, 6);
      expect(radii.r2, 8);
      expect(radii.r25, 10);
      expect(radii.r3, 12);
      expect(radii.r35, 14);
      expect(radii.r4, 16);
      expect(radii.r5, 20);
      expect(radii.r6, 24);
      expect(radii.full, 9999);
      expect(radii.md, 12);
      expect(radii.md, radii.r3);
      expect(radii.xs, radii.r1);
      expect(radii.sm, radii.r2);
      expect(radii.lg, radii.r4);
      expect(radii.xl, radii.r5);
      expect(radii.xxl, radii.r6);
    });

    test('copyWith and lerp update radius values', () {
      const SeedRadii radii = SeedRadii();
      final SeedRadii changed = radii.copyWith(r3: 20, full: 100);
      expect(changed.md, 20);
      expect(changed.r3, 20);
      expect(changed.r2, 8);
      expect(changed.full, 100);
      final SeedRadii lerped = radii.lerp(const SeedRadii(r3: 32), 0.5);
      expect(lerped.r3, 22);
      expect(lerped.r2, 8);
      expect(radii.lerp(null, 0.5), same(radii));
    });

    test('supports value equality and hashCode', () {
      expect(const SeedRadii(r3: 20), const SeedRadii(r3: 20));
      expect(const SeedRadii().copyWith(), const SeedRadii());
      expect(
          const SeedRadii(r3: 20).hashCode, const SeedRadii(r3: 20).hashCode);
      expect(const SeedRadii().lerp(const SeedRadii(r3: 32), 1),
          const SeedRadii(r3: 32));
      expect(const SeedRadii(r3: 20) == const SeedRadii(), isFalse);
    });
  });

  group('SeedTypography', () {
    test('exposes source-backed semantic text styles', () {
      const SeedTypography typography = SeedTypography();
      expect(typography.title.fontSize, 16);
      expect(typography.title.height, closeTo(22 / 16, 0.000001));
      expect(typography.title.fontWeight, FontWeight.w700);
      expect(typography.screenTitle.fontSize, 26);
      expect(typography.screenTitle.height, closeTo(35 / 26, 0.000001));
      expect(typography.screenTitle.fontWeight, FontWeight.w700);
      expect(typography.sectionTitle.fontSize, 22);
      expect(typography.sectionTitle.height, closeTo(30 / 22, 0.000001));
      expect(typography.articleBody.fontSize, 16);
      expect(typography.articleBody.height, closeTo(24 / 16, 0.000001));
      expect(typography.articleBody.fontWeight, FontWeight.w400);
      expect(typography.body.fontSize, 16);
      expect(typography.body.height, closeTo(22 / 16, 0.000001));
      expect(typography.label.fontWeight, FontWeight.w500);
      expect(typography.labelStrong.fontWeight, FontWeight.w700);
      expect(typography.caption.fontSize, 13);
      expect(typography.buttonLarge.fontSize, 18);
      expect(typography.buttonLarge.height, closeTo(24 / 18, 0.000001));
      expect(typography.buttonXSmall.fontSize, 13);
      expect(SeedTypography.regular, FontWeight.w400);
      expect(SeedTypography.medium, FontWeight.w500);
      expect(SeedTypography.bold, FontWeight.w700);
      final Map<String, TextStyle> styles = <String, TextStyle>{
        'screenTitle': typography.screenTitle,
        'sectionTitle': typography.sectionTitle,
        'title': typography.title,
        'articleBody': typography.articleBody,
        'articleNote': typography.articleNote,
        'body': typography.body,
        'bodySmall': typography.bodySmall,
        'label': typography.label,
        'labelStrong': typography.labelStrong,
        'caption': typography.caption,
        'buttonLarge': typography.buttonLarge,
        'buttonXSmall': typography.buttonXSmall,
      };
      for (final MapEntry<String, TextStyle> entry in styles.entries) {
        expect(entry.value.letterSpacing, 0, reason: entry.key);
      }
    });

    test('fromScale covers t1 through t14', () {
      final TextStyle t1 = SeedTypography.fromScale(1);
      expect(t1.fontSize, 11);
      expect(t1.height, closeTo(15 / 11, 0.000001));
      expect(t1.fontWeight, FontWeight.w400);
      expect(t1.letterSpacing, 0);
      final TextStyle t14 =
          SeedTypography.fromScale(14, weight: SeedTypography.bold);
      expect(t14.fontSize, 48);
      expect(t14.letterSpacing, 0);
      expect(t14.height, closeTo(60 / 48, 0.000001));
      expect(t14.fontWeight, FontWeight.w700);
      final TextStyle t5 =
          SeedTypography.fromScale(5, weight: SeedTypography.bold);
      expect(t5.fontSize, SeedTypography.standard.title.fontSize);
      expect(
          t5.height, closeTo(SeedTypography.standard.title.height!, 0.000001));
      expect(t5.fontWeight, SeedTypography.standard.title.fontWeight);
    });

    test('copyWith and lerp update text styles', () {
      const SeedTypography typography = SeedTypography();
      final SeedTypography changed = typography.copyWith(
        title: typography.title.copyWith(color: const Color(0xFF112233)),
      );
      expect(changed.title.color, const Color(0xFF112233));
      expect(changed.title.fontSize, 16);
      expect(changed.body, same(typography.body));
      final SeedTypography other = typography.copyWith(
        title: typography.title.copyWith(fontSize: 24),
      );
      final SeedTypography mid = typography.lerp(other, 0.5);
      expect(mid.title.fontSize, 20);
      expect(mid.body.fontSize, 16);
      expect(typography.lerp(null, 0.5), same(typography));
    });

    test('supports value equality and hashCode', () {
      expect(const SeedTypography().copyWith(), const SeedTypography());
      expect(const SeedTypography().hashCode, const SeedTypography().hashCode);
      final SeedTypography other = const SeedTypography().copyWith(
        title: const SeedTypography().title.copyWith(fontSize: 24),
      );
      expect(const SeedTypography().lerp(other, 1), other);
      expect(const SeedTypography() == other, isFalse);
    });
  });

  group('SeedMotion', () {
    test('exposes source-backed press constants', () {
      expect(SeedMotion.pressScale, 0.95);
      expect(SeedMotion.pressDown, const Duration(milliseconds: 150));
      expect(SeedMotion.pressRelease, const Duration(milliseconds: 150));
      expect(SeedMotion.d3, const Duration(milliseconds: 150));
      expect(SeedMotion.d4, const Duration(milliseconds: 200));
      expect(SeedMotion.d6, const Duration(milliseconds: 300));
      expect(SeedMotion.colorTransition, SeedMotion.d3);
      expect(SeedMotion.sheetEnter, SeedMotion.d6);
      expect(SeedMotion.sheetExit, SeedMotion.d4);
      const Cubic pressedCurve = Cubic(0, 0, 0.15, 1);
      expect(SeedMotion.pressCurve.transform(0.5), pressedCurve.transform(0.5));
      expect(SeedMotion.releaseCurve.transform(0.5),
          SeedMotion.pressCurve.transform(0.5));
      expect(SeedMotion.enter.transform(0.5),
          SeedMotion.pressCurve.transform(0.5));
      expect(SeedMotion.enterExpressive.transform(0.5), greaterThan(0));
      expect(SeedMotion.exit.transform(1), 1);
    });

    test('computes dynamic scale from source formula', () {
      expect(SeedMotion.scaleForSize(const Size(32, 32)),
          closeTo(30 / 32, 0.000001));
      expect(SeedMotion.scaleForSize(const Size(120, 48)),
          closeTo(46 / 48, 0.000001));
      expect(
        SeedMotion.scaleForSize(const Size(343, 48)),
        closeTo((343 / 4 - 2) / (343 / 4), 0.000001),
      );
      expect(SeedMotion.scaleForSize(const Size(22, 22)),
          closeTo(22 / 24, 0.000001));
      expect(
        SeedMotion.scaleForDimensions(width: 40, height: 40),
        closeTo(0.95, 0.000001),
      );
    });
  });

  group('SeedTheme', () {
    test('builds light theme with token extensions and NoSplash', () {
      final ThemeData theme = SeedTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.splashFactory, same(NoSplash.splashFactory));
      expect(theme.splashColor, Colors.transparent);
      expect(theme.highlightColor, Colors.transparent);
      expect(theme.extension<SeedColors>(), SeedColors.light);
      expect(theme.extension<SeedRadii>(), SeedRadii.standard);
      expect(theme.extension<SeedTypography>(), SeedTypography.standard);
      expect(theme.extension<SeedPalette>(), SeedPalette.light);
      expect(theme.scaffoldBackgroundColor, SeedColors.light.bgLayerFloating);
      expect(theme.colorScheme.primary, SeedColors.light.bgBrandSolid);
      expect(theme.colorScheme.surface, SeedColors.light.bgLayer);
      expect(theme.textTheme.bodyMedium?.letterSpacing, 0);
      expect(theme.textTheme.titleMedium?.letterSpacing, 0);
      expect(theme.textTheme.labelLarge?.letterSpacing, 0);
    });

    test('builds dark theme with dark tokens', () {
      final ThemeData theme = SeedTheme.dark();
      expect(theme.brightness, Brightness.dark);
      expect(theme.extension<SeedColors>(), SeedColors.dark);
      expect(theme.extension<SeedPalette>(), SeedPalette.dark);
      expect(theme.scaffoldBackgroundColor, SeedColors.dark.bgLayerFloating);
      expect(SeedTheme.fromBrightness(Brightness.dark).brightness,
          Brightness.dark);
    });

    test('supports token overrides and palette overrides', () {
      const SeedPalette palette = SeedPalette.light;
      const SeedRadii radii = SeedRadii(r3: 20);
      final ThemeData theme = SeedTheme.light(radii: radii, palette: palette);
      expect(theme.extension<SeedRadii>()?.r3, 20);
      expect(theme.extension<SeedPalette>(), same(palette));
      expect(theme.extension<SeedColors>()?.palette, same(palette));
    });
  });
}
