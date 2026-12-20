import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedExtendedFabVariant { neutralSolid, layerFloating }

enum SeedExtendedFabSize { small, medium }

const double _gap = 4;
const double _extendedPaddingX = 18;
const double _extendedPaddingY = 12;
const double _extendedHeight = 48;
const double _extendedIconSize = 16;
const double _maxExtendedWidth = 999;
const double _collapsedSize = 56;
const double _collapsedIconSize = 24;
const double _legacyFabSize = 44;
const double _legacyFabIconSize = 22;
const double _smallPaddingX = 14;
const double _smallPaddingY = 10;
const double _smallMinHeight = 40;
const double _mediumPaddingX = 16;
const double _mediumPaddingY = 12;
const double _mediumMinHeight = 48;
const double _extendedFabIconSize = 16;

class SeedFloatingActionButton extends StatefulWidget {
  const SeedFloatingActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.extended = true,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final bool extended;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedFloatingActionButton> createState() =>
      _SeedFloatingActionButtonState();
}

class _SeedFloatingActionButtonState extends State<SeedFloatingActionButton> {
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
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Brightness brightness = Theme.of(context).brightness;
    final bool disabled = !widget.enabled || widget.onPressed == null;
    final Color contentColor = colors.fgOnBrandSolid;
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final TextStyle labelStyle = typography.title.copyWith(color: contentColor);
    final TextPainter labelPainter = TextPainter(
      text: TextSpan(text: widget.label, style: labelStyle),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final double labelWidth = labelPainter.width;
    labelPainter.dispose();
    final Color resolvedBackground = !disabled && _hovered
        ? colors.bgBrandSolidPressed
        : colors.bgBrandSolid;

    Widget buildLabel({required bool excludeSemantics}) {
      final Widget text = Text(
        widget.label,
        style: labelStyle,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      );
      return excludeSemantics ? ExcludeSemantics(child: text) : text;
    }

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double naturalExtendedWidth = math.min(
            _maxExtendedWidth,
            _collapsedSize + labelWidth,
          );
          final double maxAvailableWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : naturalExtendedWidth;
          final double extendedWidth =
              math.min(naturalExtendedWidth, maxAvailableWidth);
          final double targetLabelWidth =
              math.max(0, extendedWidth - _collapsedSize);
          final Widget animated = TweenAnimationBuilder<double>(
            tween: Tween<double>(end: widget.extended ? 1 : 0),
            duration: reduceMotion ? Duration.zero : SeedMotion.d4,
            curve: SeedMotion.easing,
            builder: (BuildContext context, double t, Widget? child) {
              final double width =
                  _lerpDouble(_collapsedSize, extendedWidth, t);
              final double height =
                  _lerpDouble(_collapsedSize, _extendedHeight, t);
              final double horizontalPadding = _extendedPaddingX * t;
              final double verticalPadding = _extendedPaddingY * t;
              final double iconSize =
                  _lerpDouble(_collapsedIconSize, _extendedIconSize, t);
              final double currentGap = _gap * t;
              final double labelSlotWidth = targetLabelWidth * t;
              return SizedBox(
                width: width,
                height: height,
                child: SeedPressSurface(
                  onTap: disabled ? null : widget.onPressed,
                  enabled: !disabled,
                  backgroundColor: resolvedBackground,
                  pressedBackgroundColor: colors.bgBrandSolidPressed,
                  borderRadius: borderRadius,
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  minWidth: widget.extended ? null : _collapsedSize,
                  minHeight: widget.extended ? _extendedHeight : _collapsedSize,
                  semanticLabel: widget.semanticLabel ??
                      (widget.extended ? null : widget.label),
                  isButton: true,
                  focusNode: widget.focusNode,
                  autofocus: widget.autofocus,
                  cursor: disabled ? SystemMouseCursors.forbidden : null,
                  child: OverflowBox(
                    alignment: Alignment.center,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: iconSize,
                          height: iconSize,
                          child: Center(
                            child: IconTheme(
                              data: IconThemeData(
                                color: contentColor,
                                size: iconSize,
                              ),
                              child: widget.icon,
                            ),
                          ),
                        ),
                        SizedBox(width: currentGap),
                        SizedBox(
                          width: labelSlotWidth,
                          child: Opacity(
                            opacity: t,
                            child: ClipRect(
                              child: buildLabel(
                                excludeSemantics: !widget.extended,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: _resolveS3Shadow(brightness),
            ),
            child: animated,
          );
        },
      ),
    );
  }
}

double _lerpDouble(double a, double b, double t) => a + (b - a) * t;

class SeedFab extends StatelessWidget {
  const SeedFab({
    super.key,
    required this.icon,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool disabled = !enabled || onPressed == null;
    final Color contentColor = colors.fgNeutral;
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final Widget surface = SeedPressSurface(
      onTap: disabled ? null : onPressed,
      enabled: !disabled,
      backgroundColor: colors.bgLayerFloating,
      pressedBackgroundColor: colors.bgLayerFloatingPressed,
      borderRadius: borderRadius,
      padding: EdgeInsets.zero,
      minWidth: _legacyFabSize,
      minHeight: _legacyFabSize,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      child: SizedBox(
        width: _legacyFabSize,
        height: _legacyFabSize,
        child: Center(
          child: SizedBox(
            width: _legacyFabIconSize,
            height: _legacyFabIconSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  color: contentColor,
                  size: _legacyFabIconSize,
                ),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: _resolveLegacyShadow(),
      ),
      child: surface,
    );
  }
}

class SeedExtendedFab extends StatelessWidget {
  const SeedExtendedFab({
    super.key,
    required this.label,
    this.prefixIcon,
    this.onPressed,
    this.variant = SeedExtendedFabVariant.neutralSolid,
    this.size = SeedExtendedFabSize.small,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final Widget? prefixIcon;
  final VoidCallback? onPressed;
  final SeedExtendedFabVariant variant;
  final SeedExtendedFabSize size;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool disabled = !enabled || onPressed == null;
    final _SeedExtendedFabColors fabColors = _resolveExtendedFabColors(
      variant,
      colors,
    );
    final _SeedExtendedFabMetrics metrics = _resolveExtendedFabMetrics(
      size,
      typography,
    );
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final Color contentColor = fabColors.content;
    final TextStyle labelStyle =
        metrics.labelStyle.copyWith(color: contentColor);
    final Widget labelWidget = Text(
      label,
      style: labelStyle,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );
    final Widget? iconWidget = prefixIcon;
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (iconWidget != null) ...<Widget>[
          SizedBox(
            width: _extendedFabIconSize,
            height: _extendedFabIconSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  color: contentColor,
                  size: _extendedFabIconSize,
                ),
                child: iconWidget,
              ),
            ),
          ),
          const SizedBox(width: _gap),
        ],
        Flexible(fit: FlexFit.loose, child: labelWidget),
      ],
    );
    final Widget surface = SeedPressSurface(
      onTap: disabled ? null : onPressed,
      enabled: !disabled,
      backgroundColor: fabColors.background,
      pressedBackgroundColor: fabColors.pressedBackground,
      borderRadius: borderRadius,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.paddingX,
        vertical: metrics.paddingY,
      ),
      minHeight: metrics.minHeight,
      semanticLabel: semanticLabel,
      isButton: true,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      child: content,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: _resolveLegacyShadow(),
      ),
      child: surface,
    );
  }
}

