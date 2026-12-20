import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedSliderTickWeight { thin, thick }

enum SeedSliderValueIndicatorTrigger { auto, hover, active }

enum SeedSliderMarkerAlign { start, center, end }

class SeedSliderMarker {
  const SeedSliderMarker(
    this.value, {
    this.label,
    this.align,
  });

  final double value;
  final String? label;
  final SeedSliderMarkerAlign? align;
}

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX3 = 12;
const double _dimensionX5 = 20;
const double _handleHeight = 26;
const double _trackHeight = _dimensionX1;
const double _thumbSize = _dimensionX5;
const double _thumbPressedScale = 1.2;
const double _tickThinWidth = 1;
const double _tickThickWidth = _dimensionX1;
const double _valueIndicatorPaddingX = _dimensionX2;
const double _valueIndicatorPaddingY = _dimensionX1;
const double _valueIndicatorOffsetY = _dimensionX3;
const double _valueIndicatorMinWidth = _dimensionX2 * 2 + _dimensionX2;
const double _valueIndicatorEnterScale = 0.9;
const double _arrowWidth = _dimensionX2;
const double _arrowHeight = _dimensionX1_5;
const double _arrowTipRadius = _dimensionX0_5;
const double _focusRingStrokeWidth = _dimensionX0_5;
const double _focusRingOffset = _dimensionX0_5;
const double _markerFontSize = 13;
const double _markerLineHeight = 18;
const double _indicatorFontSize = 13;
const double _indicatorLineHeight = 18;
const double _valueIndicatorBottom =
    _handleHeight / 2 - _thumbSize / 2 - _valueIndicatorOffsetY;
const double _fallbackWidth = 240;

class SeedSlider extends StatefulWidget {
  const SeedSlider({
    super.key,
    required this.min,
    required this.max,
    this.values,
    this.defaultValues,
    this.step = 1,
    this.allowedValues = const <double>[],
    this.minStepsBetweenThumbs = 0,
    this.onValuesChange,
    this.onValuesCommit,
    this.ticks = const <double>[],
    this.tickWeight = SeedSliderTickWeight.thin,
    this.markers = const <SeedSliderMarker>[],
    this.hideRange = false,
    this.hideValueIndicator = false,
    this.valueIndicatorTrigger = SeedSliderValueIndicatorTrigger.auto,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.jumpMultiplier = 10,
    this.dragStartDelayInMilliseconds = 150,
    this.getSemanticLabel,
    this.getSemanticValueText,
    this.getValueIndicatorLabel,
    this.semanticLabel,
    this.semanticHint,
    this.focusNode,
    this.focusNodes,
    this.autofocus = false,
  })  : assert(
          min <= max,
          'SeedSlider min must be less than or equal to max.',
        ),
        assert(
          step > 0,
          'SeedSlider step must be greater than 0.',
        ),
        assert(
          minStepsBetweenThumbs >= 0,
          'SeedSlider minStepsBetweenThumbs must be greater than or equal to 0.',
        ),
        assert(
          jumpMultiplier > 0,
          'SeedSlider jumpMultiplier must be greater than 0.',
        ),
        assert(
          dragStartDelayInMilliseconds >= 0,
          'SeedSlider dragStartDelayInMilliseconds must be greater than or equal to 0.',
        ),
        assert(
          focusNode == null || focusNodes == null,
          'Provide either focusNode or focusNodes, not both.',
        );

  final double min;
  final double max;
  final List<double>? values;
  final List<double>? defaultValues;
  final double step;
  final List<double> allowedValues;
  final int minStepsBetweenThumbs;
  final ValueChanged<List<double>>? onValuesChange;
  final ValueChanged<List<double>>? onValuesCommit;
  final List<double> ticks;
  final SeedSliderTickWeight tickWeight;
  final List<SeedSliderMarker> markers;
  final bool hideRange;
  final bool hideValueIndicator;
  final SeedSliderValueIndicatorTrigger valueIndicatorTrigger;
  final bool disabled;
  final bool readOnly;
  final bool invalid;
  final double jumpMultiplier;
  final int dragStartDelayInMilliseconds;
  final String? Function(int thumbIndex)? getSemanticLabel;
  final String Function(double value)? getSemanticValueText;
  final Widget Function(double value, int thumbIndex)? getValueIndicatorLabel;
  final String? semanticLabel;
  final String? semanticHint;
  final FocusNode? focusNode;
  final List<FocusNode?>? focusNodes;
  final bool autofocus;

  @override
  State<SeedSlider> createState() => _SeedSliderState();
}

class _SeedSliderState extends State<SeedSlider> {
  late List<double> _uncontrolledValues;
  final Map<int, FocusNode> _ownedFocusNodes = <int, FocusNode>{};
  Timer? _dragTimer;
  int? _activePointer;
  int? _draggingIndex;
  int? _activeThumbIndex;
  int? _hoveredIndex;
  int? _focusedIndex;
  int? _focusVisibleIndex;
  double _pointerDownX = 0;
  double _controlWidth = 0;
  bool _trackPointerDown = false;
  List<double>? _pendingCommit;

