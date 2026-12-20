import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedCheckboxVariant { square, ghost }

enum SeedCheckboxTone { brand, neutral }

enum SeedCheckboxSize { medium, large }

enum SeedCheckboxWeight { regular, bold }

class _SeedCheckboxActivateIntent extends Intent {
  const _SeedCheckboxActivateIntent();
}

const double _dimensionX0_5 = 2;
const double _dimensionX2 = 8;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _dimensionX8 = 32;
const double _dimensionX9 = 36;
const double _iconSquareMedium = 12;
const double _iconSquareLarge = 14;
const double _iconGhostMedium = 14;
const double _iconGhostLarge = 18;
const double _checkmarkMediumTop = (_dimensionX8 - _dimensionX5) / 2;
const double _checkmarkLargeTop = (_dimensionX9 - _dimensionX6) / 2;
const double _borderWidth = 1;

class SeedCheckbox extends StatefulWidget {
  const SeedCheckbox({
    super.key,
    this.checked,
    this.defaultChecked = false,
    this.indeterminate = false,
    this.onChanged,
    this.label,
    this.child,
    this.variant = SeedCheckboxVariant.square,
    this.tone = SeedCheckboxTone.brand,
    this.size = SeedCheckboxSize.medium,
    this.weight = SeedCheckboxWeight.regular,
    this.enabled = true,
    this.invalid = false,
    this.required = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.semanticHint,
  }) : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        );

  final bool? checked;
  final bool defaultChecked;
  final bool indeterminate;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Widget? child;
  final SeedCheckboxVariant variant;
  final SeedCheckboxTone tone;
  final SeedCheckboxSize size;
  final SeedCheckboxWeight weight;
  final bool enabled;
  final bool invalid;
  final bool required;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final String? semanticHint;

  @override
  State<SeedCheckbox> createState() => _SeedCheckboxState();
}

class _SeedCheckboxState extends State<SeedCheckbox> {
  late bool _internalChecked;
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _focusVisible = false;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
  }

  @override
  void didUpdateWidget(covariant SeedCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  bool get _resolvedChecked => widget.checked ?? _internalChecked;

  void _handleToggle() {
    if (!widget.enabled) {
      return;
    }
    SeedHaptics.selection();
    final bool next = !_resolvedChecked;
    if (widget.checked == null) {
      setState(() {
        _internalChecked = next;
      });
    }
    widget.onChanged?.call(next);
  }

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  void _setHovered(bool value) {
    if (!widget.enabled || _hovered == value) {
      return;
    }
    setState(() {
      _hovered = value;
    });
  }

  void _setFocused(bool value) {
    if (_focused == value) {
      return;
    }
    setState(() {
      _focused = value;
    });
  }

  void _setFocusVisible(bool value) {
    if (_focusVisible == value) {
      return;
    }
    setState(() {
      _focusVisible = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool medium = widget.size == SeedCheckboxSize.medium;
    final double minHeight = medium ? _dimensionX8 : _dimensionX9;
    final double checkmarkTop =
        medium ? _checkmarkMediumTop : _checkmarkLargeTop;
    final double labelFontSize = medium ? 14 : 16;
    final double labelLineHeight = medium ? 19 : 22;
    final double scaledLabelLineHeight =
        MediaQuery.textScalerOf(context).scale(labelFontSize) *
            labelLineHeight /
            labelFontSize;
    final double labelTop = (minHeight - scaledLabelLineHeight) / 2;
    final TextStyle baseLabelStyle =
        medium ? typography.bodySmall : typography.body;
    final TextStyle labelStyle = baseLabelStyle.copyWith(
      color: widget.enabled ? colors.fgNeutral : colors.fgDisabled,
      fontWeight: widget.weight == SeedCheckboxWeight.bold
          ? SeedTypography.bold
          : SeedTypography.regular,
    );

    final Widget checkmark = SeedCheckmark(
      checked: _resolvedChecked,
      indeterminate: widget.indeterminate,
      variant: widget.variant,
      tone: widget.tone,
      size: widget.size,
      enabled: widget.enabled,
      pressed: _pressed,
      hovered: _hovered,
      focused: _focusVisible,
    );

    Widget? labelWidget;
    if (widget.label != null) {
      labelWidget = Text(widget.label!, style: labelStyle);
    } else if (widget.child != null) {
      labelWidget = DefaultTextStyle(style: labelStyle, child: widget.child!);
    }

    final Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: checkmarkTop),
            child: checkmark,
          ),
          if (labelWidget != null) ...<Widget>[
            const SizedBox(width: _dimensionX2),
            Flexible(
              fit: FlexFit.loose,
              child: Builder(
                builder: (BuildContext context) {
                  Widget labelBox = Padding(
                    padding: EdgeInsets.only(top: labelTop < 0 ? 0 : labelTop),
                    child: labelWidget,
                  );
                  if (labelTop < 0) {
                    labelBox = Transform.translate(
                      offset: Offset(0, labelTop),
                      child: labelBox,
                    );
                  }
                  return labelBox;
                },
              ),
            ),
          ],
        ],
      ),
    );

    final bool interactive = widget.enabled;
    final Widget gestureTarget = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: interactive ? (_) => _setPressed(true) : null,
      onTapUp: interactive ? (_) => _setPressed(false) : null,
      onTapCancel: interactive ? () => _setPressed(false) : null,
      onTap: interactive ? _handleToggle : null,
      child: content,
    );

    final Widget focusable = FocusableActionDetector(
      enabled: interactive,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      includeFocusSemantics: false,
      onShowFocusHighlight: _setFocusVisible,
      onFocusChange: (bool focused) {
        _setFocused(focused);
        if (!focused && _focusVisible) {
          _setFocusVisible(false);
        }
      },
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            _SeedCheckboxActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            _SeedCheckboxActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
            _SeedCheckboxActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        _SeedCheckboxActivateIntent:
            CallbackAction<_SeedCheckboxActivateIntent>(
          onInvoke: (_SeedCheckboxActivateIntent intent) {
            _handleToggle();
            return null;
          },
        ),
      },
      child: gestureTarget,
    );

    final Widget hoverable = MouseRegion(
      cursor:
          interactive ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      onEnter: interactive ? (_) => _setHovered(true) : null,
      onExit: interactive ? (_) => _setHovered(false) : null,
      child: focusable,
    );

    return Semantics(
      container: true,
      checked: _resolvedChecked,
      mixed: widget.indeterminate ? true : null,
      enabled: widget.enabled,
      focusable: interactive,
      focused: _focused,
      isRequired: widget.required ? true : null,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      hint: widget.semanticHint,
      onTap: interactive ? _handleToggle : null,
      child: hoverable,
    );
  }
}