List<BoxShadow> _resolveS3Shadow(Brightness brightness) {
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

List<BoxShadow> _resolveLegacyShadow() {
  return const <BoxShadow>[
    BoxShadow(
      color: Color(0x26000000),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];
}

class _SeedExtendedFabColors {
  const _SeedExtendedFabColors({
    required this.background,
    required this.pressedBackground,
    required this.content,
  });

  final Color background;
  final Color pressedBackground;
  final Color content;
}

_SeedExtendedFabColors _resolveExtendedFabColors(
  SeedExtendedFabVariant variant,
  SeedColors colors,
) {
  switch (variant) {
    case SeedExtendedFabVariant.neutralSolid:
      return _SeedExtendedFabColors(
        background: colors.bgNeutralSolid,
        pressedBackground: colors.bgNeutralSolidPressed,
        content: colors.fgOnNeutralSolid,
      );
    case SeedExtendedFabVariant.layerFloating:
      return _SeedExtendedFabColors(
        background: colors.bgLayerFloating,
        pressedBackground: colors.bgLayerFloatingPressed,
        content: colors.fgNeutral,
      );
  }
}

class _SeedExtendedFabMetrics {
  const _SeedExtendedFabMetrics({
    required this.minHeight,
    required this.paddingX,
    required this.paddingY,
    required this.labelStyle,
  });

  final double minHeight;
  final double paddingX;
  final double paddingY;
  final TextStyle labelStyle;
}

_SeedExtendedFabMetrics _resolveExtendedFabMetrics(
  SeedExtendedFabSize size,
  SeedTypography typography,
) {
  switch (size) {
    case SeedExtendedFabSize.small:
      return _SeedExtendedFabMetrics(
        minHeight: _smallMinHeight,
        paddingX: _smallPaddingX,
        paddingY: _smallPaddingY,
        labelStyle: typography.label,
      );
    case SeedExtendedFabSize.medium:
      return _SeedExtendedFabMetrics(
        minHeight: _mediumMinHeight,
        paddingX: _mediumPaddingX,
        paddingY: _mediumPaddingY,
        labelStyle: typography.title,
      );
  }
}
