import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedBadgeVariant { solid, outline, weak }

enum SeedBadgeTone { neutral, brand, informative, positive, warning, critical }

enum SeedBadgeSize { medium, large }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX3 = 12;
const double _dimensionX3_5 = 14;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _outlineStrokeWidth = 1;

class SeedBadge extends StatelessWidget {
  const SeedBadge({
    super.key,
    required this.label,
    this.prefix,
    this.action,
    this.onAction,
    this.variant = SeedBadgeVariant.solid,
    this.tone = SeedBadgeTone.neutral,
    this.size = SeedBadgeSize.medium,
    this.semanticLabel,
  }) : assert(!(prefix != null && action != null),
            'Provide either prefix or action, not both.');

  final String label;
  final Widget? prefix;
  final Widget? action;
  final VoidCallback? onAction;
  final SeedBadgeVariant variant;
  final SeedBadgeTone tone;
  final SeedBadgeSize size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedBadgeMetrics metrics = _SeedBadgeMetrics.resolve(size, radii);
    final _SeedBadgePalette palette =
        _resolvePalette(tone: tone, variant: variant, colors: colors);
    final FontWeight labelWeight = variant == SeedBadgeVariant.weak
        ? SeedTypography.medium
        : SeedTypography.bold;
    final TextStyle labelStyle = SeedTypography.fromScale(
      metrics.labelScale,
      weight: labelWeight,
    ).copyWith(color: palette.contentColor);
    final Widget labelWidget = Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: labelStyle,
    );
    final Widget? prefixValue = prefix;
    final Widget? actionValue = action;
    final List<Widget> children = <Widget>[];
    if (prefixValue != null) {
      children.add(
        SizedBox(
          width: metrics.prefixSize,
          height: metrics.prefixSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: palette.contentColor,
                size: metrics.prefixSize,
              ),
              child: prefixValue,
            ),
          ),
        ),
      );
      children.add(SizedBox(width: metrics.gap));
    }
    children.add(Flexible(child: labelWidget));
    if (actionValue != null) {
      children.add(SizedBox(width: metrics.gap));
      children.add(
        SizedBox(
          width: metrics.actionSize,
          height: metrics.actionSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: palette.contentColor,
                size: metrics.actionSize,
              ),
              child: onAction == null
                  ? actionValue
                  : SeedPressSurface(
                      onTap: onAction,
                      enabled: true,
                      isButton: true,
                      focusRingInside: true,
                      borderRadius: BorderRadius.circular(metrics.radius),
                      minWidth: metrics.actionSize,
                      minHeight: metrics.actionSize,
                      padding: EdgeInsets.zero,
                      child: actionValue,
                    ),
            ),
          ),
        ),
      );
    }
    Widget root = Container(
      constraints: BoxConstraints(minHeight: metrics.minHeight),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.paddingX,
        vertical: metrics.paddingY,
      ),
      decoration: BoxDecoration(
        color: palette.backgroundColor,
        borderRadius: BorderRadius.circular(metrics.radius),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(metrics.radius),
        border: palette.border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
    if (semanticLabel != null) {
      root = Semantics(
        container: true,
        label: semanticLabel,
        child: root,
      );
    }
    return root;
  }
}

class _SeedBadgeMetrics {
  const _SeedBadgeMetrics({
    required this.minHeight,
    required this.paddingX,
    required this.paddingY,
    required this.gap,
    required this.radius,
    required this.prefixSize,
    required this.actionSize,
    required this.labelScale,
  });

  final double minHeight;
  final double paddingX;
  final double paddingY;
  final double gap;
  final double radius;
  final double prefixSize;
  final double actionSize;
  final int labelScale;

  static _SeedBadgeMetrics resolve(SeedBadgeSize size, SeedRadii radii) {
    switch (size) {
      case SeedBadgeSize.medium:
        return _SeedBadgeMetrics(
          minHeight: _dimensionX5,
          paddingX: _dimensionX1_5,
          paddingY: _dimensionX0_5,
          gap: _dimensionX0_5,
          radius: radii.r1,
          prefixSize: _dimensionX3,
          actionSize: _dimensionX3,
          labelScale: 1,
        );
      case SeedBadgeSize.large:
        return _SeedBadgeMetrics(
          minHeight: _dimensionX6,
          paddingX: _dimensionX2,
          paddingY: _dimensionX1,
          gap: _dimensionX0_5,
          radius: radii.r15,
          prefixSize: _dimensionX3_5,
          actionSize: _dimensionX3_5,
          labelScale: 2,
        );
    }
  }
}

class _SeedBadgePalette {
  const _SeedBadgePalette({
    required this.backgroundColor,
    required this.contentColor,
    this.border,
  });

  final Color? backgroundColor;
  final Color contentColor;
  final BoxBorder? border;
}

_SeedBadgePalette _resolvePalette({
  required SeedBadgeTone tone,
  required SeedBadgeVariant variant,
  required SeedColors colors,
}) {
  switch (tone) {
    case SeedBadgeTone.neutral:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgNeutralWeak,
            contentColor: colors.fgNeutralMuted,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.palette.gray800,
            contentColor: colors.fgOnNeutralSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgNeutralMuted,
            border: Border.all(
              color: colors.strokeNeutralWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
    case SeedBadgeTone.brand:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgBrandWeak,
            contentColor: colors.fgBrandContrast,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.bgBrandSolid,
            contentColor: colors.fgOnBrandSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgBrand,
            border: Border.all(
              color: colors.strokeBrandWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
    case SeedBadgeTone.informative:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgInformativeWeak,
            contentColor: colors.fgInformativeContrast,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.bgInformativeSolid,
            contentColor: colors.fgOnInformativeSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgInformative,
            border: Border.all(
              color: colors.strokeInformativeWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
    case SeedBadgeTone.positive:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgPositiveWeak,
            contentColor: colors.fgPositiveContrast,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.bgPositiveSolid,
            contentColor: colors.fgOnPositiveSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgPositive,
            border: Border.all(
              color: colors.strokePositiveWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
    case SeedBadgeTone.warning:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgWarningWeak,
            contentColor: colors.fgWarningContrast,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.bgWarningSolid,
            contentColor: colors.fgOnWarningSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgWarning,
            border: Border.all(
              color: colors.strokeWarningWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
    case SeedBadgeTone.critical:
      switch (variant) {
        case SeedBadgeVariant.weak:
          return _SeedBadgePalette(
            backgroundColor: colors.bgCriticalWeak,
            contentColor: colors.fgCriticalContrast,
          );
        case SeedBadgeVariant.solid:
          return _SeedBadgePalette(
            backgroundColor: colors.bgCriticalSolid,
            contentColor: colors.fgOnCriticalSolid,
          );
        case SeedBadgeVariant.outline:
          return _SeedBadgePalette(
            backgroundColor: null,
            contentColor: colors.fgCritical,
            border: Border.all(
              color: colors.strokeCriticalWeak,
              width: _outlineStrokeWidth,
            ),
          );
      }
  }
}