class SeedCheckmark extends StatelessWidget {
  const SeedCheckmark({
    super.key,
    this.checked = false,
    this.indeterminate = false,
    this.variant = SeedCheckboxVariant.square,
    this.tone = SeedCheckboxTone.brand,
    this.size = SeedCheckboxSize.medium,
    this.enabled = true,
    this.pressed = false,
    this.hovered = false,
    this.focused = false,
  });

  final bool checked;
  final bool indeterminate;
  final SeedCheckboxVariant variant;
  final SeedCheckboxTone tone;
  final SeedCheckboxSize size;
  final bool enabled;
  final bool pressed;
  final bool hovered;
  final bool focused;

  static const double _mediumSize = _dimensionX5;
  static const double _largeSize = _dimensionX6;

  double get _dimension =>
      size == SeedCheckboxSize.medium ? _mediumSize : _largeSize;

  double get _iconSize {
    if (variant == SeedCheckboxVariant.square) {
      return size == SeedCheckboxSize.medium
          ? _iconSquareMedium
          : _iconSquareLarge;
    }
    return size == SeedCheckboxSize.medium ? _iconGhostMedium : _iconGhostLarge;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool selected = checked || indeterminate;
    final bool active = enabled && (pressed || hovered);
    final bool isSquare = variant == SeedCheckboxVariant.square;
    final bool isBrand = tone == SeedCheckboxTone.brand;

    Color backgroundColor;
    final Color? borderColor;
    final double borderWidth;
    final Color iconColor;

    if (isSquare) {
      if (!enabled) {
        backgroundColor = colors.bgDisabled;
        borderWidth = selected ? 0 : _borderWidth;
        borderColor = selected ? null : colors.strokeNeutralWeak;
        iconColor = colors.fgDisabled;
      } else if (selected) {
        if (isBrand) {
          backgroundColor =
              active ? colors.bgBrandSolidPressed : colors.bgBrandSolid;
          iconColor = colors.fgOnBrandSolid;
        } else {
          backgroundColor =
              active ? colors.bgNeutralSolidPressed : colors.bgNeutralSolid;
          iconColor = colors.fgOnNeutralSolid;
        }
        borderWidth = 0;
        borderColor = null;
      } else {
        backgroundColor =
            active ? colors.bgTransparentPressed : Colors.transparent;
        borderWidth = _borderWidth;
        borderColor = colors.strokeNeutralWeak;
        iconColor = colors.fgNeutral;
      }
    } else {
      backgroundColor = Colors.transparent;
      borderWidth = 0;
      borderColor = null;
      if (!enabled) {
        iconColor = colors.fgDisabled;
      } else if (selected) {
        if (active) {
          backgroundColor =
              isBrand ? colors.palette.carrot200 : colors.palette.gray200;
        }
        iconColor = isBrand ? colors.fgBrand : colors.fgNeutral;
      } else {
        backgroundColor =
            active ? colors.bgTransparentPressed : Colors.transparent;
        iconColor = colors.fgPlaceholder;
      }
    }

    final BoxBorder? border = borderWidth > 0
        ? Border.all(color: borderColor!, width: borderWidth)
        : null;
    final Duration iconDuration =
        reduceMotion ? Duration.zero : SeedMotion.colorTransition;
    final Widget icon = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: selected ? 1 : 0),
      duration: iconDuration,
      curve: SeedMotion.easing,
      builder: (BuildContext context, double progress, Widget? child) {
        final double opacity = isSquare ? progress : 1;
        final double iconScale =
            isSquare ? 0.6 + 0.4 * progress : 0.85 + 0.15 * progress;
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: iconScale, child: child),
        );
      },
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: iconColor),
        duration: iconDuration,
        curve: SeedMotion.easing,
        builder: (BuildContext context, Color? color, Widget? child) {
          return SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CustomPaint(
              painter: _CheckmarkIconPainter(
                color: color ?? iconColor,
                indeterminate: indeterminate,
              ),
            ),
          );
        },
      ),
    );

    Widget surface = AnimatedContainer(
      duration: iconDuration,
      curve: SeedMotion.easing,
      width: _dimension,
      height: _dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radii.r1),
        border: border,
      ),
      child: icon,
    );

    surface = CustomPaint(
      foregroundPainter: focused && enabled
          ? _CheckmarkFocusRingPainter(
              color: colors.strokeFocusRing,
              radius: radii.r1,
            )
          : null,
      child: surface,
    );

    final double scale = enabled && pressed && !reduceMotion
        ? SeedMotion.scaleForSize(Size.square(_dimension))
        : 1;

    return AnimatedScale(
      scale: scale,
      duration: SeedMotion.pressDown,
      curve: SeedMotion.pressCurve,
      child: surface,
    );
  }
}

