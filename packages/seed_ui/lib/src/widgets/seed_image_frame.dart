import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _dimensionX0_5 = 2;
const double _dimensionX1_5 = 6;
const double _dimensionX6 = 24;
const double _dimensionX10 = 40;
const double _imageFrameStrokeWidth = 1;
const double _imageFrameFloaterDefaultOffset = _dimensionX1_5;
const double _indicatorPaddingX = _dimensionX1_5;
const double _indicatorPaddingY = _dimensionX0_5;
const double _reactionButtonVisibleSize = _dimensionX6;
const double _reactionButtonTargetSize = _dimensionX10;
const double _reactionButtonDisabledOpacity = 0.5;
const Color _heartSelectedStartColor = Color(0xFFFF9A56);
const Color _heartSelectedEndColor = Color(0xFFFF6600);
const Color _heartShadowColor = Color(0x26000000);
const String _heartFillPath =
    'M15.5452 10C11.7873 10 9.25 12.9484 9.25 16.6267C9.25 19.8754 11.1219 22.0952 13.1877 23.969C13.7807 24.5069 14.4438 25.0617 15.095 25.6066C15.5434 25.9817 15.9862 26.3522 16.3967 26.7093C17.4501 27.6257 18.4191 28.557 19.1995 29.5994C19.3886 29.8518 19.6856 30.0003 20.001 30C20.3163 29.9997 20.6131 29.8507 20.8016 29.5979C21.5785 28.5562 22.5453 27.6253 23.598 26.7091C24.0105 26.35 24.4568 25.9766 24.9089 25.5984C25.5573 25.0559 26.2176 24.5035 26.807 23.9693C28.8739 22.096 30.75 19.8761 30.75 16.6267C30.75 12.9484 28.2127 10 24.4548 10C22.6365 10 21.1002 11.0545 20 12.4906C18.8998 11.0545 17.3635 10 15.5452 10Z';
const String _heartOutlinePath =
    'M15.5452 12C13.0342 12 11.25 13.905 11.25 16.6267C11.25 18.9912 12.5659 20.7048 14.5314 22.4876C15.1157 23.0176 15.7038 23.5087 16.3148 24.019C16.7646 24.3946 17.2269 24.7807 17.7093 25.2003C18.4947 25.8835 19.2814 26.6141 19.9988 27.4215C20.7144 26.614 21.5001 25.8836 22.2849 25.2005C22.7714 24.7771 23.2368 24.3885 23.6895 24.0105C24.2967 23.5035 24.8813 23.0154 25.4639 22.4874C27.4317 20.704 28.75 18.9906 28.75 16.6267C28.75 13.905 26.9658 12 24.4548 12C23.069 12 21.747 12.8325 20.8919 14.5189C20.7215 14.8549 20.3768 15.0667 20 15.0667C19.6233 15.0667 19.2785 14.8549 19.1081 14.5189C18.2531 12.8325 16.931 12 15.5452 12ZM9.25 16.6267C9.25 12.9484 11.7873 10 15.5452 10C17.3146 10 18.8683 10.8364 20 12.2306C21.1317 10.8364 22.6854 10 24.4548 10C28.2127 10 30.75 12.9484 30.75 16.6267C30.75 19.8761 28.8739 22.096 26.807 23.9693C26.2176 24.5035 25.5573 25.0559 24.9089 25.5984C24.4568 25.9766 24.0105 26.35 23.598 26.7091C22.5453 27.6253 21.5785 28.5562 20.8016 29.5979C20.6131 29.8507 20.3163 29.9997 20.001 30C19.6856 30.0003 19.3886 29.8518 19.1995 29.5994C18.4191 28.557 17.4501 27.6257 16.3967 26.7093C15.9862 26.3522 15.5434 25.9817 15.095 25.6066C14.4438 25.0617 13.7807 24.5069 13.1877 23.969C11.1219 22.0952 9.25 19.8754 9.25 16.6267Z';

enum SeedImageFrameFloaterPlacement {
  topStart,
  topCenter,
  topEnd,
  middleStart,
  middleCenter,
  middleEnd,
  bottomStart,
  bottomCenter,
  bottomEnd,
}

enum _SeedImageFrameLoadState { init, loading, loaded, failed }

class SeedImageFrame extends StatefulWidget {
  const SeedImageFrame({
    super.key,
    this.imageProvider,
    this.image,
    this.child,
    this.fallback,
    this.overlays = const <Widget>[],
    this.ratio = 4 / 3,
    this.borderRadius,
    this.stroke = false,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
    this.loadingBuilder,
    this.errorBuilder,
    this.onLoad,
    this.onError,
  })  : assert(
          imageProvider == null || image == null,
          'Provide either imageProvider or image, not both.',
        ),
        assert(
          child == null || (imageProvider == null && image == null),
          'Provide either a custom child or image content, not both.',
        ),
        assert(ratio > 0, 'ratio must be greater than zero.');

