import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedChipVariant {
  solid,
  outlineStrong,
  outlineWeak,
}

enum SeedChipSize {
  small,
  medium,
  large,
}

enum SeedChipLayout {
  withText,
  iconOnly,
}

class SeedChip extends StatelessWidget {
  const SeedChip({
    super.key,
    this.label,
    this.child,
    this.icon,
    this.prefixIcon,
    this.prefixAvatar,
    this.suffixIcon,
    this.onPressed,
    this.variant = SeedChipVariant.solid,
    this.size = SeedChipSize.medium,
    this.layout,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          prefixIcon == null || prefixAvatar == null,
          'Provide either prefixIcon or prefixAvatar, not both.',
        ),
        assert(
          label != null ||
              child != null ||
              icon != null ||
              prefixIcon != null ||
              prefixAvatar != null ||
              suffixIcon != null,
          'SeedChip requires a label, child, or icon.',
        );

  final String? label;
  final Widget? child;
  final Widget? icon;
  final Widget? prefixIcon;
  final Widget? prefixAvatar;
  final Widget? suffixIcon;
  final VoidCallback? onPressed;
  final SeedChipVariant variant;
  final SeedChipSize size;
  final SeedChipLayout? layout;
  final bool selected;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  static const double slotPadding = 6;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final SeedChipLayout effectiveLayout = layout ??
        ((label == null && child == null)
            ? SeedChipLayout.iconOnly
            : SeedChipLayout.withText);
    final _SeedChipMetrics metrics = _metricsFor(size, effectiveLayout);
    final _SeedChipColors chipColors = _colorsFor(variant, selected, colors);
    final bool disabled = !enabled;
    final Color contentColor = chipColors.content;
    final TextStyle labelStyle = typography.label.copyWith(color: contentColor);

    Widget buildIconSlot(Widget iconWidget, double iconSize) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: IconTheme(
          data: IconThemeData(color: contentColor, size: iconSize),
          child: iconWidget,
        ),
      );
    }

    Widget buildLabel() {
      return label != null
          ? Text(
              label!,
              style: labelStyle,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            )
          : DefaultTextStyle(
              style: labelStyle,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: child!,
            );
    }

    Widget content;
    if (effectiveLayout == SeedChipLayout.iconOnly) {
      final Widget? iconWidget = icon ?? prefixIcon ?? suffixIcon;
      if (iconWidget != null) {
        content = buildIconSlot(iconWidget, metrics.iconSize);
      } else if (label != null || child != null) {
        content = buildLabel();
      } else {
        content = SizedBox(
          width: metrics.avatarSize,
          height: metrics.avatarSize,
          child: prefixAvatar,
        );
      }
    } else {
      final Widget? leadingIcon = prefixIcon ?? icon;
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (leadingIcon != null)
            Padding(
              padding: const EdgeInsets.only(left: slotPadding),
              child: buildIconSlot(leadingIcon, metrics.prefixIconSize),
            ),
          if (prefixAvatar != null)
            SizedBox(
              width: metrics.avatarSize,
              height: metrics.avatarSize,
              child: prefixAvatar,
            ),
          if (label != null || child != null)
            Flexible(
              fit: FlexFit.loose,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: slotPadding),
                child: buildLabel(),
              ),
            ),
          if (suffixIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: slotPadding),
              child: buildIconSlot(suffixIcon!, metrics.suffixIconSize),
            ),
        ],
      );
    }

    final Widget chip = SeedPressSurface(
      onTap: disabled ? null : onPressed,
      enabled: !disabled,
      backgroundColor: chipColors.background,
      pressedBackgroundColor: chipColors.pressedBackground,
      borderRadius: BorderRadius.circular(radii.full),
      border: chipColors.border,
      padding: EdgeInsets.symmetric(horizontal: metrics.paddingX),
      minWidth: metrics.minWidth,
      minHeight: metrics.height,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      child: content,
    );

    return Semantics(
      selected: selected,
      child: disabled ? Opacity(opacity: 0.5, child: chip) : chip,
    );
  }

  static _SeedChipMetrics _metricsFor(
      SeedChipSize size, SeedChipLayout layout) {
    switch (size) {
      case SeedChipSize.small:
        return _SeedChipMetrics(
          height: 32,
          paddingX: 6,
          minWidth: layout == SeedChipLayout.iconOnly ? 32 : 44,
          prefixIconSize: 14,
          suffixIconSize: 14,
          iconSize: 14,
          avatarSize: 20,
        );
      case SeedChipSize.medium:
        return _SeedChipMetrics(
          height: 36,
          paddingX: 8,
          minWidth: layout == SeedChipLayout.iconOnly ? 36 : 48,
          prefixIconSize: 16,
          suffixIconSize: 14,
          iconSize: 16,
          avatarSize: 24,
        );
      case SeedChipSize.large:
        return _SeedChipMetrics(
          height: 40,
          paddingX: 10,
          minWidth: layout == SeedChipLayout.iconOnly ? 40 : 52,
          prefixIconSize: 16,
          suffixIconSize: 16,
          iconSize: 16,
          avatarSize: 28,
        );
    }
  }

  static _SeedChipColors _colorsFor(
    SeedChipVariant variant,
    bool selected,
    SeedColors colors,
  ) {
    switch (variant) {
      case SeedChipVariant.solid:
        if (selected) {
          return _SeedChipColors(
            background: colors.bgNeutralSolid,
            pressedBackground: colors.bgNeutralSolidPressed,
            content: colors.fgOnNeutralSolid,
          );
        }
        return _SeedChipColors(
          background: colors.bgNeutralWeakAlpha,
          pressedBackground: colors.bgNeutralWeakAlphaPressed,
          content: colors.fgNeutral,
        );
      case SeedChipVariant.outlineStrong:
        if (selected) {
          return _SeedChipColors(
            background: colors.bgNeutralSolid,
            pressedBackground: colors.bgNeutralSolidPressed,
            content: colors.fgOnNeutralSolid,
            border: Border.all(color: colors.strokeNeutralWeak, width: 1),
          );
        }
        return _SeedChipColors(
          background: colors.bgTransparent,
          pressedBackground: colors.bgTransparentPressed,
          content: colors.fgNeutral,
          border: Border.all(color: colors.strokeNeutralWeak, width: 1),
        );
      case SeedChipVariant.outlineWeak:
        if (selected) {
          return _SeedChipColors(
            background: colors.bgNeutralWeak,
            pressedBackground: colors.bgNeutralWeakPressed,
            content: colors.fgNeutral,
            border: Border.all(color: colors.strokeNeutralContrast, width: 1),
          );
        }
        return _SeedChipColors(
          background: colors.bgTransparent,
          pressedBackground: colors.bgTransparentPressed,
          content: colors.fgNeutral,
          border: Border.all(color: colors.strokeNeutralWeak, width: 1),
        );
    }
  }
}

class _SeedChipMetrics {
  const _SeedChipMetrics({
    required this.height,
    required this.paddingX,
    required this.minWidth,
    required this.prefixIconSize,
    required this.suffixIconSize,
    required this.iconSize,
    required this.avatarSize,
  });

  final double height;
  final double paddingX;
  final double minWidth;
  final double prefixIconSize;
  final double suffixIconSize;
  final double iconSize;
  final double avatarSize;
}

class _SeedChipColors {
  const _SeedChipColors({
    required this.background,
    required this.pressedBackground,
    required this.content,
    this.border,
  });

  final Color background;
  final Color pressedBackground;
  final Color content;
  final BoxBorder? border;
}
