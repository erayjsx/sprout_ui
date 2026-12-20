import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedRadioSize { medium, large }

enum SeedRadioWeight { regular, bold }

enum SeedRadioTone { brand, neutral }

class _SeedRadioActivateIntent extends Intent {
  const _SeedRadioActivateIntent();
}

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX2 = 8;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _dimensionX8 = 32;
const double _dimensionX9 = 36;
const double _dimensionX2_5 = 10;
const double _dimensionX3 = 12;
const double _borderWidth = 1;

class SeedRadioGroup extends StatefulWidget {
  const SeedRadioGroup({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel,
    required this.children,
  });

  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final bool disabled;
  final bool invalid;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<SeedRadioGroup> createState() => _SeedRadioGroupState();
}

class _SeedRadioGroupState extends State<SeedRadioGroup> {
  late String? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(covariant SeedRadioGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  String? get _resolvedValue => widget.value ?? _uncontrolledValue;

  void _select(String next) {
    if (widget.disabled) {
      return;
    }
    if (_resolvedValue == next) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _uncontrolledValue = next;
      });
    }
    widget.onValueChange?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final Widget scope = _SeedRadioGroupScope(
      value: _resolvedValue,
      disabled: widget.disabled,
      invalid: widget.invalid,
      select: _select,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _dimensionX1,
        children: widget.children,
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: !widget.disabled,
      label: widget.semanticLabel,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: scope,
    );
  }
}

class _SeedRadioGroupScope extends InheritedWidget {
  const _SeedRadioGroupScope({
    required this.value,
    required this.disabled,
    required this.invalid,
    required this.select,
    required super.child,
  });

  final String? value;
  final bool disabled;
  final bool invalid;
  final ValueChanged<String> select;

  static _SeedRadioGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedRadioGroupScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedRadioGroupScope oldWidget) {
    return value != oldWidget.value ||
        disabled != oldWidget.disabled ||
        invalid != oldWidget.invalid ||
        select != oldWidget.select;
  }
}

class SeedRadio extends StatefulWidget {
  const SeedRadio({
    super.key,
    this.value,
    this.checked,
    this.defaultChecked = false,
    this.onChanged,
    this.disabled = false,
    this.label,
    this.child,
    this.tone = SeedRadioTone.brand,
    this.size = SeedRadioSize.medium,
    this.weight = SeedRadioWeight.regular,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.semanticHint,
  }) : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        );

  final String? value;
  final bool? checked;
  final bool defaultChecked;
  final ValueChanged<bool>? onChanged;
  final bool disabled;
  final String? label;
  final Widget? child;
  final SeedRadioTone tone;
  final SeedRadioSize size;
  final SeedRadioWeight weight;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final String? semanticHint;

  @override
  State<SeedRadio> createState() => _SeedRadioState();
}

