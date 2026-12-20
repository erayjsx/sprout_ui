import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedContextualFloatingButtonVariant { solid, layer }

enum SeedContextualFloatingButtonLayout { withText, iconOnly }

const double _gap = 4;
const double _paddingX = 14;
const double _paddingY = 8;
const double _minHeight = 36;
const double _iconOnlySize = 44;
const double _prefixIconSize = 16;
const double _iconSize = 22;
const double _progressCircleSize = 16;
const double _progressCircleThickness = 2;

class SeedContextualFloatingButton extends StatelessWidget {
  const SeedContextualFloatingButton({
    super.key,
    this.label,
    this.child,
    this.prefixIcon,
    this.icon,
    this.onPressed,
    this.variant = SeedContextualFloatingButtonVariant.solid,
    this.layout = SeedContextualFloatingButtonLayout.withText,
    this.loading = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null || child != null || icon != null || prefixIcon != null,
          'SeedContextualFloatingButton requires a label, child, or icon.',
        ),
        assert(
          layout != SeedContextualFloatingButtonLayout.iconOnly ||
              icon != null ||
              prefixIcon != null,
          'iconOnly layout requires an icon.',
        );

  final String? label;
  final Widget? child;
  final Widget? prefixIcon;
  final Widget? icon;
  final VoidCallback? onPressed;
  final SeedContextualFloatingButtonVariant variant;
  final SeedContextualFloatingButtonLayout layout;
  final bool loading;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final _SeedContextualFloatingButtonColors variantColors =
        _resolveColors(variant, colors);
    final bool disabled = !enabled || (onPressed == null && !loading);
    final Color backgroundColor = loading
        ? variantColors.loadingBackground
        : disabled
            ? variantColors.disabledBackground
            : variantColors.background;
    final Color hoverBackgroundColor = loading
        ? variantColors.loadingBackground
        : disabled
            ? variantColors.disabledBackground
            : variantColors.pressedBackground;
    final Color pressedBackgroundColor = disabled && !loading
        ? variantColors.disabledBackground
        : variantColors.pressedBackground;
    final Color contentColor =
        disabled ? variantColors.disabledContent : variantColors.content;
    final bool iconOnlyLayout =
        layout == SeedContextualFloatingButtonLayout.iconOnly;
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final TextStyle textStyle = typography.label.copyWith(color: contentColor);

    Widget buildIconSlot(Widget iconWidget, double size) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: contentColor, size: size),
            child: iconWidget,
          ),
        ),
      );
    }

    Widget buildLabel() {
      if (label != null) {
        return Text(
          label!,
          style: textStyle,
        );
      }
      return DefaultTextStyle(
        style: textStyle,
        child: child!,
      );
    }

    final Widget content;
    if (iconOnlyLayout) {
      final Widget? iconWidget = icon ?? prefixIcon;
      final Widget inner = iconWidget != null
          ? buildIconSlot(iconWidget, _iconSize)
          : buildLabel();
      content = SizedBox(
        width: _iconOnlySize,
        height: _iconOnlySize,
        child: Center(child: inner),
      );
    } else {
      final Widget? leadingIcon = prefixIcon ?? icon;
      final bool hasMain = label != null || child != null;
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (leadingIcon != null) ...<Widget>[
            buildIconSlot(leadingIcon, _prefixIconSize),
            if (hasMain) const SizedBox(width: _gap),
          ],
          if (hasMain) Flexible(fit: FlexFit.loose, child: buildLabel()),
        ],
      );
    }

    final Widget surfaceChild;
    if (loading) {
      surfaceChild = Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Opacity(opacity: 0, child: content),
          SizedBox(
            width: _progressCircleSize,
            height: _progressCircleSize,
            child: CircularProgressIndicator(
              value: null,
              strokeWidth: _progressCircleThickness,
              strokeCap: StrokeCap.round,
              backgroundColor: variantColors.progressTrackColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                variantColors.progressRangeColor,
              ),
            ),
          ),
        ],
      );
    } else {
      surfaceChild = content;
    }

    return _ContextualFloatingButtonSurface(
      onTap: disabled ? null : onPressed,
      enabled: !disabled,
      hoverable: !disabled && !loading,
      backgroundColor: backgroundColor,
      hoverBackgroundColor: hoverBackgroundColor,
      pressedBackgroundColor: pressedBackgroundColor,
      borderRadius: borderRadius,
      shadow: _resolveShadow(brightness),
      padding: iconOnlyLayout
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(
              horizontal: _paddingX,
              vertical: _paddingY,
            ),
      minWidth: iconOnlyLayout ? _iconOnlySize : null,
      minHeight: iconOnlyLayout ? _iconOnlySize : _minHeight,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      child: surfaceChild,
    );
  }
}