  final ImageProvider? imageProvider;
  final Widget? image;
  final Widget? child;
  final Widget? fallback;
  final List<Widget> overlays;
  final double ratio;
  final double? borderRadius;
  final bool stroke;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final WidgetBuilder? loadingBuilder;
  final Widget Function(
      BuildContext context, Object error, StackTrace? stackTrace)? errorBuilder;
  final VoidCallback? onLoad;
  final void Function(Object error, StackTrace? stackTrace)? onError;

  @override
  State<SeedImageFrame> createState() => _SeedImageFrameState();
}

class _SeedImageFrameState extends State<SeedImageFrame> {
  _SeedImageFrameLoadState _loadState = _SeedImageFrameLoadState.init;
  bool _errorReported = false;

  bool get _hasCustomContent => widget.child != null || widget.image != null;

  @override
  void didUpdateWidget(covariant SeedImageFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageProvider != widget.imageProvider) {
      _loadState = _SeedImageFrameLoadState.init;
      _errorReported = false;
    }
  }

  void _scheduleLoadState(_SeedImageFrameLoadState next) {
    if (_loadState == next) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loadState == next) {
        return;
      }
      setState(() {
        _loadState = next;
      });
      if (next == _SeedImageFrameLoadState.loaded) {
        widget.onLoad?.call();
      }
    });
  }

  void _reportError(Object error, StackTrace? stackTrace) {
    if (_errorReported) {
      return;
    }
    _errorReported = true;
    widget.onError?.call(error, stackTrace);
  }

  Widget _buildContent() {
    if (widget.child != null) {
      return widget.child!;
    }
    if (widget.image != null) {
      return widget.image!;
    }
    final ImageProvider? provider = widget.imageProvider;
    if (provider == null) {
      return const SizedBox.shrink();
    }
    return Image(
      image: provider,
      fit: widget.fit,
      width: double.infinity,
      height: double.infinity,
      excludeFromSemantics: true,
      frameBuilder: (
        BuildContext context,
        Widget child,
        int? frame,
        bool wasSynchronouslyLoaded,
      ) {
        if (wasSynchronouslyLoaded || frame != null) {
          _scheduleLoadState(_SeedImageFrameLoadState.loaded);
          return child;
        }
        _scheduleLoadState(_SeedImageFrameLoadState.loading);
        return widget.loadingBuilder?.call(context) ?? const SizedBox.shrink();
      },
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        _scheduleLoadState(_SeedImageFrameLoadState.failed);
        _reportError(error, stackTrace);
        return widget.errorBuilder?.call(context, error, stackTrace) ??
            const SizedBox.shrink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double resolvedRadius = widget.borderRadius ?? radii.r2;
    final BorderRadius borderRadius = BorderRadius.circular(resolvedRadius);
    final bool showFallback =
        !_hasCustomContent && _loadState != _SeedImageFrameLoadState.loaded;
    final bool showContent = _hasCustomContent ||
        widget.imageProvider != null &&
            (_loadState != _SeedImageFrameLoadState.failed ||
                widget.errorBuilder != null);

    final Widget content = _buildContent();
    final Widget contentLayer =
        showContent ? Positioned.fill(child: content) : const SizedBox.shrink();
    final Widget fallbackLayer = showFallback && widget.fallback != null
        ? Positioned.fill(child: widget.fallback!)
        : const SizedBox.shrink();
    final Widget strokeLayer = widget.stroke
        ? Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: colors.strokeNeutralSubtle,
                    width: _imageFrameStrokeWidth,
                  ),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    final Widget frame = ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          fallbackLayer,
          contentLayer,
          ...widget.overlays,
          strokeLayer,
        ],
      ),
    );

    final Widget ratioFrame;
    if (widget.width != null || widget.height != null) {
      final double width = widget.width ?? widget.height! * widget.ratio;
      final double height = widget.height ?? widget.width! / widget.ratio;
      ratioFrame = SizedBox(width: width, height: height, child: frame);
    } else {
      ratioFrame = AspectRatio(
        aspectRatio: widget.ratio,
        child: frame,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      image: widget.semanticLabel != null ? true : null,
      label: widget.semanticLabel,
      child: ratioFrame,
    );
  }
}

class SeedImageFrameFloater extends StatelessWidget {
  const SeedImageFrameFloater({
    super.key,
    required this.placement,
    required this.child,
    this.offsetX = _imageFrameFloaterDefaultOffset,
    this.offsetY = _imageFrameFloaterDefaultOffset,
  });

  final SeedImageFrameFloaterPlacement placement;
  final Widget child;
  final double offsetX;
  final double offsetY;

  static const double defaultOffset = _imageFrameFloaterDefaultOffset;

