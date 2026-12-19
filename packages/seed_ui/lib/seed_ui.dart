import 'package:material_ui/material_ui.dart';

import 'src/tokens/seed_colors.dart';
import 'src/tokens/seed_radii.dart';
import 'src/tokens/seed_typography.dart';

export 'src/tokens/seed_colors.dart';
export 'src/tokens/seed_haptics.dart';
export 'src/tokens/seed_motion.dart';
export 'src/tokens/seed_radii.dart';
export 'src/tokens/seed_typography.dart';
export 'src/widgets/seed_app_bar.dart';
export 'src/widgets/seed_avatar.dart';
export 'src/widgets/seed_badge.dart';
export 'src/widgets/seed_bottom_sheet.dart';
export 'src/widgets/seed_checkbox.dart';
export 'src/widgets/seed_button.dart';
export 'src/widgets/seed_callout.dart';
export 'src/widgets/seed_card.dart';
export 'src/widgets/seed_chip.dart';
export 'src/widgets/seed_dialog.dart';
export 'src/widgets/seed_divider.dart';
export 'src/widgets/seed_menu_sheet.dart';
export 'src/widgets/seed_press_surface.dart';
export 'src/widgets/seed_progress_circle.dart';
export 'src/widgets/seed_radio.dart';
export 'src/widgets/seed_snackbar.dart';
export 'src/widgets/seed_switch.dart';
export 'src/widgets/seed_text_field.dart';

abstract final class SeedTheme {
  static ThemeData light({
    SeedColors? colors,
    SeedRadii? radii,
    SeedTypography? typography,
    SeedPalette? palette,
  }) {
    return _build(
      brightness: Brightness.light,
      colors: colors,
      radii: radii,
      typography: typography,
      palette: palette,
    );
  }

  static ThemeData dark({
    SeedColors? colors,
    SeedRadii? radii,
    SeedTypography? typography,
    SeedPalette? palette,
  }) {
    return _build(
      brightness: Brightness.dark,
      colors: colors,
      radii: radii,
      typography: typography,
      palette: palette,
    );
  }

  static ThemeData fromBrightness(
    Brightness brightness, {
    SeedColors? colors,
    SeedRadii? radii,
    SeedTypography? typography,
    SeedPalette? palette,
  }) {
    return _build(
      brightness: brightness,
      colors: colors,
      radii: radii,
      typography: typography,
      palette: palette,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    SeedColors? colors,
    SeedRadii? radii,
    SeedTypography? typography,
    SeedPalette? palette,
  }) {
    final SeedColors baseColors =
        colors ?? SeedColors.forBrightness(brightness);
    final SeedColors resolvedColors =
        palette == null ? baseColors : baseColors.copyWith(palette: palette);
    final SeedPalette resolvedPalette = resolvedColors.palette;
    final SeedRadii resolvedRadii = radii ?? SeedRadii.standard;
    final SeedTypography resolvedTypography =
        typography ?? SeedTypography.standard;

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: resolvedColors.bgBrandSolid,
      onPrimary: resolvedColors.fgOnBrandSolid,
      secondary: resolvedColors.bgNeutralSolid,
      onSecondary: resolvedColors.fgOnNeutralSolid,
      error: resolvedColors.bgCriticalSolid,
      onError: resolvedColors.fgOnCriticalSolid,
      surface: resolvedColors.bgLayer,
      onSurface: resolvedColors.fgNeutral,
    ).copyWith(
      primaryContainer: resolvedColors.bgBrandWeak,
      onPrimaryContainer: resolvedColors.fgBrandContrast,
      secondaryContainer: resolvedColors.bgNeutralWeak,
      onSecondaryContainer: resolvedColors.fgNeutral,
      errorContainer: resolvedColors.bgCriticalWeak,
      onErrorContainer: resolvedColors.fgCriticalContrast,
      surfaceContainerLowest: resolvedColors.bgLayer,
      surfaceContainerLow: resolvedColors.bgLayer,
      surfaceContainer: resolvedColors.bgLayer,
      surfaceContainerHigh: resolvedColors.bgLayerFloating,
      surfaceContainerHighest: resolvedColors.bgNeutralWeak,
      onSurfaceVariant: resolvedColors.fgNeutralMuted,
      outline: resolvedColors.strokeNeutralWeak,
      outlineVariant: resolvedColors.strokeNeutralSubtle,
      shadow: Colors.transparent,
      scrim: resolvedColors.bgOverlay,
      inverseSurface: resolvedColors.bgNeutralSolid,
      onInverseSurface: resolvedColors.fgOnNeutralSolid,
      inversePrimary: resolvedColors.bgBrandSolidPressed,
      surfaceTint: Colors.transparent,
    );

    final TextTheme textTheme = TextTheme(
      displayLarge: resolvedTypography.screenTitle,
      displayMedium: resolvedTypography.screenTitle,
      displaySmall: resolvedTypography.sectionTitle,
      headlineLarge: resolvedTypography.screenTitle,
      headlineMedium: resolvedTypography.screenTitle,
      headlineSmall: resolvedTypography.sectionTitle,
      titleLarge: resolvedTypography.sectionTitle,
      titleMedium: resolvedTypography.title,
      titleSmall: resolvedTypography.labelStrong,
      bodyLarge: resolvedTypography.body,
      bodyMedium: resolvedTypography.bodySmall,
      bodySmall: resolvedTypography.caption,
      labelLarge: resolvedTypography.labelStrong,
      labelMedium: resolvedTypography.label,
      labelSmall: resolvedTypography.caption,
    ).apply(
      bodyColor: resolvedColors.fgNeutral,
      displayColor: resolvedColors.fgNeutral,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: resolvedColors.bgLayerBasement,
      canvasColor: resolvedColors.bgLayer,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        resolvedColors,
        resolvedPalette,
        resolvedRadii,
        resolvedTypography,
      ],
    );
  }
}

extension SeedThemeContext on BuildContext {
  SeedColors get seedColors => SeedColors.of(this);
  SeedPalette get seedPalette => seedColors.palette;
  SeedRadii get seedRadii => SeedRadii.of(this);
  SeedTypography get seedTypography => SeedTypography.of(this);
}