  List<double> get _values => _normalize(widget.values ?? _uncontrolledValues);

  @override
  void initState() {
    super.initState();
    _uncontrolledValues = _normalize(widget.defaultValues ?? const <double>[]);
  }

  @override
  void didUpdateWidget(covariant SeedSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values != widget.values && widget.values != null) {
      _uncontrolledValues = _normalize(widget.values!);
    }
    if (widget.disabled && !oldWidget.disabled) {
      _hoveredIndex = null;
      _focusedIndex = null;
      _focusVisibleIndex = null;
    }
    if ((widget.disabled && !oldWidget.disabled) ||
        (widget.readOnly && !oldWidget.readOnly)) {
      _dragTimer?.cancel();
      _dragTimer = null;
      _activePointer = null;
      _draggingIndex = null;
      _activeThumbIndex = null;
      _trackPointerDown = false;
      _pendingCommit = null;
    }
  }

  @override
  void dispose() {
    _dragTimer?.cancel();
    for (final FocusNode node in _ownedFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  List<double> _normalize(List<double> input) {
    if (input.isEmpty) {
      final double midpoint = (widget.min + widget.max) / 2;
      return <double>[midpoint];
    }
    final List<double> sorted = input
        .map((double value) => value.clamp(widget.min, widget.max).toDouble())
        .toList()
      ..sort();
    return sorted;
  }

  int _stepDecimals() {
    int decimals = _decimalPlaces(widget.step);
    decimals = math.max(decimals, _decimalPlaces(widget.min));
    decimals = math.max(decimals, _decimalPlaces(widget.max));
    return decimals;
  }

  double _valueToPercent(double value) {
    final double span = widget.max - widget.min;
    if (span <= 0) {
      return 0;
    }
    return (((value - widget.min) / span) * 100).clamp(0.0, 100.0);
  }

  double _thumbCenterX(double percent, double width, bool rtl) {
    final double clamped = percent.clamp(0.0, 100.0);
    final double offset = _thumbSize / 2 - (clamped / 50) * (_thumbSize / 2);
    final double ltrCenter = width * clamped / 100 + offset;
    return rtl ? width - ltrCenter : ltrCenter;
  }

  double _valueFromX(double x, double width, bool rtl) {
    if (width <= 0) {
      return widget.min;
    }
    final double ratio = (x / width).clamp(0.0, 1.0);
    final double valueRatio = rtl ? 1 - ratio : ratio;
    return widget.min + (widget.max - widget.min) * valueRatio;
  }

  List<double> _sortedAllowedValues() {
    final List<double> allowed = List<double>.of(widget.allowedValues)..sort();
    return allowed;
  }

  double _closestAllowedValue(double value, List<double> allowed) {
    double closest = allowed.first;
    double minDistance = (value - closest).abs();
    for (final double candidate in allowed) {
      final double distance = (value - candidate).abs();
      if (distance < minDistance) {
        minDistance = distance;
        closest = candidate;
      }
    }
    return closest;
  }

  double? _nextAllowedValue(
    double currentValue,
    int direction,
    List<double> allowed,
  ) {
    if (allowed.isEmpty) {
      return null;
    }
    final int currentIndex = allowed.indexOf(currentValue);
    if (currentIndex == -1) {
      final double closest = _closestAllowedValue(currentValue, allowed);
      final int closestIndex = allowed.indexOf(closest);
      if (direction == 1 && closestIndex < allowed.length - 1) {
        return allowed[closestIndex + 1];
      }
      if (direction == -1 && closestIndex > 0) {
        return allowed[closestIndex - 1];
      }
      return closest;
    }
    final int nextIndex = currentIndex + direction;
    if (nextIndex >= 0 && nextIndex < allowed.length) {
      return allowed[nextIndex];
    }
    return null;
  }

  double _snapRaw(double value) {
    final List<double> allowed = _sortedAllowedValues();
    if (allowed.isNotEmpty) {
      return _closestAllowedValue(value, allowed);
    }
    final double snapped =
        ((value - widget.min) / widget.step).round() * widget.step + widget.min;
    final double rounded = _roundValue(snapped, _stepDecimals());
    return rounded.clamp(widget.min, widget.max).toDouble();
  }

  bool _hasMinSteps(List<double> values) {
    if (widget.allowedValues.isNotEmpty ||
        widget.minStepsBetweenThumbs <= 0 ||
        values.length < 2) {
      return true;
    }
    double minGap = double.infinity;
    for (int i = 1; i < values.length; i++) {
      final double gap = values[i] - values[i - 1];
      if (gap < minGap) {
        minGap = gap;
      }
    }
    return minGap + 1e-9 >= widget.minStepsBetweenThumbs * widget.step;
  }

  int _closestValueIndex(List<double> values, double nextValue) {
    if (values.length <= 1) {
      return 0;
    }
    double closestDistance = (values[0] - nextValue).abs();
    int closestIndex = 0;
    for (int i = 1; i < values.length; i++) {
      final double distance = (values[i] - nextValue).abs();
      if (distance < closestDistance) {
        closestDistance = distance;
        closestIndex = i;
      }
    }
    return closestIndex;
  }

  bool _valuesEqual(List<double> a, List<double> b) {
    if (a.length != b.length) {
      return false;
    }
    for (int i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 1e-9) {
        return false;
      }
    }
    return true;
  }

  int? _updateValues(
    double rawValue,
    int atIndex, {
    bool commit = false,
  }) {
    if (widget.disabled || widget.readOnly) {
      return null;
    }
    final List<double> current = _values;
    if (atIndex < 0 || atIndex >= current.length) {
      return null;
    }
    final double nextValue = _snapRaw(rawValue);
    final List<double> sorted = List<double>.of(current);
    sorted[atIndex] = nextValue;
    sorted.sort();
    if (!_hasMinSteps(sorted)) {
      return null;
    }
    if (_valuesEqual(sorted, current)) {
      return null;
    }
    final int newIndex = sorted.indexOf(nextValue);
    final List<double> next = List<double>.unmodifiable(sorted);
    setState(() {
      if (widget.values == null) {
        _uncontrolledValues = next;
      }
      if (_draggingIndex != null) {
        _draggingIndex = newIndex;
        _activeThumbIndex = newIndex;
      }
      _pendingCommit = commit ? null : next;
    });
    SeedHaptics.selection();
    widget.onValuesChange?.call(next);
    if (commit) {
      widget.onValuesCommit?.call(next);
    }
    return newIndex;
  }

  FocusNode _focusNodeFor(int index) {
    final List<FocusNode?>? providedList = widget.focusNodes;
    if (providedList != null &&
        index < providedList.length &&
        providedList[index] != null) {
      return providedList[index]!;
    }
    if (index == 0 && widget.focusNode != null) {
      return widget.focusNode!;
    }
    return _ownedFocusNodes.putIfAbsent(index, FocusNode.new);
  }

  void _focusThumbFromKeyboard(int index) {
    final FocusNode node = _focusNodeFor(index);
    if (node.context != null && !node.hasFocus) {
      node.requestFocus();
    }
    if (mounted) {
      setState(() {
        _focusVisibleIndex = index;
      });
    }
  }

  void _keyboardAdjust(int atIndex, int direction, double multiplier) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final List<double> current = _values;
    if (atIndex < 0 || atIndex >= current.length) {
      return;
    }
    setState(() {
      _focusVisibleIndex = atIndex;
    });
    final List<double> allowed = _sortedAllowedValues();
    int? newIndex;
    if (allowed.isNotEmpty) {
      final double currentValue = current[atIndex];
      double nextValue = currentValue;
      final int steps = math.max(1, multiplier.round().abs());
      for (int i = 0; i < steps; i++) {
        final double? candidate =
            _nextAllowedValue(nextValue, direction, allowed);
        if (candidate == null) {
          break;
        }
        nextValue = candidate;
      }
      if (nextValue == currentValue) {
        return;
      }
      newIndex = _updateValues(nextValue, atIndex, commit: true);
    } else {
      newIndex = _updateValues(
        current[atIndex] + widget.step * multiplier * direction,
        atIndex,
        commit: true,
      );
    }
    if (newIndex != null) {
      _focusThumbFromKeyboard(newIndex);
    }
  }

  void _keyboardSetEdge(int focusedIndex, {required bool end}) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final List<double> current = _values;
    if (current.isEmpty) {
      return;
    }
    setState(() {
      _focusVisibleIndex = focusedIndex;
    });
    final List<double> allowed = _sortedAllowedValues();
    final double target = allowed.isNotEmpty
        ? (end ? allowed.last : allowed.first)
        : (end ? widget.max : widget.min);
    final int targetIndex = end ? current.length - 1 : 0;
    final int? newIndex = _updateValues(target, targetIndex, commit: true);
    if (newIndex != null) {
      _focusThumbFromKeyboard(newIndex);
    }
  }

  void _semanticAdjust(int index, int direction) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final List<double> current = _values;
    if (index < 0 || index >= current.length) {
      return;
    }
    final List<double> allowed = _sortedAllowedValues();
    if (allowed.isNotEmpty) {
      final double? next =
          _nextAllowedValue(current[index], direction, allowed);
      if (next != null) {
        _updateValues(next, index, commit: true);
      }
    } else {
      _updateValues(
        current[index] + widget.step * direction,
        index,
        commit: true,
      );
    }
  }

  double? _adjacentSemanticValue(
      int index, double currentValue, int direction) {
    if (widget.disabled) {
      return null;
    }
    final List<double> allowed = _sortedAllowedValues();
    if (allowed.isNotEmpty) {
      return _nextAllowedValue(currentValue, direction, allowed) ??
          currentValue;
    }
    final double candidate = _snapRaw(
      currentValue + widget.step * direction,
    );
    if ((candidate - currentValue).abs() <= 1e-9) {
      return currentValue;
    }
    return candidate;
  }

  Map<ShortcutActivator, Intent> _shortcutsFor(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final int horizontalForward = rtl ? -1 : 1;
    final int horizontalBackward = rtl ? 1 : -1;
    final double jump = widget.jumpMultiplier;
    return <ShortcutActivator, Intent>{
      const SingleActivator(LogicalKeyboardKey.arrowRight):
          _SliderAdjustIntent(horizontalForward, 1),
      SingleActivator(LogicalKeyboardKey.arrowRight, shift: true):
          _SliderAdjustIntent(horizontalForward, jump),
      const SingleActivator(LogicalKeyboardKey.arrowLeft):
          _SliderAdjustIntent(horizontalBackward, 1),
      SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true):
          _SliderAdjustIntent(horizontalBackward, jump),
      const SingleActivator(LogicalKeyboardKey.arrowUp):
          _SliderAdjustIntent(horizontalForward, 1),
      SingleActivator(LogicalKeyboardKey.arrowUp, shift: true):
          _SliderAdjustIntent(horizontalForward, jump),
      const SingleActivator(LogicalKeyboardKey.arrowDown):
          _SliderAdjustIntent(horizontalBackward, 1),
      SingleActivator(LogicalKeyboardKey.arrowDown, shift: true):
          _SliderAdjustIntent(horizontalBackward, jump),
      const SingleActivator(LogicalKeyboardKey.pageUp):
          _SliderAdjustIntent(1, jump),
      const SingleActivator(LogicalKeyboardKey.pageDown):
          _SliderAdjustIntent(-1, jump),
      const SingleActivator(LogicalKeyboardKey.home):
          const _SliderEdgeIntent(end: false),
      const SingleActivator(LogicalKeyboardKey.end):
          const _SliderEdgeIntent(end: true),
    };
  }

  Map<Type, Action<Intent>> _actionsFor(int index) {
    return <Type, Action<Intent>>{
      _SliderAdjustIntent: CallbackAction<_SliderAdjustIntent>(
        onInvoke: (_SliderAdjustIntent intent) {
          _keyboardAdjust(index, intent.direction, intent.multiplier);
          return null;
        },
      ),
      _SliderEdgeIntent: CallbackAction<_SliderEdgeIntent>(
        onInvoke: (_SliderEdgeIntent intent) {
          _keyboardSetEdge(index, end: intent.end);
          return null;
        },
      ),
    };
  }

  void _handlePointerDown(PointerDownEvent event) {
    if ((event.buttons & kPrimaryButton) == 0) {
      return;
    }
    if (widget.disabled || _activePointer != null) {
      return;
    }
    final double width = _controlWidth;
    if (width <= 0) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<double> values = _values;
    final Offset position = event.localPosition;
    final double valueAtPointer = _valueFromX(position.dx, width, rtl);
    int? hitThumbIndex;
    for (int i = 0; i < values.length; i++) {
      final double centerX = _thumbCenterX(
        _valueToPercent(values[i]),
        width,
        rtl,
      );
      final bool insideX = (position.dx - centerX).abs() <= _thumbSize / 2;
      final bool insideY =
          (position.dy - _handleHeight / 2).abs() <= _thumbSize / 2;
      if (insideX && insideY) {
        hitThumbIndex = _closestValueIndex(values, valueAtPointer);
        break;
      }
    }
    _activePointer = event.pointer;
    _pointerDownX = position.dx;
    _pendingCommit = null;
    if (hitThumbIndex != null) {
      _activeThumbIndex = hitThumbIndex;
      if (widget.readOnly) {
        _draggingIndex = null;
        return;
      }
      setState(() {
        _draggingIndex = hitThumbIndex;
      });
      return;
    }
    _trackPointerDown = true;
    _activeThumbIndex = _closestValueIndex(values, valueAtPointer);
    if (widget.readOnly) {
      return;
    }
    _dragTimer?.cancel();
    _dragTimer = Timer(
      Duration(milliseconds: widget.dragStartDelayInMilliseconds),
      _handleDragTimer,
    );
  }

  void _handleDragTimer() {
    _dragTimer = null;
    if (!mounted ||
        _activePointer == null ||
        _draggingIndex != null ||
        widget.disabled ||
        widget.readOnly) {
      return;
    }
    final int? index = _activeThumbIndex;
    if (index == null) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double value = _valueFromX(_pointerDownX, _controlWidth, rtl);
    setState(() {
      _draggingIndex = index;
      _pendingCommit = null;
    });
    _updateValues(value, index);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final double width = _controlWidth;
    if (width <= 0) {
      return;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double value = _valueFromX(event.localPosition.dx, width, rtl);
    if (_dragTimer != null) {
      _dragTimer!.cancel();
      _dragTimer = null;
      final int? index = _activeThumbIndex;
      if (index == null) {
        return;
      }
      setState(() {
        _draggingIndex = index;
        _pendingCommit = null;
      });
      _updateValues(value, index);
      return;
    }
    final int? index = _draggingIndex;
    if (index != null) {
      _updateValues(value, index);
    }
  }

  void _clearPointerState() {
    if (_activePointer == null &&
        _draggingIndex == null &&
        _activeThumbIndex == null &&
        !_trackPointerDown) {
      return;
    }
    setState(() {
      _activePointer = null;
      _draggingIndex = null;
      _activeThumbIndex = null;
      _trackPointerDown = false;
    });
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    final bool pendingTap = _dragTimer != null && _trackPointerDown;
    if (_dragTimer != null) {
      _dragTimer!.cancel();
      _dragTimer = null;
    }
    final int? draggingIndex = _draggingIndex;
    final double downX = _pointerDownX;
    final List<double> values = _values;
    final List<double>? pending = _pendingCommit;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    _clearPointerState();
    if (pendingTap && !widget.disabled && !widget.readOnly) {
      final double valueAtDown = _valueFromX(downX, _controlWidth, rtl);
      final int closestIndex = _closestValueIndex(values, valueAtDown);
      _pendingCommit = null;
      _updateValues(valueAtDown, closestIndex, commit: true);
      return;
    }
    _pendingCommit = null;
    if (draggingIndex != null && pending != null) {
      widget.onValuesCommit?.call(pending);
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    _dragTimer?.cancel();
    _dragTimer = null;
    final List<double>? pending = _pendingCommit;
    _pendingCommit = null;
    _clearPointerState();
    if (pending != null) {
      widget.onValuesCommit?.call(pending);
    }
  }

  bool _isIndicatorShown(int index) {
    if (widget.hideValueIndicator || widget.disabled) {
      return false;
    }
    if (_focusVisibleIndex == index) {
      return true;
    }
    switch (widget.valueIndicatorTrigger) {
      case SeedSliderValueIndicatorTrigger.active:
        return _draggingIndex == index;
      case SeedSliderValueIndicatorTrigger.hover:
      case SeedSliderValueIndicatorTrigger.auto:
        if (_draggingIndex != null) {
          return _draggingIndex == index;
        }
        return _hoveredIndex == index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<double> values = _values;
    final Color trackColor =
        widget.disabled ? colors.bgDisabled : colors.palette.gray400;
    final Color rangeColor =
        widget.disabled ? colors.fgDisabled : colors.fgNeutral;
    final Color thumbColor =
        widget.disabled ? colors.fgDisabled : colors.bgNeutralSolid;
    final Color markerColor =
        widget.disabled ? colors.fgDisabled : colors.fgNeutralMuted;
    final TextStyle markerStyle = typography.caption.copyWith(
      fontSize: _markerFontSize,
      height: _markerLineHeight / _markerFontSize,
      fontWeight: SeedTypography.regular,
      color: markerColor,
    );
    final TextStyle indicatorStyle = typography.caption.copyWith(
      fontSize: _indicatorFontSize,
      height: _indicatorLineHeight / _indicatorFontSize,
      fontWeight: SeedTypography.medium,
      color: colors.fgOnNeutralSolid,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width =
            constraints.hasBoundedWidth && constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : _fallbackWidth;
        _controlWidth = width;
        final Widget control = Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _handlePointerDown,
          onPointerMove: _handlePointerMove,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerCancel,
          child: MouseRegion(
            cursor: widget.disabled
                ? SystemMouseCursors.forbidden
                : (_draggingIndex != null
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.basic),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: (_handleHeight - _trackHeight) / 2,
                  height: _trackHeight,
                  child: _buildTrack(
                    width: width,
                    rtl: rtl,
                    reduceMotion: reduceMotion,
                    values: values,
                    colors: colors,
                    radii: radii,
                    trackColor: trackColor,
                    rangeColor: rangeColor,
                  ),
                ),
                for (int i = 0; i < values.length; i++)
                  _buildThumb(
                    context,
                    index: i,
                    value: values[i],
                    width: width,
                    rtl: rtl,
                    reduceMotion: reduceMotion,
                    colors: colors,
                    thumbColor: thumbColor,
                  ),
                if (!widget.hideValueIndicator)
                  for (int i = 0; i < values.length; i++)
                    _buildValueIndicator(
                      index: i,
                      value: values[i],
                      width: width,
                      rtl: rtl,
                      reduceMotion: reduceMotion,
                      colors: colors,
                      radii: radii,
                      indicatorStyle: indicatorStyle,
                    ),
              ],
            ),
          ),
        );

        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: _handleHeight,
                child: control,
              ),
              if (widget.markers.isNotEmpty) ...<Widget>[
                const SizedBox(height: _dimensionX0_5),
                SizedBox(
                  height: _markerLineHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: _buildMarkers(
                      width: width,
                      rtl: rtl,
                      style: markerStyle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrack({
    required double width,
    required bool rtl,
    required bool reduceMotion,
    required List<double> values,
    required SeedColors colors,
    required SeedRadii radii,
    required Color trackColor,
    required Color rangeColor,
  }) {
    final BorderRadius trackRadius = BorderRadius.circular(radii.full);
    final List<double> percentages =
        values.map(_valueToPercent).toList(growable: false);
    final double startPercent =
        values.length > 1 ? percentages.reduce(math.min) : 0;
    final double endOffsetPercent = 100 - percentages.reduce(math.max);
    final Duration rangeDuration =
        reduceMotion || _draggingIndex != null ? Duration.zero : SeedMotion.d3;
    final double rangeLeft =
        width * (rtl ? endOffsetPercent : startPercent) / 100;
    final double rangeRight =
        width * (rtl ? startPercent : endOffsetPercent) / 100;
    return Container(
      key: const ValueKey<String>('seed_slider_track'),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: trackRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          if (!widget.hideRange)
            AnimatedPositioned(
              duration: rangeDuration,
              curve: SeedMotion.easing,
              left: rangeLeft,
              right: rangeRight,
              top: 0,
              bottom: 0,
              child: Container(
                key: const ValueKey<String>('seed_slider_range'),
                decoration: BoxDecoration(
                  color: rangeColor,
                  borderRadius: trackRadius,
                ),
              ),
            ),
          for (int i = 0; i < widget.ticks.length; i++)
            _buildTick(
              index: i,
              value: widget.ticks[i],
              width: width,
              rtl: rtl,
              colors: colors,
            ),
        ],
      ),
    );
  }

  Widget _buildTick({
    required int index,
    required double value,
    required double width,
    required bool rtl,
    required SeedColors colors,
  }) {
    final double tickWidth = widget.tickWeight == SeedSliderTickWeight.thick
        ? _tickThickWidth
        : _tickThinWidth;
    final double percent = _valueToPercent(value);
    final double clamped = percent.clamp(0.0, 100.0);
    final double offset = _thumbSize / 2 - (clamped / 50) * (_thumbSize / 2);
    final double ltrCenter = width * clamped / 100 + offset;
    final double center = rtl ? width - ltrCenter : ltrCenter;
    return Positioned(
      left: center - tickWidth / 2,
      top: 0,
      bottom: 0,
      width: tickWidth,
      child: Container(
        key: ValueKey<String>('seed_slider_tick_$index'),
        color: colors.fgOnNeutralSolid,
      ),
    );
  }

  Widget _buildThumb(
    BuildContext context, {
    required int index,
    required double value,
    required double width,
    required bool rtl,
    required bool reduceMotion,
    required SeedColors colors,
    required Color thumbColor,
  }) {
    final double percent = _valueToPercent(value);
    final double centerX = _thumbCenterX(percent, width, rtl);
    final bool dragging = _draggingIndex == index && !widget.disabled;
    final bool focused = _focusVisibleIndex == index;
    final bool hasFocus = _focusedIndex == index;
    final FocusNode node = _focusNodeFor(index);
    final Duration moveDuration =
        reduceMotion || _draggingIndex != null ? Duration.zero : SeedMotion.d3;
    final Duration scaleDuration = reduceMotion ? Duration.zero : SeedMotion.d3;
    final String? label =
        widget.getSemanticLabel?.call(index) ?? widget.semanticLabel;
    final String valueText =
        widget.getSemanticValueText?.call(value) ?? _formatValue(value);
    final double? increasedValue = _adjacentSemanticValue(index, value, 1);
    final double? decreasedValue = _adjacentSemanticValue(index, value, -1);
    final String? increasedText = increasedValue == null
        ? null
        : (widget.getSemanticValueText?.call(increasedValue) ??
            _formatValue(increasedValue));
    final String? decreasedText = decreasedValue == null
        ? null
        : (widget.getSemanticValueText?.call(decreasedValue) ??
            _formatValue(decreasedValue));
    final Widget visual = MouseRegion(
      onEnter: widget.disabled
          ? null
          : (_) {
              if (_hoveredIndex != index) {
                setState(() {
                  _hoveredIndex = index;
                });
              }
            },
      onExit: widget.disabled
          ? null
          : (_) {
              if (_hoveredIndex == index) {
                setState(() {
                  _hoveredIndex = null;
                });
              }
            },
      child: AnimatedScale(
        key: ValueKey<String>('seed_slider_thumb_scale_$index'),
        scale: dragging ? _thumbPressedScale : 1,
        duration: scaleDuration,
        curve: SeedMotion.easing,
        child: CustomPaint(
          foregroundPainter: focused && !widget.disabled
              ? _SeedSliderThumbFocusRingPainter(
                  color: colors.strokeFocusRing,
                  radius: _thumbSize / 2,
                )
              : null,
          child: Container(
            key: ValueKey<String>('seed_slider_thumb_$index'),
            width: _thumbSize,
            height: _thumbSize,
            decoration: BoxDecoration(
              color: thumbColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
    final Widget focusable = FocusableActionDetector(
      focusNode: node,
      autofocus: index == 0 && widget.autofocus && !widget.disabled,
      enabled: !widget.disabled,
      includeFocusSemantics: false,
      mouseCursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : (dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab),
      shortcuts: _shortcutsFor(context),
      actions: _actionsFor(index),
      onShowFocusHighlight: (bool highlighted) {
        if (highlighted) {
          if (!widget.disabled && _focusVisibleIndex != index) {
            setState(() {
              _focusVisibleIndex = index;
            });
          }
        } else if (_focusVisibleIndex == index) {
          setState(() {
            _focusVisibleIndex = null;
          });
        }
      },
      onFocusChange: (bool focusedNow) {
        if (focusedNow) {
          if (_focusedIndex != index) {
            setState(() {
              _focusedIndex = index;
            });
          }
        } else if (_focusedIndex == index) {
          setState(() {
            _focusedIndex = null;
            if (_focusVisibleIndex == index) {
              _focusVisibleIndex = null;
            }
          });
        }
      },
      child: visual,
    );
    final Widget semantics = Semantics(
      container: true,
      slider: true,
      label: label,
      value: valueText,
      increasedValue: increasedText,
      decreasedValue: decreasedText,
      hint: widget.semanticHint,
      enabled: !widget.disabled,
      readOnly: widget.readOnly ? true : null,
      focusable: !widget.disabled,
      focused: hasFocus,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      onIncrease: !widget.disabled && !widget.readOnly
          ? () => _semanticAdjust(index, 1)
          : null,
      onDecrease: !widget.disabled && !widget.readOnly
          ? () => _semanticAdjust(index, -1)
          : null,
      child: focusable,
    );
    return AnimatedPositioned(
      duration: moveDuration,
      curve: SeedMotion.easing,
      top: (_handleHeight - _thumbSize) / 2,
      left: centerX - _thumbSize / 2,
      width: _thumbSize,
      height: _thumbSize,
      child: semantics,
    );
  }

  Widget _buildValueIndicator({
    required int index,
    required double value,
    required double width,
    required bool rtl,
    required bool reduceMotion,
    required SeedColors colors,
    required SeedRadii radii,
    required TextStyle indicatorStyle,
  }) {
    final double percent = _valueToPercent(value);
    final double anchorX = _thumbCenterX(percent, width, rtl);
    final bool shown = _isIndicatorShown(index);
    final Color bubbleColor = colors.bgNeutralSolid;
    final Widget? customLabel = widget.getValueIndicatorLabel?.call(
      value,
      index,
    );
    final Widget labelWidget = customLabel != null
        ? DefaultTextStyle(
            style: indicatorStyle,
            child: customLabel,
          )
        : Text(
            _formatValue(value),
            style: indicatorStyle,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
          );
    final Widget bubble = Container(
      key: ValueKey<String>('seed_slider_value_indicator_$index'),
      constraints: const BoxConstraints(minWidth: _valueIndicatorMinWidth),
      padding: const EdgeInsets.symmetric(
        horizontal: _valueIndicatorPaddingX,
        vertical: _valueIndicatorPaddingY,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.circular(radii.r15),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: labelWidget,
      ),
    );
    final Duration translateDuration =
        reduceMotion || _draggingIndex != null ? Duration.zero : SeedMotion.d3;
    final Duration showDuration = reduceMotion ? Duration.zero : SeedMotion.d4;
    final Widget overlay = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: anchorX),
      duration: translateDuration,
      curve: SeedMotion.easing,
      builder: (
        BuildContext context,
        double animatedAnchorX,
        Widget? child,
      ) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: shown ? 1 : 0),
          duration: showDuration,
          curve: shown ? SeedMotion.enter : SeedMotion.easing,
          builder: (
            BuildContext context,
            double progress,
            Widget? child,
          ) {
            return IgnorePointer(
              child: ExcludeSemantics(
                child: CustomMultiChildLayout(
                  delegate: _SeedSliderIndicatorLayoutDelegate(
                    anchorX: animatedAnchorX,
                    bottomY: _valueIndicatorBottom,
                  ),
                  children: <Widget>[
                    LayoutId(
                      id: _SeedSliderIndicatorLayoutDelegate.bubbleId,
                      child: Opacity(
                        opacity: progress,
                        child: Transform.scale(
                          scale: shown
                              ? _valueIndicatorEnterScale +
                                  (1 - _valueIndicatorEnterScale) * progress
                              : 1,
                          child: bubble,
                        ),
                      ),
                    ),
                    LayoutId(
                      id: _SeedSliderIndicatorLayoutDelegate.arrowId,
                      child: Opacity(
                        opacity: progress,
                        child: CustomPaint(
                          key: ValueKey<String>(
                            'seed_slider_value_indicator_arrow_$index',
                          ),
                          painter: _SeedSliderArrowPainter(color: bubbleColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    return Positioned.fill(child: overlay);
  }

  List<Widget> _buildMarkers({
    required double width,
    required bool rtl,
    required TextStyle style,
  }) {
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < widget.markers.length; i++) {
      final SeedSliderMarker marker = widget.markers[i];
      final double percent = _valueToPercent(marker.value);
      final double clamped = percent.clamp(0.0, 100.0);
      final bool isEdge =
          marker.value == widget.min || marker.value == widget.max;
      final double offset =
          isEdge ? 0 : _thumbSize / 2 - (clamped / 50) * (_thumbSize / 2);
      final double distance = width * clamped / 100 + offset;
      final double anchorX = rtl ? width - distance : distance;
      final SeedSliderMarkerAlign align = marker.align ??
          (marker.value == widget.min
              ? SeedSliderMarkerAlign.start
              : marker.value == widget.max
                  ? SeedSliderMarkerAlign.end
                  : SeedSliderMarkerAlign.center);
      final TextAlign textAlign;
      final double alignmentFactor;
      switch (align) {
        case SeedSliderMarkerAlign.start:
          textAlign = rtl ? TextAlign.right : TextAlign.left;
          alignmentFactor = rtl ? -1 : 0;
          break;
        case SeedSliderMarkerAlign.center:
          textAlign = TextAlign.center;
          alignmentFactor = -0.5;
          break;
        case SeedSliderMarkerAlign.end:
          textAlign = rtl ? TextAlign.left : TextAlign.right;
          alignmentFactor = rtl ? 0 : -1;
          break;
      }
      final String label = marker.label ?? _formatValue(marker.value);
      children.add(
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _SeedSliderMarkerLayoutDelegate(
              anchorX: anchorX,
              alignmentFactor: alignmentFactor,
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                key: ValueKey<String>('seed_slider_marker_$i'),
                style: style,
                textAlign: textAlign,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
      );
    }
    return children;
  }
}

class _SliderAdjustIntent extends Intent {
  const _SliderAdjustIntent(this.direction, this.multiplier);

  final int direction;
  final double multiplier;
}

class _SliderEdgeIntent extends Intent {
  const _SliderEdgeIntent({required this.end});

  final bool end;
}

class _SeedSliderIndicatorLayoutDelegate extends MultiChildLayoutDelegate {
  _SeedSliderIndicatorLayoutDelegate({
    required this.anchorX,
    required this.bottomY,
  });

  static const int bubbleId = 0;
  static const int arrowId = 1;

  final double anchorX;
  final double bottomY;

  @override
  void performLayout(Size size) {
    final Size bubbleSize = layoutChild(bubbleId, const BoxConstraints());
    final Size arrowSize = layoutChild(
      arrowId,
      const BoxConstraints.tightFor(width: _arrowWidth, height: _arrowHeight),
    );
    final double halfBubble = bubbleSize.width / 2;
    final double minCenter = halfBubble;
    final double maxCenter = size.width - halfBubble;
    final double centerX = math.max(
      minCenter,
      math.min(maxCenter, anchorX),
    );
    positionChild(
      bubbleId,
      Offset(centerX - halfBubble, bottomY - bubbleSize.height),
    );
    positionChild(
      arrowId,
      Offset(anchorX - arrowSize.width / 2, bottomY),
    );
  }

  @override
  bool shouldRelayout(
      covariant _SeedSliderIndicatorLayoutDelegate oldDelegate) {
    return oldDelegate.anchorX != anchorX || oldDelegate.bottomY != bottomY;
  }
}

class _SeedSliderMarkerLayoutDelegate extends SingleChildLayoutDelegate {
  _SeedSliderMarkerLayoutDelegate({
    required this.anchorX,
    required this.alignmentFactor,
  });

  final double anchorX;
  final double alignmentFactor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return const BoxConstraints();
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(anchorX + alignmentFactor * childSize.width, 0);
  }

  @override
  bool shouldRelayout(covariant _SeedSliderMarkerLayoutDelegate oldDelegate) {
    return oldDelegate.anchorX != anchorX ||
        oldDelegate.alignmentFactor != alignmentFactor;
  }
}

class _SeedSliderThumbFocusRingPainter extends CustomPainter {
  const _SeedSliderThumbFocusRingPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double ringRadius =
        radius + _focusRingOffset + _focusRingStrokeWidth / 2;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _focusRingStrokeWidth
      ..isAntiAlias = true;
    canvas.drawCircle(center, ringRadius, paint);
  }

  @override
  bool shouldRepaint(covariant _SeedSliderThumbFocusRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class _SeedSliderArrowPainter extends CustomPainter {
  const _SeedSliderArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    const double tipRadius = _arrowTipRadius;
    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(width, 0)
      ..lineTo(width / 2 + tipRadius, height - tipRadius)
      ..quadraticBezierTo(
        width / 2,
        height,
        width / 2 - tipRadius,
        height - tipRadius,
      )
      ..close();
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SeedSliderArrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

int _decimalPlaces(double value) {
  final List<String> parts = value.toString().split('.');
  if (parts.length < 2) {
    return 0;
  }
  return parts[1].length;
}

double _roundValue(double value, int decimals) {
  final double factor = math.pow(10, decimals).toDouble();
  return (value * factor).round() / factor;
}

String _formatValue(double value) {
  if (value == 0) {
    return '0';
  }
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  final int places = math.min(6, _decimalPlaces(value));
  String text = value.toStringAsFixed(places);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  if (text.endsWith('.')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}
