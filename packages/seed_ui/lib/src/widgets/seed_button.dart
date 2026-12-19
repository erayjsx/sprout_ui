import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedButtonVariant {
  brandSolid,
  neutralSolid,
  neutralWeak,
  criticalSolid,
  neutralOutline,
  brandOutline,
  ghost,
}

enum SeedButtonSize { xsmall, small, medium, large }

enum SeedButtonLayout { withText, iconOnly }

class SeedButton extends StatelessWidget {
  const SeedButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.variant = SeedButtonVariant.brandSolid,
    this.size = SeedButtonSize.medium,
    this.layout,
    this.prefixIcon,
    this.suffixIcon,
    this.icon,
    this.isLoading = false,
    this.loading = false,
    this.enabled = true,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.fontWeight,
    this.semanticLabel,
    this.autofocus = false,
    this.focusNode,
  })  : assert(label == null || child == null,
            'Provide either label or child, not both.'),
        assert(
          !(prefixIcon != null && suffixIcon != null),
          'Provide either prefixIcon or suffixIcon, not both.',
        ),
        assert(
          label != null ||
              child != null ||
              icon != null ||
              prefixIcon != null ||
              suffixIcon != null,
          'SeedButton requires a label, child, or icon.',
        );

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final SeedButtonVariant variant;
  final SeedButtonSize size;
  final SeedButtonLayout? layout;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? icon;
  final bool isLoading;
  final bool loading;
  final bool enabled;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final FontWeight? fontWeight;
  final String? semanticLabel;
  final bool autofocus;
  final FocusNode? focusNode;

  bool get _loading => isLoading || loading;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final SeedButtonLayout effectiveLayout = layout ??
        ((label == null && child == null && icon != null)
            ? SeedButtonLayout.iconOnly
            : SeedButtonLayout.withText);
    final bool iconOnly = effectiveLayout == SeedButtonLayout.iconOnly;
    final _SeedButtonMetrics metrics = _metricsFor(size, iconOnly, typography);
    final bool isLoadingNow = _loading;
    final bool disabled = !enabled || (onPressed == null && !isLoadingNow);
    final bool showLoading = isLoadingNow;
    final bool interactive = !disabled && !showLoading && onPressed != null;

    final _SeedButtonColors variantColors = _colorsFor(variant, colors);
    final Color background = disabled
        ? variantColors.disabledBackground
        : showLoading
            ? variantColors.loadingBackground
            : variantColors.background;
    final Color pressedBackground = disabled
        ? variantColors.disabledBackground
        : variantColors.pressedBackground;
    final Color contentColor =
        disabled ? variantColors.disabledContent : variantColors.content;
    final TextStyle textStyle = fontWeight == null
        ? metrics.textStyle
        : metrics.textStyle.copyWith(fontWeight: fontWeight);
    final BoxBorder? border = variantColors.border;
    final double radius = borderRadius ?? metrics.radius;

    Widget buildIcon(Widget iconWidget) {
      return SizedBox(
        width: metrics.iconSize,
        height: metrics.iconSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: contentColor, size: metrics.iconSize),
            child: iconWidget,
          ),
        ),
      );
    }

    Widget buildTextWidget() {
      return label != null
          ? Text(
              label!,
              style: textStyle.copyWith(color: contentColor),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            )
          : DefaultTextStyle(
              style: textStyle.copyWith(color: contentColor),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: child!,
            );
    }

    Widget mainContent;
    if (iconOnly) {
      final Widget? iconWidget = icon ?? prefixIcon ?? suffixIcon;
      mainContent =
          iconWidget != null ? buildIcon(iconWidget) : buildTextWidget();
    } else {
      final bool hasMain = label != null || child != null;
      mainContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (prefixIcon != null) ...<Widget>[
            buildIcon(prefixIcon!),
            if (hasMain) SizedBox(width: metrics.gap),
          ],
          if (hasMain) Flexible(fit: FlexFit.loose, child: buildTextWidget()),
          if (suffixIcon != null) ...<Widget>[
            if (hasMain) SizedBox(width: metrics.gap),
            buildIcon(suffixIcon!),
          ],
        ],
      );
    }

    Widget content = mainContent;
    if (showLoading) {
      content = Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Opacity(opacity: 0, child: mainContent),
          SizedBox(
            width: metrics.spinnerSize,
            height: metrics.spinnerSize,
            child: CircularProgressIndicator(
              value: null,
              strokeWidth: metrics.spinnerThickness,
              strokeCap: StrokeCap.round,
              backgroundColor: variantColors.spinnerTrack,
              valueColor:
                  AlwaysStoppedAnimation<Color>(variantColors.spinnerRange),
            ),
          ),
        ],
      );
    }

    final Widget button = SeedPressSurface(
      onTap: interactive ? onPressed : null,
      enabled: interactive,
      backgroundColor: background,
      pressedBackgroundColor: pressedBackground,
      borderRadius: BorderRadius.circular(radius),
      border: border,
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: metrics.paddingX,
            vertical: metrics.paddingY,
          ),
      minWidth: iconOnly ? metrics.minWidth : null,
      minHeight: metrics.minHeight,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      child: content,
    );

    if (width != null || height != null) {
      return SizedBox(
        width: width,
        height: height,
        child: button,
      );
    }
    return button;
  }

  static _SeedButtonMetrics _metricsFor(
    SeedButtonSize size,
    bool iconOnly,
    SeedTypography typography,
  ) {
    switch (size) {
      case SeedButtonSize.xsmall:
        return _SeedButtonMetrics(
          minHeight: 32,
          minWidth: 32,
          paddingX: iconOnly ? 6 : 14,
          paddingY: 6,
          gap: 4,
          iconSize: 14,
          radius: 9999,
          spinnerSize: 14,
          spinnerThickness: 2,
          textStyle: typography.buttonXSmall,
        );
      case SeedButtonSize.small:
        return _SeedButtonMetrics(
          minHeight: 36,
          minWidth: 36,
          paddingX: iconOnly ? 8 : 14,
          paddingY: 8,
          gap: 4,
          iconSize: iconOnly ? 16 : 14,
          radius: 8,
          spinnerSize: 14,
          spinnerThickness: 2,
          textStyle: typography.labelStrong,
        );
      case SeedButtonSize.medium:
        return _SeedButtonMetrics(
          minHeight: 40,
          minWidth: 40,
          paddingX: iconOnly ? 10 : 16,
          paddingY: 10,
          gap: 6,
          iconSize: iconOnly ? 18 : 16,
          radius: 8,
          spinnerSize: 16,
          spinnerThickness: 2,
          textStyle: typography.labelStrong,
        );
      case SeedButtonSize.large:
        return _SeedButtonMetrics(
          minHeight: 52,
          minWidth: 52,
          paddingX: iconOnly ? 14 : 20,
          paddingY: 14,
          gap: 8,
          iconSize: 22,
          radius: 12,
          spinnerSize: 18,
          spinnerThickness: 2,
          textStyle: typography.buttonLarge,
        );
    }
  }

  static _SeedButtonColors _colorsFor(
      SeedButtonVariant variant, SeedColors colors) {
    switch (variant) {
      case SeedButtonVariant.brandSolid:
        return _SeedButtonColors(
          background: colors.bgBrandSolid,
          pressedBackground: colors.bgBrandSolidPressed,
          loadingBackground: colors.bgBrandSolidPressed,
          disabledBackground: colors.bgDisabled,
          content: colors.fgOnBrandSolid,
          disabledContent: colors.fgDisabled,
          spinnerTrack: colors.palette.staticWhiteAlpha300,
          spinnerRange: colors.fgOnBrandSolid,
        );
      case SeedButtonVariant.neutralSolid:
        return _SeedButtonColors(
          background: colors.bgNeutralSolid,
          pressedBackground: colors.bgNeutralSolidPressed,
          loadingBackground: colors.bgNeutralSolidPressed,
          disabledBackground: colors.bgDisabled,
          content: colors.fgOnNeutralSolid,
          disabledContent: colors.fgDisabled,
          spinnerTrack: colors.palette.staticWhiteAlpha300,
          spinnerRange: colors.fgOnNeutralSolid,
        );
      case SeedButtonVariant.neutralWeak:
        return _SeedButtonColors(
          background: colors.bgNeutralWeak,
          pressedBackground: colors.bgNeutralWeakPressed,
          loadingBackground: colors.bgNeutralWeakPressed,
          disabledBackground: colors.bgDisabled,
          content: colors.fgNeutral,
          disabledContent: colors.fgDisabled,
          spinnerTrack: colors.palette.gray500,
          spinnerRange: colors.fgNeutral,
        );
      case SeedButtonVariant.criticalSolid:
        return _SeedButtonColors(
          background: colors.bgCriticalSolid,
          pressedBackground: colors.bgCriticalSolidPressed,
          loadingBackground: colors.bgCriticalSolidPressed,
          disabledBackground: colors.bgDisabled,
          content: colors.fgOnCriticalSolid,
          disabledContent: colors.fgDisabled,
          spinnerTrack: colors.palette.staticWhiteAlpha300,
          spinnerRange: colors.fgOnCriticalSolid,
        );
      case SeedButtonVariant.neutralOutline:
        return _SeedButtonColors(
          background: colors.bgTransparent,
          pressedBackground: colors.bgTransparentPressed,
          loadingBackground: colors.bgTransparent,
          disabledBackground: colors.bgTransparent,
          content: colors.fgNeutral,
          disabledContent: colors.fgDisabled,
          border: Border.all(color: colors.strokeNeutralWeak),
          spinnerTrack: colors.palette.gray500,
          spinnerRange: colors.fgNeutral,
        );
      case SeedButtonVariant.brandOutline:
        return _SeedButtonColors(
          background: colors.bgTransparent,
          pressedBackground: colors.bgTransparentPressed,
          loadingBackground: colors.bgTransparent,
          disabledBackground: colors.bgTransparent,
          content: colors.fgBrand,
          disabledContent: colors.fgDisabled,
          border: Border.all(color: colors.strokeNeutralWeak),
          spinnerTrack: colors.palette.carrot200,
          spinnerRange: colors.bgBrandSolid,
        );
      case SeedButtonVariant.ghost:
        return _SeedButtonColors(
          background: colors.bgTransparent,
          pressedBackground: colors.bgTransparentPressed,
          loadingBackground: colors.bgTransparentPressed,
          disabledBackground: colors.bgTransparent,
          content: colors.fgNeutral,
          disabledContent: colors.fgDisabled,
          spinnerTrack: colors.palette.gray500,
          spinnerRange: colors.fgNeutral,
        );
    }
  }
}

class _SeedButtonMetrics {
  const _SeedButtonMetrics({
    required this.minHeight,
    required this.minWidth,
    required this.paddingX,
    required this.paddingY,
    required this.gap,
    required this.iconSize,
    required this.radius,
    required this.spinnerSize,
    required this.spinnerThickness,
    required this.textStyle,
  });

  final double minHeight;
  final double minWidth;
  final double paddingX;
  final double paddingY;
  final double gap;
  final double iconSize;
  final double radius;
  final double spinnerSize;
  final double spinnerThickness;
  final TextStyle textStyle;
}

class _SeedButtonColors {
  const _SeedButtonColors({
    required this.background,
    required this.pressedBackground,
    required this.loadingBackground,
    required this.disabledBackground,
    required this.content,
    required this.disabledContent,
    required this.spinnerTrack,
    required this.spinnerRange,
    this.border,
  });

  final Color background;
  final Color pressedBackground;
  final Color loadingBackground;
  final Color disabledBackground;
  final Color content;
  final Color disabledContent;
  final Color spinnerTrack;
  final Color spinnerRange;
  final BoxBorder? border;
}
