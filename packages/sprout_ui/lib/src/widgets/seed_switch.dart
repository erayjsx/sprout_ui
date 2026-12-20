import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedSwitchTone { brand, neutral }

enum SeedSwitchSize { size16, size24, size32 }

class _SeedSwitchActivateIntent extends Intent {
  const _SeedSwitchActivateIntent();
}

const Duration _seedColorDelay = Duration(milliseconds: 20);
const double _seedDisabledTrackOpacity = 0.38;
const double _seedDisabledLabelOpacity = 0.58;
const double _seedThumbUncheckedScale = 0.8;
const double _seedThumbCheckedScale = 1;
const double _seedFocusRingStrokeWidth = 2;
const double _seedFocusRingOffset = 2;
const ValueKey<String> _seedSwitchTrackKey =
    ValueKey<String>('seed_switch_track');
const ValueKey<String> _seedSwitchThumbKey =
    ValueKey<String>('seed_switch_thumb');
const ValueKey<String> _seedSwitchThumbScaleKey =
    ValueKey<String>('seed_switch_thumb_scale');
const ValueKey<String> _seedSwitchThumbTranslateKey =
    ValueKey<String>('seed_switch_thumb_translate');
const ValueKey<String> _seedSwitchPressScaleKey =
    ValueKey<String>('seed_switch_press_scale');
const ValueKey<String> _seedSwitchLabelKey =
    ValueKey<String>('seed_switch_label');

class SeedSwitch extends StatefulWidget {
  const SeedSwitch({
    super.key,
    this.checked,
    this.defaultChecked = false,
    this.onCheckedChange,
    this.label,
    this.child,
    this.tone = SeedSwitchTone.brand,
    this.size = SeedSwitchSize.size32,
    this.disabled = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        );

  final bool? checked;
  final bool defaultChecked;
  final ValueChanged<bool>? onCheckedChange;
  final String? label;
  final Widget? child;
  final SeedSwitchTone tone;
  final SeedSwitchSize size;
  final bool disabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedSwitch> createState() => _SeedSwitchState();
}

class _SeedSwitchState extends State<SeedSwitch> {
  late bool _uncontrolledChecked;
  bool _pressed = false;
  bool _focused = false;
  bool _focusVisible = false;

  bool get _isChecked => widget.checked ?? _uncontrolledChecked;

  @override
  void initState() {
    super.initState();
    _uncontrolledChecked = widget.defaultChecked;
  }

  @override
  void didUpdateWidget(covariant SeedSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && _pressed) {
      _pressed = false;
    }
  }