class _ContextualFloatingButtonSurface extends StatefulWidget {
  const _ContextualFloatingButtonSurface({
    required this.child,
    required this.onTap,
    required this.enabled,
    required this.hoverable,
    required this.backgroundColor,
    required this.hoverBackgroundColor,
    required this.pressedBackgroundColor,
    required this.borderRadius,
    required this.shadow,
    required this.padding,
    required this.minWidth,
    required this.minHeight,
    required this.semanticLabel,
    required this.focusNode,
    required this.autofocus,
    required this.cursor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final bool hoverable;
  final Color backgroundColor;
  final Color hoverBackgroundColor;
  final Color pressedBackgroundColor;
  final BorderRadius borderRadius;
  final List<BoxShadow> shadow;
  final EdgeInsetsGeometry padding;
  final double? minWidth;
  final double? minHeight;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;

  @override
  State<_ContextualFloatingButtonSurface> createState() =>
      _ContextualFloatingButtonSurfaceState();
}

class _ContextualFloatingButtonSurfaceState
    extends State<_ContextualFloatingButtonSurface> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackground = widget.hoverable && _hovered
        ? widget.hoverBackgroundColor
        : widget.backgroundColor;
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: widget.shadow,
        ),
        child: SeedPressSurface(
          onTap: widget.onTap,
          enabled: widget.enabled,
          backgroundColor: resolvedBackground,
          pressedBackgroundColor: widget.pressedBackgroundColor,
          borderRadius: widget.borderRadius,
          padding: widget.padding,
          minWidth: widget.minWidth,
          minHeight: widget.minHeight,
          semanticLabel: widget.semanticLabel,
          isButton: true,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          cursor: widget.cursor,
          child: widget.child,
        ),
      ),
    );
  }
}

List<BoxShadow> _resolveShadow(Brightness brightness) {
  return <BoxShadow>[
    BoxShadow(
      color: brightness == Brightness.dark
          ? const Color(0xCC000000)
          : const Color(0x1F000000),
      offset: const Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];
}

class _SeedContextualFloatingButtonColors {
  const _SeedContextualFloatingButtonColors({
    required this.background,
    required this.pressedBackground,
    required this.loadingBackground,
    required this.disabledBackground,
    required this.content,
    required this.disabledContent,
    required this.progressTrackColor,
    required this.progressRangeColor,
  });

  final Color background;
  final Color pressedBackground;
  final Color loadingBackground;
  final Color disabledBackground;
  final Color content;
  final Color disabledContent;
  final Color progressTrackColor;
  final Color progressRangeColor;
}

_SeedContextualFloatingButtonColors _resolveColors(
  SeedContextualFloatingButtonVariant variant,
  SeedColors colors,
) {
  switch (variant) {
    case SeedContextualFloatingButtonVariant.solid:
      return _SeedContextualFloatingButtonColors(
        background: colors.bgNeutralSolid,
        pressedBackground: colors.bgNeutralSolidPressed,
        loadingBackground: colors.bgNeutralSolidPressed,
        disabledBackground: colors.bgDisabled,
        content: colors.fgOnNeutralSolid,
        disabledContent: colors.fgDisabled,
        progressTrackColor: colors.palette.gray700,
        progressRangeColor: colors.fgOnNeutralSolid,
      );
    case SeedContextualFloatingButtonVariant.layer:
      return _SeedContextualFloatingButtonColors(
        background: colors.bgLayerFloating,
        pressedBackground: colors.bgLayerFloatingPressed,
        loadingBackground: colors.bgLayerFloatingPressed,
        disabledBackground: colors.bgDisabled,
        content: colors.fgNeutral,
        disabledContent: colors.fgDisabled,
        progressTrackColor: colors.palette.gray500,
        progressRangeColor: colors.fgNeutral,
      );
  }
}