  Alignment _alignment() {
    switch (placement) {
      case SeedImageFrameFloaterPlacement.topStart:
        return Alignment.topLeft;
      case SeedImageFrameFloaterPlacement.topCenter:
        return Alignment.topCenter;
      case SeedImageFrameFloaterPlacement.topEnd:
        return Alignment.topRight;
      case SeedImageFrameFloaterPlacement.middleStart:
        return Alignment.centerLeft;
      case SeedImageFrameFloaterPlacement.middleCenter:
        return Alignment.center;
      case SeedImageFrameFloaterPlacement.middleEnd:
        return Alignment.centerRight;
      case SeedImageFrameFloaterPlacement.bottomStart:
        return Alignment.bottomLeft;
      case SeedImageFrameFloaterPlacement.bottomCenter:
        return Alignment.bottomCenter;
      case SeedImageFrameFloaterPlacement.bottomEnd:
        return Alignment.bottomRight;
    }
  }

  Offset _translation() {
    final double horizontal =
        placement == SeedImageFrameFloaterPlacement.topEnd ||
                placement == SeedImageFrameFloaterPlacement.middleEnd ||
                placement == SeedImageFrameFloaterPlacement.bottomEnd
            ? -offsetX
            : offsetX;
    final double vertical =
        placement == SeedImageFrameFloaterPlacement.bottomStart ||
                placement == SeedImageFrameFloaterPlacement.bottomCenter ||
                placement == SeedImageFrameFloaterPlacement.bottomEnd
            ? -offsetY
            : offsetY;
    return Offset(horizontal, vertical);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Align(
        alignment: _alignment(),
        child: Transform.translate(
          offset: _translation(),
          child: child,
        ),
      ),
    );
  }
}

class SeedImageFrameIndicator extends StatelessWidget {
  const SeedImageFrameIndicator({
    super.key,
    this.label,
    this.child,
    this.semanticLabel,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null || child != null,
          'SeedImageFrameIndicator requires a label or child.',
        );

  final String? label;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final TextStyle textStyle = SeedTypography.fromScale(
      1,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.palette.staticWhite);
    final Widget labelWidget = label != null
        ? Text(
            label!,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          )
        : DefaultTextStyle(
            style: textStyle,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            child: child!,
          );
    final Widget indicator = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.palette.staticBlackAlpha800,
        borderRadius: BorderRadius.circular(radii.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _indicatorPaddingX,
          vertical: _indicatorPaddingY,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[labelWidget],
        ),
      ),
    );
    if (semanticLabel == null) {
      return indicator;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: indicator,
    );
  }
}

class SeedImageFrameReactionButton extends StatefulWidget {
  const SeedImageFrameReactionButton({
    super.key,
    this.pressed,
    this.defaultPressed = false,
    this.onPressedChange,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final bool? pressed;
  final bool defaultPressed;
  final ValueChanged<bool>? onPressedChange;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  static const double visibleSize = _reactionButtonVisibleSize;
  static const double targetSize = _reactionButtonTargetSize;

  @override
  State<SeedImageFrameReactionButton> createState() =>
      _SeedImageFrameReactionButtonState();
}

class _SeedImageFrameReactionButtonState
    extends State<SeedImageFrameReactionButton> {
  late bool _uncontrolledPressed;

  bool get _isPressed => widget.pressed ?? _uncontrolledPressed;

  @override
  void initState() {
    super.initState();
    _uncontrolledPressed = widget.defaultPressed;
  }

  @override
  void didUpdateWidget(covariant SeedImageFrameReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pressed != widget.pressed && widget.pressed != null) {
      _uncontrolledPressed = widget.pressed!;
    }
  }

  void _toggle() {
    if (!widget.enabled) {
      return;
    }
    final bool next = !_isPressed;
    if (widget.pressed == null) {
      setState(() {
        _uncontrolledPressed = next;
      });
    }
    widget.onPressedChange?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool selected = _isPressed;
    final Widget heart = SizedBox(
      key: const ValueKey<String>('seed_image_frame_reaction_heart'),
      width: SeedImageFrameReactionButton.visibleSize,
      height: SeedImageFrameReactionButton.visibleSize,
      child: CustomPaint(
        painter: _SeedReactionHeartPainter(
          selected: selected,
          lineColor: colors.palette.staticWhite,
          fillColor: colors.palette.staticBlackAlpha600,
          shadowColor: _heartShadowColor,
        ),
      ),
    );

    final Widget button = SeedPressSurface(
      onTap: widget.enabled ? _toggle : null,
      enabled: widget.enabled,
      pressedScale: SeedMotion.scaleForDimensions(
        width: SeedImageFrameReactionButton.visibleSize,
        height: SeedImageFrameReactionButton.visibleSize,
      ),
      borderRadius: BorderRadius.circular(radii.r1),
      minWidth: SeedImageFrameReactionButton.targetSize,
      minHeight: SeedImageFrameReactionButton.targetSize,
      padding: EdgeInsets.zero,
      semanticLabel: widget.semanticLabel,
      isButton: true,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      cursor: widget.enabled ? null : SystemMouseCursors.basic,
      child: SizedBox(
        width: SeedImageFrameReactionButton.targetSize,
        height: SeedImageFrameReactionButton.targetSize,
        child: Center(child: heart),
      ),
    );

    return Semantics(
      container: true,
      toggled: selected,
      enabled: widget.enabled,
      child: widget.enabled
          ? button
          : Opacity(
              opacity: _reactionButtonDisabledOpacity,
              child: button,
            ),
    );
  }
}

class _SeedReactionHeartPainter extends CustomPainter {
  const _SeedReactionHeartPainter({
    required this.selected,
    required this.lineColor,
    required this.fillColor,
    required this.shadowColor,
  });