class _SeedRadioState extends State<SeedRadio> {
  late bool _internalChecked;
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _focusVisible = false;
  _SeedRadioGroupScope? _group;
  bool _wasDisabled = false;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final _SeedRadioGroupScope? group = _SeedRadioGroupScope.maybeOf(context);
    _group = group;
    final bool disabled = widget.disabled || (group?.disabled ?? false);
    if (disabled && !_wasDisabled) {
      _pressed = false;
      _hovered = false;
    }
    _wasDisabled = disabled;
  }

  @override
  void didUpdateWidget(covariant SeedRadio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && !oldWidget.disabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  bool get _isDisabled => widget.disabled || (_group?.disabled ?? false);

  bool get _isChecked {
    final _SeedRadioGroupScope? group = _group;
    if (group != null) {
      return widget.value != null && group.value == widget.value;
    }
    return widget.checked ?? _internalChecked;
  }

  void _setPressed(bool value) {
    if (_isDisabled || _pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  void _setHovered(bool value) {
    if (_isDisabled || _hovered == value) {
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

  void _handleSelect() {
    if (_isDisabled) {
      return;
    }
    SeedHaptics.selection();
    final _SeedRadioGroupScope? group = _group;
    if (group != null) {
      final String? itemValue = widget.value;
      if (itemValue != null) {
        group.select(itemValue);
      }
      return;
    }
    if (_isChecked) {
      return;
    }
    if (widget.checked == null) {
      setState(() {
        _internalChecked = true;
      });
    }
    widget.onChanged?.call(true);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool disabled = _isDisabled;
    final bool interactive = !disabled;
    final bool checked = _isChecked;
    final _SeedRadioMetrics metrics = _SeedRadioMetrics.of(widget.size);
    final TextStyle baseLabelStyle = widget.size == SeedRadioSize.medium
        ? typography.bodySmall
        : typography.body;
    final TextStyle labelStyle = baseLabelStyle.copyWith(
      fontSize: metrics.labelFontSize,
      height: metrics.labelLineHeight / metrics.labelFontSize,
      fontWeight: widget.weight == SeedRadioWeight.bold
          ? SeedTypography.bold
          : SeedTypography.regular,
      color: disabled ? colors.fgDisabled : colors.fgNeutral,
    );

    Widget? labelWidget;
    if (widget.label != null) {
      labelWidget = Text(widget.label!, style: labelStyle);
    } else if (widget.child != null) {
      labelWidget = DefaultTextStyle(style: labelStyle, child: widget.child!);
    }

    final double scaledLabelLineHeight =
        MediaQuery.textScalerOf(context).scale(metrics.labelFontSize) *
            metrics.labelLineHeight /
            metrics.labelFontSize;
    final double labelMarginTop =
        (metrics.minHeight - scaledLabelLineHeight) / 2;
    final Widget mark = Padding(
      padding: EdgeInsets.only(top: metrics.markMarginTop),
      child: SeedRadiomark(
        checked: checked,
        tone: widget.tone,
        size: widget.size,
        disabled: disabled,
        pressed: _pressed,
        hovered: _hovered,
        focused: _focusVisible,
      ),
    );

    final Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.minHeight),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          mark,
          if (labelWidget != null) ...<Widget>[
            SizedBox(width: metrics.gap),
            Flexible(
              fit: FlexFit.loose,
              child: Builder(
                builder: (BuildContext context) {
                  Widget labelBox = Padding(
                    padding: EdgeInsets.only(
                      top: labelMarginTop < 0 ? 0 : labelMarginTop,
                    ),
                    child: labelWidget,
                  );
                  if (labelMarginTop < 0) {
                    labelBox = Transform.translate(
                      offset: Offset(0, labelMarginTop),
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

    final Widget gestureTarget = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: interactive ? (_) => _setPressed(true) : null,
      onTapUp: interactive ? (_) => _setPressed(false) : null,
      onTapCancel: interactive ? () => _setPressed(false) : null,
      onTap: interactive ? _handleSelect : null,
      child: content,
    );

    final Widget focusable = FocusableActionDetector(
      enabled: interactive,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      includeFocusSemantics: false,
      onFocusChange: (bool focused) {
        _setFocused(focused);
        if (!focused && _focusVisible) {
          _setFocusVisible(false);
        }
      },
      onShowFocusHighlight: _setFocusVisible,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            _SeedRadioActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            _SeedRadioActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
            _SeedRadioActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        _SeedRadioActivateIntent: CallbackAction<_SeedRadioActivateIntent>(
          onInvoke: (_SeedRadioActivateIntent intent) {
            _handleSelect();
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
      checked: checked,
      inMutuallyExclusiveGroup: true,
      enabled: interactive,
      focusable: interactive,
      focused: _focused,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      hint: widget.semanticHint,
      onTap: interactive ? _handleSelect : null,
      child: hoverable,
    );
  }
}

class SeedRadiomark extends StatelessWidget {
  const SeedRadiomark({
    super.key,
    this.checked = false,
    this.tone = SeedRadioTone.brand,
    this.size = SeedRadioSize.medium,
    this.disabled = false,
    this.pressed = false,
    this.hovered = false,
    this.focused = false,
  });

  final bool checked;
  final SeedRadioTone tone;
  final SeedRadioSize size;
  final bool disabled;
  final bool pressed;
  final bool hovered;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedRadioMetrics metrics = _SeedRadioMetrics.of(size);
    final bool active = !disabled && (pressed || hovered);
    final _SeedRadiomarkColors resolved = _SeedRadiomarkColors.resolve(
      colors,
      checked: checked,
      tone: tone,
      disabled: disabled,
      active: active,
      metrics: metrics,
    );

    Widget surface = AnimatedContainer(
      duration: SeedMotion.colorTransition,
      curve: SeedMotion.easing,
      width: metrics.markSize,
      height: metrics.markSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: resolved.background,
        borderRadius: BorderRadius.circular(radii.full),
        border: resolved.borderWidth > 0
            ? Border.all(
                color: resolved.borderColor,
                width: resolved.borderWidth,
              )
            : null,
      ),
      child: resolved.showIcon
          ? Container(
              width: resolved.iconSize,
              height: resolved.iconSize,
              decoration: BoxDecoration(
                color: resolved.iconColor,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );

    surface = CustomPaint(
      foregroundPainter: focused && !disabled
          ? _SeedRadioFocusRingPainter(color: colors.strokeFocusRing)
          : null,
      child: surface,
    );

    final double scale = !disabled && pressed && !reduceMotion
        ? SeedMotion.scaleForSize(Size.square(metrics.markSize))
        : 1;

    return AnimatedScale(
      scale: scale,
      duration: SeedMotion.pressDown,
      curve: SeedMotion.pressCurve,
      child: surface,
    );
  }
}

class _SeedRadiomarkColors {
  const _SeedRadiomarkColors({
    required this.background,
    required this.borderColor,
    required this.borderWidth,
    required this.iconColor,
    required this.iconSize,
    required this.showIcon,
  });

  final Color background;
  final Color borderColor;
  final double borderWidth;
  final Color iconColor;
  final double iconSize;
  final bool showIcon;

  static _SeedRadiomarkColors resolve(
    SeedColors colors, {
    required bool checked,
    required SeedRadioTone tone,
    required bool disabled,
    required bool active,
    required _SeedRadioMetrics metrics,
  }) {
    if (disabled) {
      if (checked) {
        return _SeedRadiomarkColors(
          background: colors.bgTransparent,
          borderColor: colors.palette.gray300,
          borderWidth: _borderWidth,
          iconColor: colors.palette.gray300,
          iconSize: metrics.disabledIconSize,
          showIcon: true,
        );
      }
      return _SeedRadiomarkColors(
        background: colors.palette.gray300,
        borderColor: colors.strokeNeutralWeak,
        borderWidth: _borderWidth,
        iconColor: colors.palette.gray300,
        iconSize: metrics.disabledIconSize,
        showIcon: false,
      );
    }

    if (checked) {
      final bool brand = tone == SeedRadioTone.brand;
      final Color idleColor =
          brand ? colors.bgBrandSolid : colors.bgNeutralSolid;
      final Color pressedColor =
          brand ? colors.bgBrandSolidPressed : colors.bgNeutralSolidPressed;
      return _SeedRadiomarkColors(
        background: active ? pressedColor : idleColor,
        borderColor: colors.bgTransparent,
        borderWidth: 0,
        iconColor: brand ? colors.fgOnBrandSolid : colors.fgOnNeutralSolid,
        iconSize: metrics.iconSize,
        showIcon: true,
      );
    }

    return _SeedRadiomarkColors(
      background: active ? colors.bgTransparentPressed : Colors.transparent,
      borderColor: colors.strokeNeutralWeak,
      borderWidth: _borderWidth,
      iconColor: colors.fgNeutral,
      iconSize: metrics.iconSize,
      showIcon: false,
    );
  }
}

class _SeedRadioMetrics {
  const _SeedRadioMetrics({
    required this.markSize,
    required this.iconSize,
    required this.disabledIconSize,
    required this.minHeight,
    required this.gap,
    required this.labelFontSize,
    required this.labelLineHeight,
    required this.markMarginTop,
  });

  final double markSize;
  final double iconSize;
  final double disabledIconSize;
  final double minHeight;
  final double gap;
  final double labelFontSize;
  final double labelLineHeight;
  final double markMarginTop;

  static _SeedRadioMetrics of(SeedRadioSize size) {
    switch (size) {
      case SeedRadioSize.medium:
        return const _SeedRadioMetrics(
          markSize: _dimensionX5,
          iconSize: 8,
          disabledIconSize: _dimensionX2_5,
          minHeight: _dimensionX8,
          gap: _dimensionX2,
          labelFontSize: 14,
          labelLineHeight: 19,
          markMarginTop: 6,
        );
      case SeedRadioSize.large:
        return const _SeedRadioMetrics(
          markSize: _dimensionX6,
          iconSize: _dimensionX2_5,
          disabledIconSize: _dimensionX3,
          minHeight: _dimensionX9,
          gap: _dimensionX2,
          labelFontSize: 16,
          labelLineHeight: 22,
          markMarginTop: 6,
        );
    }
  }
}

class _SeedRadioFocusRingPainter extends CustomPainter {
  const _SeedRadioFocusRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius =
        size.shortestSide / 2 + _dimensionX0_5 + _dimensionX0_5 / 2;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _dimensionX0_5
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SeedRadioFocusRingPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