  void _toggle() {
    if (widget.disabled) {
      return;
    }
    SeedHaptics.selection();
    final bool next = !_isChecked;
    if (widget.checked == null) {
      setState(() {
        _uncontrolledChecked = next;
      });
    }
    widget.onCheckedChange?.call(next);
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.disabled || _pressed) {
      return;
    }
    setState(() {
      _pressed = true;
    });
  }

  void _releasePress() {
    if (!_pressed) {
      return;
    }
    setState(() {
      _pressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedSwitchMetrics metrics = _SeedSwitchMetrics.of(widget.size);
    final bool checked = _isChecked;
    final bool disabled = widget.disabled;
    final bool hasLabel = widget.label != null || widget.child != null;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final double scaledLabelLineHeight =
        textScaler.scale(metrics.labelFontSize) *
            metrics.labelLineHeight /
            metrics.labelFontSize;
    final double labelMarginTop =
        (metrics.rootMinHeight - scaledLabelLineHeight) / 2;
    final TextStyle labelStyle = typography.label.copyWith(
      fontSize: metrics.labelFontSize,
      height: metrics.labelLineHeight / metrics.labelFontSize,
      fontWeight: SeedTypography.medium,
      color: colors.fgNeutral,
    );

    Widget? labelContent;
    if (widget.label != null) {
      labelContent = Text(
        widget.label!,
        key: _seedSwitchLabelKey,
        style: labelStyle,
      );
    } else if (widget.child != null) {
      labelContent = DefaultTextStyle(
        style: labelStyle,
        child: KeyedSubtree(
          key: _seedSwitchLabelKey,
          child: widget.child!,
        ),
      );
    }

    final Widget mark = Padding(
      padding: EdgeInsets.only(top: metrics.markMarginTop),
      child: SeedSwitchMark(
        checked: checked,
        tone: widget.tone,
        size: widget.size,
        disabled: disabled,
        pressed: _pressed,
        focused: _focusVisible,
      ),
    );

    final Widget row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.rootMinHeight),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          mark,
          if (hasLabel) ...<Widget>[
            SizedBox(width: metrics.gap),
            Flexible(
              child: Builder(
                builder: (BuildContext context) {
                  Widget labelBox = Padding(
                    padding: EdgeInsets.only(
                      top: labelMarginTop < 0 ? 0 : labelMarginTop,
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: disabled ? _seedDisabledLabelOpacity : 1,
                        end: disabled ? _seedDisabledLabelOpacity : 1,
                      ),
                      duration: reduceMotion ? Duration.zero : SeedMotion.d1,
                      curve: SeedMotion.easing,
                      builder: (BuildContext context, double opacity,
                          Widget? child) {
                        return Opacity(opacity: opacity, child: child);
                      },
                      child: labelContent,
                    ),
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

    final Widget pointerRegion = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: disabled ? null : _toggle,
      onTapDown: disabled ? null : _handleTapDown,
      onTapUp: disabled ? null : (TapUpDetails details) => _releasePress(),
      onTapCancel: disabled ? null : _releasePress,
      child: row,
    );

    final Widget focusable = FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: !disabled,
      mouseCursor:
          disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            _SeedSwitchActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            _SeedSwitchActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
            _SeedSwitchActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        _SeedSwitchActivateIntent: CallbackAction<_SeedSwitchActivateIntent>(
          onInvoke: (_SeedSwitchActivateIntent intent) {
            _toggle();
            return null;
          },
        ),
      },
      onShowFocusHighlight: (bool value) {
        if (_focusVisible != value) {
          setState(() {
            _focusVisible = value;
          });
        }
      },
      onFocusChange: (bool focused) {
        if (_focused != focused) {
          setState(() {
            _focused = focused;
            if (!focused) {
              _focusVisible = false;
            }
          });
        }
      },
      child: pointerRegion,
    );

    final String? resolvedSemanticLabel = widget.semanticLabel ?? widget.label;
    final Widget semantics = Semantics(
      container: true,
      enabled: !disabled,
      toggled: checked,
      focusable: !disabled,
      focused: _focused,
      label: resolvedSemanticLabel,
      excludeSemantics: resolvedSemanticLabel != null,
      onTap: disabled ? null : _toggle,
      child: focusable,
    );
    if (widget.child != null && resolvedSemanticLabel == null) {
      return MergeSemantics(child: semantics);
    }
    return semantics;
  }
}

class SeedSwitchMark extends StatefulWidget {
  const SeedSwitchMark({
    super.key,
    this.checked = false,
    this.tone = SeedSwitchTone.brand,
    this.size = SeedSwitchSize.size32,
    this.disabled = false,
    this.pressed = false,
    this.focused = false,
  });

  final bool checked;
  final SeedSwitchTone tone;
  final SeedSwitchSize size;
  final bool disabled;
  final bool pressed;
  final bool focused;

  @override
  State<SeedSwitchMark> createState() => _SeedSwitchMarkState();
}

class _SeedSwitchMarkState extends State<SeedSwitchMark>
    with TickerProviderStateMixin {
  late final AnimationController _transformController;
  late final AnimationController _colorController;
  late final AnimationController _opacityController;
  late final AnimationController _pressController;
  late final AnimationController _focusController;
  late final Listenable _animation;

  bool _colorsInitialized = false;
  bool _reduceMotion = false;
  Color _trackFrom = const Color(0x00000000);
  Color _trackTo = const Color(0x00000000);
  Color _thumbFrom = const Color(0x00000000);
  Color _thumbTo = const Color(0x00000000);

  @override
  void initState() {
    super.initState();
    _transformController = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      value: widget.checked ? 1 : 0,
    );
    _colorController = AnimationController(
      vsync: this,
      duration: _seedColorDelay + SeedMotion.d1,
      value: 1,
    );
    _opacityController = AnimationController(
      vsync: this,
      duration: SeedMotion.d1,
      value: widget.disabled ? _seedDisabledTrackOpacity : 1,
    );
    _pressController = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      value: widget.pressed && !widget.disabled ? 1 : 0,
    );
    _focusController = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      value: widget.focused ? 1 : 0,
    );
    _animation = Listenable.merge(<Listenable>[
      _transformController,
      _colorController,
      _opacityController,
      _pressController,
      _focusController,
    ]);
  }

  void _snapAnimations() {
    if (_transformController.isAnimating) {
      _transformController.stop();
    }
    _transformController.value = widget.checked ? 1 : 0;
    if (_colorsInitialized) {
      _trackFrom = _trackTo;
      _thumbFrom = _thumbTo;
      _colorController.value = 1;
    }
    if (_opacityController.isAnimating) {
      _opacityController.stop();
    }
    _opacityController.value = widget.disabled ? _seedDisabledTrackOpacity : 1;
    if (_pressController.isAnimating) {
      _pressController.stop();
    }
    _pressController.value = widget.pressed && !widget.disabled ? 1 : 0;
    if (_focusController.isAnimating) {
      _focusController.stop();
    }
    _focusController.value = widget.focused ? 1 : 0;
  }

  bool _resolveReduceMotion() {
    return _reduceMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion != reduceMotion) {
      _reduceMotion = reduceMotion;
      if (reduceMotion) {
        _snapAnimations();
      }
    }
    final _SeedMarkColors next = _resolveColors(
      SeedColors.of(context),
      checked: widget.checked,
      tone: widget.tone,
      disabled: widget.disabled,
    );
    if (!_colorsInitialized) {
      _colorsInitialized = true;
      _trackFrom = next.track;
      _trackTo = next.track;
      _thumbFrom = next.thumb;
      _thumbTo = next.thumb;
    } else if (_trackTo != next.track || _thumbTo != next.thumb) {
      _startColorTransition(next, reduceMotion: _reduceMotion);
    }
  }

  @override
  void didUpdateWidget(covariant SeedSwitchMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool reduceMotion = _resolveReduceMotion();
    if (oldWidget.checked != widget.checked) {
      if (reduceMotion) {
        _transformController.value = widget.checked ? 1 : 0;
      } else {
        _transformController.animateTo(
          widget.checked ? 1 : 0,
          duration: SeedMotion.d3,
          curve: SeedMotion.easing,
        );
      }
    }
    if (oldWidget.checked != widget.checked ||
        oldWidget.tone != widget.tone ||
        oldWidget.disabled != widget.disabled) {
      final _SeedMarkColors next = _resolveColors(
        SeedColors.of(context),
        checked: widget.checked,
        tone: widget.tone,
        disabled: widget.disabled,
      );
      if (_trackTo != next.track || _thumbTo != next.thumb) {
        _startColorTransition(next, reduceMotion: reduceMotion);
      }
    }
    if (oldWidget.disabled != widget.disabled) {
      if (reduceMotion) {
        _opacityController.value =
            widget.disabled ? _seedDisabledTrackOpacity : 1;
      } else {
        _opacityController.animateTo(
          widget.disabled ? _seedDisabledTrackOpacity : 1,
          duration: SeedMotion.d1,
          curve: SeedMotion.easing,
        );
      }
    }
    final bool pressedTarget = widget.pressed && !widget.disabled;
    final bool oldPressedTarget = oldWidget.pressed && !oldWidget.disabled;
    if (pressedTarget != oldPressedTarget) {
      if (reduceMotion) {
        _pressController.value = pressedTarget ? 1 : 0;
      } else {
        _pressController.animateTo(
          pressedTarget ? 1 : 0,
          duration: SeedMotion.d3,
          curve: SeedMotion.pressCurve,
        );
      }
    }
    if (oldWidget.focused != widget.focused) {
      if (reduceMotion) {
        _focusController.value = widget.focused ? 1 : 0;
      } else {
        _focusController.animateTo(
          widget.focused ? 1 : 0,
          duration: SeedMotion.d3,
          curve: SeedMotion.easing,
        );
      }
    }
  }

  void _startColorTransition(
    _SeedMarkColors next, {
    bool reduceMotion = false,
  }) {
    if (reduceMotion) {
      _trackFrom = next.track;
      _thumbFrom = next.thumb;
      _trackTo = next.track;
      _thumbTo = next.thumb;
      _colorController.value = 1;
      return;
    }
    final _SeedMarkColors current = _currentColors();
    _trackFrom = current.track;
    _thumbFrom = current.thumb;
    _trackTo = next.track;
    _thumbTo = next.thumb;
    _colorController.forward(from: 0);
  }

  _SeedMarkColors _currentColors() {
    final double totalUs =
        (_seedColorDelay + SeedMotion.d1).inMicroseconds.toDouble();
    final double delayUs = _seedColorDelay.inMicroseconds.toDouble();
    final double durationUs = SeedMotion.d1.inMicroseconds.toDouble();
    final double elapsedUs = _colorController.value * totalUs;
    final double raw = ((elapsedUs - delayUs) / durationUs).clamp(0.0, 1.0);
    final double t = SeedMotion.easing.transform(raw);
    return _SeedMarkColors(
      track: Color.lerp(_trackFrom, _trackTo, t) ?? _trackTo,
      thumb: Color.lerp(_thumbFrom, _thumbTo, t) ?? _thumbTo,
    );
  }

  static _SeedMarkColors _resolveColors(
    SeedColors colors, {
    required bool checked,
    required SeedSwitchTone tone,
    required bool disabled,
  }) {
    final Color track;
    final Color thumb;
    if (tone == SeedSwitchTone.brand) {
      track = checked ? colors.bgBrandSolid : colors.palette.gray600;
      thumb = checked ? colors.fgOnBrandSolid : colors.palette.staticWhite;
    } else {
      track =
          checked && !disabled ? colors.bgNeutralSolid : colors.palette.gray600;
      thumb = disabled
          ? colors.palette.staticBlackAlpha700
          : colors.fgOnNeutralSolid;
    }
    return _SeedMarkColors(track: track, thumb: thumb);
  }

  @override
  void dispose() {
    _transformController.dispose();
    _colorController.dispose();
    _opacityController.dispose();
    _pressController.dispose();
    _focusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedSwitchMetrics metrics = _SeedSwitchMetrics.of(widget.size);
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final double pressedScale = SeedMotion.scaleForSize(
      Size(metrics.trackWidth, metrics.trackHeight),
    );

    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        final _SeedMarkColors markColors = _currentColors();
        final double thumbProgress = _transformController.value;
        final double thumbScale = lerpDouble(_seedThumbUncheckedScale,
                _seedThumbCheckedScale, thumbProgress) ??
            _seedThumbCheckedScale;
        final double thumbTranslate = metrics.thumbTranslate * thumbProgress;
        final double pressProgress = reduceMotion ? 0 : _pressController.value;
        final double scale = lerpDouble(1, pressedScale, pressProgress) ?? 1;
        final double ringOpacity = _focusController.value;
        final Color ringColor = Color.lerp(
              const Color(0x00000000),
              colors.strokeFocusRing,
              ringOpacity,
            ) ??
            const Color(0x00000000);

        final Widget track = Container(
          key: _seedSwitchTrackKey,
          width: metrics.trackWidth,
          height: metrics.trackHeight,
          decoration: BoxDecoration(
            color: markColors.track,
            borderRadius: borderRadius,
          ),
          child: Padding(
            padding: EdgeInsets.all(metrics.trackPadding),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Transform.scale(
                key: _seedSwitchThumbScaleKey,
                scale: thumbScale,
                child: Transform.translate(
                  key: _seedSwitchThumbTranslateKey,
                  offset: Offset(thumbTranslate, 0),
                  child: Container(
                    key: _seedSwitchThumbKey,
                    width: metrics.thumbWidth,
                    height: metrics.thumbHeight,
                    decoration: BoxDecoration(
                      color: markColors.thumb,
                      borderRadius: borderRadius,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        return Opacity(
          opacity: _opacityController.value,
          child: Transform.scale(
            key: _seedSwitchPressScaleKey,
            scale: scale,
            child: CustomPaint(
              foregroundPainter: ringOpacity > 0
                  ? _SeedSwitchFocusRingPainter(
                      color: ringColor,
                      borderRadius: borderRadius,
                    )
                  : null,
              child: track,
            ),
          ),
        );
      },
    );
  }
}

class _SeedMarkColors {
  const _SeedMarkColors({required this.track, required this.thumb});

  final Color track;
  final Color thumb;
}

class _SeedSwitchMetrics {
  const _SeedSwitchMetrics({
    required this.trackWidth,
    required this.trackHeight,
    required this.trackPadding,
    required this.thumbWidth,
    required this.thumbHeight,
    required this.thumbTranslate,
    required this.rootMinHeight,
    required this.gap,
    required this.labelFontSize,
    required this.labelLineHeight,
    required this.markMarginTop,
  });

  final double trackWidth;
  final double trackHeight;
  final double trackPadding;
  final double thumbWidth;
  final double thumbHeight;
  final double thumbTranslate;
  final double rootMinHeight;
  final double gap;
  final double labelFontSize;
  final double labelLineHeight;
  final double markMarginTop;

  static _SeedSwitchMetrics of(SeedSwitchSize size) {
    switch (size) {
      case SeedSwitchSize.size16:
        return const _SeedSwitchMetrics(
          trackWidth: 26,
          trackHeight: 16,
          trackPadding: 2,
          thumbWidth: 12,
          thumbHeight: 12,
          thumbTranslate: 10,
          rootMinHeight: 24,
          gap: 6,
          labelFontSize: 13,
          labelLineHeight: 18,
          markMarginTop: 4,
        );
      case SeedSwitchSize.size24:
        return const _SeedSwitchMetrics(
          trackWidth: 38,
          trackHeight: 24,
          trackPadding: 2,
          thumbWidth: 20,
          thumbHeight: 20,
          thumbTranslate: 14,
          rootMinHeight: 24,
          gap: 8,
          labelFontSize: 14,
          labelLineHeight: 19,
          markMarginTop: 0,
        );
      case SeedSwitchSize.size32:
        return const _SeedSwitchMetrics(
          trackWidth: 52,
          trackHeight: 32,
          trackPadding: 3,
          thumbWidth: 26,
          thumbHeight: 26,
          thumbTranslate: 20,
          rootMinHeight: 32,
          gap: 10,
          labelFontSize: 16,
          labelLineHeight: 22,
          markMarginTop: 0,
        );
    }
  }
}

class _SeedSwitchFocusRingPainter extends CustomPainter {
  const _SeedSwitchFocusRingPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = _seedFocusRingOffset + _seedFocusRingStrokeWidth / 2;
    final Rect rect = Rect.fromLTRB(
      -inset,
      -inset,
      size.width + inset,
      size.height + inset,
    );
    final BorderRadius ringRadius = BorderRadius.only(
      topLeft: Radius.circular(borderRadius.topLeft.x + inset),
      topRight: Radius.circular(borderRadius.topRight.x + inset),
      bottomLeft: Radius.circular(borderRadius.bottomLeft.x + inset),
      bottomRight: Radius.circular(borderRadius.bottomRight.x + inset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _seedFocusRingStrokeWidth;
    canvas.drawRRect(ringRadius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(covariant _SeedSwitchFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