  final bool selected;
  final Color lineColor;
  final Color fillColor;
  final Color shadowColor;

  static const double _viewBoxLeft = 8;
  static const double _viewBoxTop = 9;
  static const double _viewBoxSize = 24;
  static const double _heartGradientStartX = 7;
  static const double _heartGradientStartY = 8.5;
  static const double _heartGradientEndX = 26.0974;
  static const double _heartGradientEndY = 10.5391;
  static const double _shadowOffsetY = 2;
  static const double _shadowSigma = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / _viewBoxSize;
    final Path fillPath = _parseSvgPath(
      _heartFillPath,
      scale,
    );
    final Path outlinePath = _parseSvgPath(
      _heartOutlinePath,
      scale,
    )..fillType = PathFillType.evenOdd;
    if (selected) {
      canvas.save();
      canvas.translate(0, _shadowOffsetY * scale);
      canvas.drawPath(
        fillPath,
        Paint()
          ..color = shadowColor
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            _shadowSigma,
          ),
      );
      canvas.restore();
      final Paint fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment(
            (((_heartGradientStartX - _viewBoxLeft) / _viewBoxSize) * 2) - 1,
            (((_heartGradientStartY - _viewBoxTop) / _viewBoxSize) * 2) - 1,
          ),
          end: Alignment(
            (((_heartGradientEndX - _viewBoxLeft) / _viewBoxSize) * 2) - 1,
            (((_heartGradientEndY - _viewBoxTop) / _viewBoxSize) * 2) - 1,
          ),
          colors: const <Color>[
            _heartSelectedStartColor,
            _heartSelectedEndColor,
          ],
        ).createShader(Offset.zero & size);
      canvas.drawPath(fillPath, fillPaint);
      return;
    }
    canvas.save();
    canvas.translate(0, _shadowOffsetY * scale);
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _shadowSigma),
    );
    canvas.restore();
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      outlinePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill,
    );
  }

  Path _parseSvgPath(String source, double scale) {
    final RegExp tokenPattern = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)');
    final List<String> tokens = tokenPattern
        .allMatches(source)
        .map((RegExpMatch match) => match.group(0)!)
        .toList();
    final Path path = Path();
    int index = 0;
    String? command;
    double currentX = 0;
    double currentY = 0;
    double startX = 0;
    double startY = 0;
    double nextNumber() {
      final double value = double.parse(tokens[index]);
      index++;
      return value;
    }

    double mapX(double value) => (value - _viewBoxLeft) * scale;
    double mapY(double value) => (value - _viewBoxTop) * scale;

    while (index < tokens.length) {
      final String token = tokens[index];
      if (token.length == 1 &&
          token.codeUnitAt(0) >= 65 &&
          token.codeUnitAt(0) <= 122) {
        command = token;
        index++;
        if (command == 'Z' || command == 'z') {
          path.close();
          currentX = startX;
          currentY = startY;
          command = null;
          continue;
        }
      }
      switch (command) {
        case 'M':
          currentX = nextNumber();
          currentY = nextNumber();
          startX = currentX;
          startY = currentY;
          path.moveTo(mapX(currentX), mapY(currentY));
          command = 'L';
        case 'L':
          currentX = nextNumber();
          currentY = nextNumber();
          path.lineTo(mapX(currentX), mapY(currentY));
        case 'C':
          final double control1X = nextNumber();
          final double control1Y = nextNumber();
          final double control2X = nextNumber();
          final double control2Y = nextNumber();
          currentX = nextNumber();
          currentY = nextNumber();
          path.cubicTo(
            mapX(control1X),
            mapY(control1Y),
            mapX(control2X),
            mapY(control2Y),
            mapX(currentX),
            mapY(currentY),
          );
        default:
          index++;
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _SeedReactionHeartPainter oldDelegate) {
    return oldDelegate.selected != selected ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
