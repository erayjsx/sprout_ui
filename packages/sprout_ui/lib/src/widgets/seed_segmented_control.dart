import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX6 = 24;
const double _segmentMinWidth = 86;
const double _segmentMinHeight = 34;
const double _indicatorStrokeWidth = 1;
const double _focusRingStrokeWidth = 2;
const double _focusRingOffset = 2;
const double _notificationDotSize = 6;
const double _notificationDotGap = 2;

@immutable
class SeedSegmentedControlItem {
  const SeedSegmentedControlItem({
    required this.value,
    this.label,
    this.child,
    this.disabled = false,
    this.notification = false,
    this.semanticLabel,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null || child != null,
          'SeedSegmentedControlItem requires a label or child.',
        );

  final String value;
  final String? label;
  final Widget? child;
  final bool disabled;
  final bool notification;
  final String? semanticLabel;
}

class SeedSegmentedControl extends StatefulWidget {
  const SeedSegmentedControl({
    super.key,
    required this.items,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.disabled = false,
    this.semanticLabel,
    this.autofocus = false,
  });

  final List<SeedSegmentedControlItem> items;
  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final bool disabled;
  final String? semanticLabel;
  final bool autofocus;

  @override
  State<SeedSegmentedControl> createState() => _SeedSegmentedControlState();
}

class _SeedSegmentedControlState extends State<SeedSegmentedControl> {
  late String? _uncontrolledValue;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
    _focusNodes = List<FocusNode>.generate(
      widget.items.length,
      (_) => FocusNode(),
    );
  }

  @override
  void didUpdateWidget(covariant SeedSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      if (widget.items.length > _focusNodes.length) {
        _focusNodes.addAll(
          List<FocusNode>.generate(
            widget.items.length - _focusNodes.length,
            (_) => FocusNode(),
          ),
        );
      } else {
        for (int index = widget.items.length;
            index < _focusNodes.length;
            index++) {
          _focusNodes[index].dispose();
        }
        _focusNodes.removeRange(widget.items.length, _focusNodes.length);
      }
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String? get _resolvedValue => widget.value ?? _uncontrolledValue;

  void _selectAt(int index) {
    if (widget.disabled) {
      return;
    }
    final SeedSegmentedControlItem item = widget.items[index];
    if (item.disabled) {
      return;
    }
    SeedHaptics.selection();
    if (_resolvedValue == item.value) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _uncontrolledValue = item.value;
      });
    }
    widget.onValueChange?.call(item.value);
  }

  void _moveFocus(int fromIndex, int delta) {
    if (widget.disabled) {
      return;
    }
    final int count = widget.items.length;
    int index = fromIndex;
    for (int step = 0; step < count; step++) {
      index = (index + delta) % count;
      if (index == fromIndex && step > 0) {
        return;
      }
      final SeedSegmentedControlItem item = widget.items[index];
      if (item.disabled) {
        continue;
      }
      _focusNodes[index].requestFocus();
      _selectAt(index);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.items.isNotEmpty, 'SeedSegmentedControl requires items.');
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final TextStyle labelStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.bold,
    );
    final String? selectedValue = _resolvedValue;
    final int selectedIndex = widget.items.indexWhere(
      (SeedSegmentedControlItem item) => item.value == selectedValue,
    );
    final SeedSegmentedControlItem? selectedItem =
        selectedIndex >= 0 ? widget.items[selectedIndex] : null;
    final bool selectedDisabled =
        selectedItem != null && (widget.disabled || selectedItem.disabled);
    final Color indicatorColor =
        selectedDisabled ? colors.bgDisabled : colors.palette.gray00;

    double maxSegmentWidth = _segmentMinWidth;
    for (final SeedSegmentedControlItem item in widget.items) {
      final String? label = item.label;
      if (label == null) {
        continue;
      }
      final TextPainter painter = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final double requiredWidth = painter.width + _dimensionX6 * 2;
      if (requiredWidth > maxSegmentWidth) {
        maxSegmentWidth = requiredWidth;
      }
    }
    final double contentMinWidth =
        maxSegmentWidth * widget.items.length + _dimensionX1 * 2;

    int autofocusIndex = -1;
    if (widget.autofocus) {
      if (selectedIndex >= 0 &&
          !widget.disabled &&
          !widget.items[selectedIndex].disabled) {
        autofocusIndex = selectedIndex;
      } else {
        for (int index = 0; index < widget.items.length; index++) {
          final SeedSegmentedControlItem item = widget.items[index];
          if (!widget.disabled && !item.disabled) {
            autofocusIndex = index;
            break;
          }
        }
      }
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      enabled: !widget.disabled,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double desiredWidth =
              math.max(contentMinWidth, constraints.minWidth);
          final double width = constraints.hasBoundedWidth
              ? math.min(constraints.maxWidth, desiredWidth)
              : contentMinWidth;
          final double innerWidth = math.max(0, width - _dimensionX1 * 2);
          final double segmentWidth = innerWidth / widget.items.length;
          final BorderRadius borderRadius = BorderRadius.circular(radii.full);

          final Widget row = IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int index = 0; index < widget.items.length; index++)
                  Expanded(
                    child: _SeedSegmentedControlSegment(
                      key: ValueKey<int>(index),
                      item: widget.items[index],
                      selected: index == selectedIndex,
                      disabled: widget.disabled || widget.items[index].disabled,
                      focusNode: _focusNodes[index],
                      autofocus: index == autofocusIndex,
                      labelStyle: labelStyle,
                      onSelect: () => _selectAt(index),
                      onMove: (int delta) => _moveFocus(index, delta),
                    ),
                  ),
              ],
            ),
          );

          final Widget stack = Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              if (selectedIndex >= 0)
                AnimatedPositioned(
                  duration: reduceMotion ? Duration.zero : SeedMotion.d4,
                  curve: SeedMotion.easing,
                  left: selectedIndex * segmentWidth,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      key: const ValueKey<String>(
                        'seed_segmented_control_indicator',
                      ),
                      duration: reduceMotion
                          ? Duration.zero
                          : SeedMotion.colorTransition,
                      curve: SeedMotion.easing,
                      decoration: BoxDecoration(
                        color: indicatorColor,
                        borderRadius: borderRadius,
                        border: Border.all(
                          color: colors.strokeNeutralMuted,
                          width: _indicatorStrokeWidth,
                        ),
                      ),
                    ),
                  ),
                ),
              row,
            ],
          );

          return SizedBox(
            width: width,
            child: Container(
              padding: const EdgeInsets.all(_dimensionX1),
              decoration: BoxDecoration(
                color: colors.bgNeutralWeakAlpha,
                borderRadius: borderRadius,
              ),
              child: stack,
            ),
          );
        },
      ),
    );
  }
}