class _CheckmarkIconPainter extends CustomPainter {
  const _CheckmarkIconPainter({
    required this.color,
    required this.indeterminate,
  });

  final Color color;
  final bool indeterminate;

  static final Path _checkmarkPath = Path()
    ..moveTo(22.5517, 3.16422)
    ..cubicTo(21.8141, 2.5834, 20.7452, 2.71054, 20.1644, 3.4482)
    ..lineTo(9.56331, 16.9118)
    ..lineTo(3.72729, 10.8235)
    ..cubicTo(3.07759, 10.1457, 2.00145, 10.1229, 1.32367, 10.7726)
    ..cubicTo(0.645881, 11.4223, 0.623111, 12.4985, 1.27281, 13.1763)
    ..lineTo(8.462, 20.6763)
    ..cubicTo(8.80254, 21.0315, 9.28032, 21.2218, 9.77186, 21.1979)
    ..cubicTo(10.2634, 21.174, 10.7205, 20.9382, 11.0249, 20.5516)
    ..lineTo(22.8357, 5.55155)
    ..cubicTo(23.4165, 4.81389, 23.2894, 3.74505, 22.5517, 3.16422)
    ..close();

  static final Path _minusPath = Path()
    ..moveTo(4.00005, 10.2998)
    ..cubicTo(3.06116, 10.2998, 2.30005, 11.0609, 2.30005, 11.9998)
    ..cubicTo(2.30005, 12.9387, 3.06116, 13.6998, 4.00005, 13.6998)
    ..lineTo(20, 13.6998)
    ..cubicTo(20.9389, 13.6998, 21.7, 12.9387, 21.7, 11.9998)
    ..cubicTo(21.7, 11.0609, 20.9389, 10.2998, 20, 10.2998)
    ..lineTo(4.00005, 10.2998)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.shortestSide / 24;
    canvas.save();
    canvas.scale(scale, scale);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(indeterminate ? _minusPath : _checkmarkPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CheckmarkIconPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.indeterminate != indeterminate;
  }
}

class _CheckmarkFocusRingPainter extends CustomPainter {
  const _CheckmarkFocusRingPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  static const double _strokeWidth = _dimensionX0_5;
  static const double _offset = _dimensionX0_5;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = _offset + _strokeWidth / 2;
    final Rect rect = Rect.fromLTRB(
      -inset,
      -inset,
      size.width + inset,
      size.height + inset,
    );
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius + inset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkFocusRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
