import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';

class SeedPressSurface extends StatefulWidget {
  const SeedPressSurface({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.scaleOnPress = true,
    this.pressedScale,
    this.backgroundColor,
    this.pressedBackgroundColor,
    this.borderRadius,
    this.border,
    this.padding,
    this.minWidth,
    this.minHeight,
    this.semanticLabel,
    this.isButton = false,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
    this.cursor,
    this.onPressStateChanged,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final bool scaleOnPress;
  final double? pressedScale;
  final Color? backgroundColor;
  final Color? pressedBackgroundColor;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;
  final double? minWidth;
  final double? minHeight;
  final String? semanticLabel;
  final bool isButton;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;
  final MouseCursor? cursor;
  final ValueChanged<bool>? onPressStateChanged;

  @override
  State<SeedPressSurface> createState() => _SeedPressSurfaceState();
}

class _SeedPressSurfaceState extends State<SeedPressSurface> {
  bool _pressed = false;
  bool _focused = false;
  double _targetScale = 1;
  int? _activePointer;

  bool get _interactive =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void didUpdateWidget(covariant SeedPressSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive && _pressed) {
      _pressed = false;
      _targetScale = 1;
      _activePointer = null;
    }
  }

  void _startPress() {
    double scale = 1;
    if (widget.scaleOnPress && !MediaQuery.disableAnimationsOf(context)) {
      if (widget.pressedScale != null) {
        scale = widget.pressedScale!;
      } else {
        final RenderObject? renderObject = context.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          scale = SeedMotion.scaleForSize(renderObject.size);
        } else {
          scale = SeedMotion.pressScale;
        }
      }
    }
    final bool wasPressed = _pressed;
    setState(() {
      _pressed = true;
      _targetScale = scale;
    });
    if (!wasPressed) {
      widget.onPressStateChanged?.call(true);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!_interactive || _activePointer != null) {
      return;
    }
    if ((event.buttons & kPrimaryButton) == 0) {
      return;
    }
    _activePointer = event.pointer;
    _startPress();
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    _activePointer = null;
    _release();
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    _activePointer = null;
    _release();
  }

  void _release() {
    if (!_pressed) {
      return;
    }
    setState(() {
      _pressed = false;
      _targetScale = 1;
    });
    widget.onPressStateChanged?.call(false);
  }

  void _handleTap() {
    SeedHaptics.tap();
    widget.onTap?.call();
  }

  void _handleLongPress() {
    _release();
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool interactive = _interactive;
    final bool pressed = interactive && _pressed;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color? background = pressed
        ? (widget.pressedBackgroundColor ?? widget.backgroundColor)
        : widget.backgroundColor;
    final bool needsDecoration =
        background != null || widget.clipBehavior != Clip.none;
    final BoxDecoration? decoration = needsDecoration
        ? BoxDecoration(
            color: background,
            borderRadius: widget.borderRadius,
          )
        : null;
    final double scaleTarget =
        pressed && widget.scaleOnPress && !reduceMotion ? _targetScale : 1;

    final Widget surface = AnimatedContainer(
      duration: SeedMotion.colorTransition,
      curve: SeedMotion.easing,
      clipBehavior: widget.clipBehavior,
      constraints: BoxConstraints(
        minWidth: widget.minWidth ?? 0,
        minHeight: widget.minHeight ?? 0,
      ),
      decoration: decoration,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _handlePointerDown,
        onPointerUp: _handlePointerUp,
        onPointerCancel: _handlePointerCancel,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            onTap: interactive ? _handleTap : null,
            onLongPress: interactive && widget.onLongPress != null
                ? _handleLongPress
                : null,
            onTapUp: interactive ? (_) => _release() : null,
            onTapCancel: interactive ? _release : null,
            onFocusChange: (bool focused) {
              if (_focused != focused) {
                setState(() => _focused = focused);
              }
            },
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            overlayColor:
                const WidgetStatePropertyAll<Color>(Colors.transparent),
            mouseCursor: widget.cursor ??
                (interactive
                    ? SystemMouseCursors.click
                    : SystemMouseCursors.basic),
            borderRadius: widget.borderRadius,
            child: Padding(
              padding: widget.padding ?? EdgeInsets.zero,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    final Widget borderedSurface = widget.border == null
        ? surface
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: widget.border,
              borderRadius: widget.borderRadius,
            ),
            child: surface,
          );
    final Widget focusableSurface = CustomPaint(
      foregroundPainter: _focused && interactive
          ? _SeedFocusRingPainter(
              color: SeedColors.of(context).strokeFocusRing,
              borderRadius: widget.borderRadius,
            )
          : null,
      child: borderedSurface,
    );

    final Widget animated = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: scaleTarget),
      duration: pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: focusableSurface,
    );

    return Semantics(
      button: widget.isButton,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      child: animated,
    );
  }
}

class _SeedFocusRingPainter extends CustomPainter {
  const _SeedFocusRingPainter({
    required this.color,
    this.borderRadius,
  });

  final Color color;
  final BorderRadius? borderRadius;

  static const double strokeWidth = 2;
  static const double offset = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTRB(
      -offset,
      -offset,
      size.width + offset,
      size.height + offset,
    );
    final BorderRadius base = borderRadius ?? BorderRadius.zero;
    final BorderRadius ringRadius = BorderRadius.only(
      topLeft: Radius.circular(base.topLeft.x + offset),
      topRight: Radius.circular(base.topRight.x + offset),
      bottomLeft: Radius.circular(base.bottomLeft.x + offset),
      bottomRight: Radius.circular(base.bottomRight.x + offset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(ringRadius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(covariant _SeedFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