class _SegmentMoveIntent extends Intent {
  const _SegmentMoveIntent(this.delta);

  final int delta;
}

class _SeedSegmentedControlSegment extends StatefulWidget {
  const _SeedSegmentedControlSegment({
    super.key,
    required this.item,
    required this.selected,
    required this.disabled,
    required this.focusNode,
    required this.autofocus,
    required this.labelStyle,
    required this.onSelect,
    required this.onMove,
  });

  final SeedSegmentedControlItem item;
  final bool selected;
  final bool disabled;
  final FocusNode focusNode;
  final bool autofocus;
  final TextStyle labelStyle;
  final VoidCallback onSelect;
  final ValueChanged<int> onMove;

  @override
  State<_SeedSegmentedControlSegment> createState() =>
      _SeedSegmentedControlSegmentState();
}

class _SeedSegmentedControlSegmentState
    extends State<_SeedSegmentedControlSegment> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _focusVisible = false;

  bool get _interactive => !widget.disabled;

  @override
  void didUpdateWidget(covariant _SeedSegmentedControlSegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && !oldWidget.disabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  void _setPressed(bool value) {
    if (!_interactive || _pressed == value) {
      return;
    }
    setState(() {
      _pressed = value;
    });
  }

  void _setHovered(bool value) {
    if (!_interactive || _hovered == value) {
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
      if (!value) {
        _focusVisible = false;
      }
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

  void _handleTap() {
    if (!_interactive) {
      return;
    }
    widget.onSelect();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool active = _interactive && (_pressed || _hovered);
    final Color? activeBackground = active
        ? (widget.selected
            ? colors.palette.gray100
            : colors.bgNeutralWeakPressed)
        : null;
    final BoxBorder? activeBorder = active
        ? Border.all(
            color: colors.strokeNeutralMuted,
            width: _indicatorStrokeWidth,
          )
        : null;
    final Color labelColor = widget.disabled
        ? colors.fgDisabled
        : (widget.selected ? colors.fgNeutral : colors.fgNeutralSubtle);
    final TextStyle style = widget.labelStyle.copyWith(color: labelColor);
    final Widget labelContent = widget.item.label != null
        ? Text(widget.item.label!)
        : widget.item.child!;
    final Widget animatedLabel = AnimatedDefaultTextStyle(
      duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
      curve: SeedMotion.easing,
      style: style,
      textAlign: TextAlign.center,
      child: labelContent,
    );
    final Widget content = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        animatedLabel,
        if (widget.item.notification)
          Positioned(
            right: -(_notificationDotSize + _notificationDotGap),
            top: 0,
            child: ExcludeSemantics(
              child: Container(
                width: _notificationDotSize,
                height: _notificationDotSize,
                decoration: BoxDecoration(
                  color: colors.bgBrandSolid,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
      ],
    );
    final bool scalePressed = _interactive && _pressed && !reduceMotion;
    final Widget scaledContent = AnimatedScale(
      scale: scalePressed ? SeedMotion.pressScale : 1,
      duration: scalePressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: scalePressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      child: content,
    );
    final BorderRadius borderRadius = BorderRadius.circular(radii.full);
    final Widget surface = AnimatedContainer(
      key: ValueKey<String>(
        'seed_segmented_control_segment_${widget.item.value}',
      ),
      duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
      curve: SeedMotion.easing,
      constraints: const BoxConstraints(minHeight: _segmentMinHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: _dimensionX6,
        vertical: _dimensionX1_5,
      ),
      decoration: BoxDecoration(
        color: activeBackground ?? Colors.transparent,
        borderRadius: borderRadius,
      ),
      foregroundDecoration: activeBorder == null
          ? null
          : BoxDecoration(
              borderRadius: borderRadius,
              border: activeBorder,
            ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(fit: FlexFit.loose, child: scaledContent),
        ],
      ),
    );
    final Widget focusableSurface = CustomPaint(
      foregroundPainter: _focusVisible && _interactive
          ? _SegmentFocusRingPainter(
              color: colors.strokeFocusRing,
              borderRadius: borderRadius,
            )
          : null,
      child: surface,
    );
    final Widget gestureTarget = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: _interactive ? (TapDownDetails _) => _setPressed(true) : null,
      onTapUp: _interactive ? (TapUpDetails _) => _setPressed(false) : null,
      onTapCancel: _interactive ? () => _setPressed(false) : null,
      onTap: _interactive ? _handleTap : null,
      child: focusableSurface,
    );
    final Widget focusable = FocusableActionDetector(
      enabled: _interactive,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus && _interactive,
      includeFocusSemantics: false,
      onFocusChange: _setFocused,
      onShowFocusHighlight: _setFocusVisible,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _SegmentMoveIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowRight): _SegmentMoveIntent(1),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent intent) {
            _handleTap();
            return null;
          },
        ),
        _SegmentMoveIntent: CallbackAction<_SegmentMoveIntent>(
          onInvoke: (_SegmentMoveIntent intent) {
            widget.onMove(intent.delta);
            return null;
          },
        ),
      },
      child: gestureTarget,
    );
    final Widget hoverable = MouseRegion(
      cursor: _interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      onEnter: _interactive ? (_) => _setHovered(true) : null,
      onExit: _interactive ? (_) => _setHovered(false) : null,
      child: focusable,
    );
    return Semantics(
      container: true,
      checked: widget.selected,
      inMutuallyExclusiveGroup: true,
      enabled: _interactive,
      focusable: _interactive,
      focused: _focused,
      label: widget.item.semanticLabel,
      excludeSemantics: widget.item.semanticLabel != null,
      onTap: _interactive ? _handleTap : null,
      child: hoverable,
    );
  }
}

class _SegmentFocusRingPainter extends CustomPainter {
  const _SegmentFocusRingPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTRB(
      -_focusRingOffset,
      -_focusRingOffset,
      size.width + _focusRingOffset,
      size.height + _focusRingOffset,
    );
    final BorderRadius ringRadius = BorderRadius.only(
      topLeft: Radius.circular(borderRadius.topLeft.x + _focusRingOffset),
      topRight: Radius.circular(borderRadius.topRight.x + _focusRingOffset),
      bottomLeft: Radius.circular(borderRadius.bottomLeft.x + _focusRingOffset),
      bottomRight:
          Radius.circular(borderRadius.bottomRight.x + _focusRingOffset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _focusRingStrokeWidth;
    canvas.drawRRect(ringRadius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(covariant _SegmentFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
