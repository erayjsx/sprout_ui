import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedSnackbarVariant { defaultVariant, positive, critical }

enum SeedSnackbarStrategy { immediate, queued }

const double _regionPadding = 8;
const double _rootMaxWidth = 464;
const double _rootMinHeight = 44;
const double _rootPaddingX = 10;
const double _contentPaddingX = 6;
const double _contentGap = 10;
const double _prefixIconSize = 24;
const double _prefixPaddingRight = 2;
const double _actionTargetPaddingX = 8;
const double _actionTargetMinHeight = 44;
const double _actionVisualGap = _contentGap - _actionTargetPaddingX;
const double _enterScaleFrom = 0.8;
const double _focusRingWidth = 2;
const double _focusRingOffset = 2;
const double _hiddenCloseSize = 1;
const String _defaultCloseLabel = '닫기';
const Duration _defaultTimeout = Duration(milliseconds: 4000);
const Duration _defaultRemoveDelay = Duration(milliseconds: 200);

class SeedSnackbarController {
  Object? _owner;
  VoidCallback? _callback;

  bool get isAttached => _callback != null;

  void dismiss() {
    _callback?.call();
  }

  void _attach(Object owner, VoidCallback callback) {
    _owner = owner;
    _callback = callback;
  }

  void _detach(Object owner) {
    if (identical(_owner, owner)) {
      _owner = null;
      _callback = null;
    }
  }
}

class SeedSnackbar extends StatefulWidget {
  const SeedSnackbar({
    super.key,
    required this.message,
    this.variant = SeedSnackbarVariant.defaultVariant,
    this.prefixIcon,
    this.actionLabel,
    this.onAction,
    this.timeout = _defaultTimeout,
    this.removeDelay = _defaultRemoveDelay,
    this.pauseOnInteraction = true,
    this.closeButtonLabel = _defaultCloseLabel,
    this.semanticLabel,
    this.onClose,
    this.controller,
  });

  final String message;
  final SeedSnackbarVariant variant;
  final Widget? prefixIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration? timeout;
  final Duration removeDelay;
  final bool pauseOnInteraction;
  final String closeButtonLabel;
  final String? semanticLabel;
  final VoidCallback? onClose;
  final SeedSnackbarController? controller;

  @override
  State<SeedSnackbar> createState() => _SeedSnackbarState();
}

class _SeedSnackbarState extends State<SeedSnackbar>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final CurvedAnimation _curvedAnimation;
  late final AnimationController _timeoutController;
  late final FocusNode _rootFocusNode;
  late final FocusNode _actionFocusNode;
  Timer? _removeTimer;
  bool _started = false;
  bool _dismissed = false;
  bool _closed = false;
  bool _hovering = false;
  bool _pointerDown = false;
  bool _rootFocused = false;
  bool _actionFocused = false;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      reverseDuration: SeedMotion.d2,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _enterController,
      curve: SeedMotion.enter,
      reverseCurve: SeedMotion.exit,
    );
    _timeoutController = AnimationController(
      vsync: this,
      duration: widget.timeout ?? Duration.zero,
    );
    _timeoutController.addStatusListener(_handleTimeoutStatus);
    _rootFocusNode = FocusNode()..addListener(_handleRootFocusChange);
    _actionFocusNode = FocusNode()..addListener(_handleActionFocusChange);
    widget.controller?._attach(this, _dismiss);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enterController.value = 1;
    } else {
      _enterController.forward();
    }
    if (widget.timeout != null) {
      _timeoutController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant SeedSnackbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this, _dismiss);
    }
    if (oldWidget.timeout != widget.timeout ||
        oldWidget.pauseOnInteraction != widget.pauseOnInteraction) {
      _timeoutController.stop();
      _timeoutController.duration = widget.timeout ?? Duration.zero;
      if (_started && !_dismissed && !_closed && widget.timeout != null) {
        final bool interacting =
            _hovering || _pointerDown || _rootFocused || _actionFocused;
        if (!(widget.pauseOnInteraction && interacting)) {
          _timeoutController.forward();
        }
      }
    }
  }

  void _handleTimeoutStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_dismissed) {
      _dismiss();
    }
  }

  void _handleRootFocusChange() {
    final bool focused = _rootFocusNode.hasFocus;
    if (_rootFocused != focused) {
      _rootFocused = focused;
      if (mounted && !_closed) {
        setState(() {});
      }
      _syncInteraction();
    }
  }

  void _handleActionFocusChange() {
    final bool focused = _actionFocusNode.hasFocus;
    if (_actionFocused != focused) {
      _actionFocused = focused;
      _syncInteraction();
    }
  }

  void _syncInteraction() {
    if (_dismissed || _closed) {
      return;
    }
    if (!widget.pauseOnInteraction) {
      return;
    }
    final bool interacting =
        _hovering || _pointerDown || _rootFocused || _actionFocused;
    if (interacting) {
      if (_timeoutController.isAnimating) {
        _timeoutController.stop(canceled: false);
      }
      return;
    }
    if (widget.timeout == null) {
      return;
    }
    if (!_timeoutController.isAnimating && _timeoutController.value < 1) {
      _timeoutController.forward();
    }
  }

  void _setHovering(bool value) {
    if (_hovering == value) {
      return;
    }
    _hovering = value;
    _syncInteraction();
  }

  void _setPointerDown(bool value) {
    if (_pointerDown == value) {
      return;
    }
    _pointerDown = value;
    _syncInteraction();
  }

  void _handleAction() {
    widget.onAction?.call();
    _dismiss();
  }

  void _dismiss() {
    if (_dismissed || _closed) {
      return;
    }
    _dismissed = true;
    _timeoutController.stop();
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _enterController.value = 0;
    } else {
      _enterController.reverse();
    }
    _removeTimer?.cancel();
    _removeTimer = Timer(widget.removeDelay, _finishClose);
  }

  void _finishClose() {
    _removeTimer?.cancel();
    _removeTimer = null;
    if (_closed) {
      return;
    }
    _enterController.stop();
    if (mounted) {
      setState(() {
        _closed = true;
      });
    } else {
      _closed = true;
    }
    widget.onClose?.call();
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _removeTimer?.cancel();
    _rootFocusNode.removeListener(_handleRootFocusChange);
    _actionFocusNode.removeListener(_handleActionFocusChange);
    _rootFocusNode.dispose();
    _actionFocusNode.dispose();
    _curvedAnimation.dispose();
    _enterController.dispose();
    _timeoutController.dispose();
    super.dispose();
  }

  Widget? _buildPrefixIcon(SeedColors colors) {
    final bool showByVariant =
        widget.variant != SeedSnackbarVariant.defaultVariant;
    if (widget.prefixIcon == null && !showByVariant) {
      return null;
    }
    final Color color;
    switch (widget.variant) {
      case SeedSnackbarVariant.defaultVariant:
        color = colors.fgOnNeutralSolid;
      case SeedSnackbarVariant.positive:
        color = colors.fgPositive;
      case SeedSnackbarVariant.critical:
        color = colors.fgCritical;
    }
    final Widget icon = widget.prefixIcon ??
        Icon(
          widget.variant == SeedSnackbarVariant.positive
              ? Icons.check_circle
              : Icons.error,
          size: _prefixIconSize,
          color: color,
        );
    return Padding(
      padding: const EdgeInsets.only(right: _prefixPaddingRight),
      child: SizedBox(
        width: _prefixIconSize,
        height: _prefixIconSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: color, size: _prefixIconSize),
            child: icon,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_closed) {
      return const SizedBox.shrink();
    }
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final Widget? prefixIcon = _buildPrefixIcon(colors);
    final TextStyle messageStyle = typography.bodySmall.copyWith(
      color: colors.fgOnNeutralSolid,
      fontSize: 14,
      height: 19 / 14,
      fontWeight: SeedTypography.regular,
    );
    final TextStyle actionStyle = typography.labelStrong.copyWith(
      color: colors.fgBrand,
      fontSize: 14,
      height: 19 / 14,
      fontWeight: SeedTypography.bold,
    );
    final Widget message = Padding(
      padding: const EdgeInsets.symmetric(vertical: _rootPaddingX),
      child: Text(
        widget.message,
        style: messageStyle,
      ),
    );
    final Widget? action = widget.actionLabel == null
        ? null
        : SeedPressSurface(
            onTap: _handleAction,
            borderRadius: BorderRadius.circular(radii.r1),
            padding:
                const EdgeInsets.symmetric(horizontal: _actionTargetPaddingX),
            minHeight: _actionTargetMinHeight,
            focusNode: _actionFocusNode,
            scaleOnPress: true,
            isButton: true,
            focusRingInside: true,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                widget.actionLabel!,
                style: actionStyle,
                softWrap: false,
              ),
            ),
          );
    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _contentPaddingX),
      child: Row(
        children: <Widget>[
          Expanded(child: message),
          if (action != null) ...<Widget>[
            const SizedBox(width: _actionVisualGap),
            action,
          ],
        ],
      ),
    );
    final Widget hiddenClose = Semantics(
      container: true,
      button: true,
      label: widget.closeButtonLabel,
      onTap: () {
        SeedHaptics.tap();
        _dismiss();
      },
      child: const SizedBox(
        width: _hiddenCloseSize,
        height: _hiddenCloseSize,
      ),
    );
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (prefixIcon != null) prefixIcon,
        Expanded(child: content),
        hiddenClose,
      ],
    );
    final Widget surface = ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: _rootMaxWidth,
        minHeight: _rootMinHeight,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Material(
          type: MaterialType.transparency,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgNeutralSolid,
              borderRadius: BorderRadius.circular(radii.r2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _rootPaddingX),
              child: row,
            ),
          ),
        ),
      ),
    );
    final bool showFocusRing = _rootFocusNode.hasFocus &&
        FocusManager.instance.highlightMode != FocusHighlightMode.touch;
    final Widget focusable = CustomPaint(
      foregroundPainter: showFocusRing
          ? _SnackbarFocusRingPainter(
              color: colors.strokeFocusRing,
              borderRadius: radii.r2,
            )
          : null,
      child: surface,
    );
    final Widget interactive = Focus(
      focusNode: _rootFocusNode,
      child: Listener(
        onPointerDown: (_) => _setPointerDown(true),
        onPointerUp: (_) => _setPointerDown(false),
        onPointerCancel: (_) => _setPointerDown(false),
        child: MouseRegion(
          onEnter: (_) => _setHovering(true),
          onExit: (_) => _setHovering(false),
          child: focusable,
        ),
      ),
    );
    final Widget semantic = Semantics(
      container: true,
      liveRegion: true,
      label: widget.semanticLabel,
      child: interactive,
    );
    return AnimatedBuilder(
      animation: _curvedAnimation,
      child: semantic,
      builder: (BuildContext context, Widget? child) {
        final double progress = _curvedAnimation.value.clamp(0.0, 1.0);
        final double scale = _enterScaleFrom + (1 - _enterScaleFrom) * progress;
        return Opacity(
          opacity: progress,
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
    );
  }
}

class SeedSnackbarRegion extends StatelessWidget {
  const SeedSnackbarRegion({
    super.key,
    required this.child,
    this.offset = 0,
  });

  final Widget child;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    return AnimatedPadding(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : SeedMotion.d4,
      curve: SeedMotion.easing,
      padding: EdgeInsets.fromLTRB(
        padding.left + _regionPadding,
        _regionPadding,
        padding.right + _regionPadding,
        padding.bottom + _regionPadding + offset,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    );
  }
}

class _SnackbarFocusRingPainter extends CustomPainter {
  const _SnackbarFocusRingPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = _focusRingOffset + _focusRingWidth / 2;
    final Rect rect = Rect.fromLTRB(
      -inset,
      -inset,
      size.width + inset,
      size.height + inset,
    );
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius + inset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _focusRingWidth;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SnackbarFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}

Future<void> showSeedSnackbar({
  required BuildContext context,
  required String message,
  SeedSnackbarVariant variant = SeedSnackbarVariant.defaultVariant,
  Widget? prefixIcon,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? timeout = _defaultTimeout,
  Duration removeDelay = _defaultRemoveDelay,
  bool pauseOnInteraction = true,
  SeedSnackbarStrategy strategy = SeedSnackbarStrategy.immediate,
  String closeButtonLabel = _defaultCloseLabel,
  String? semanticLabel,
  bool useRootOverlay = true,
  VoidCallback? onClose,
}) {
  final OverlayState? overlay =
      Overlay.maybeOf(context, rootOverlay: useRootOverlay);
  assert(overlay != null, 'No Overlay available for showSeedSnackbar.');
  if (overlay == null) {
    return Future<void>.value();
  }
  final _SnackbarRequest request = _SnackbarRequest(
    strategy: strategy,
    builder: (
      SeedSnackbarController controller,
      VoidCallback handleClosed,
    ) {
      return SeedSnackbar(
        message: message,
        variant: variant,
        prefixIcon: prefixIcon,
        actionLabel: actionLabel,
        onAction: onAction,
        timeout: timeout,
        removeDelay: removeDelay,
        pauseOnInteraction: pauseOnInteraction,
        closeButtonLabel: closeButtonLabel,
        semanticLabel: semanticLabel,
        controller: controller,
        onClose: () {
          onClose?.call();
          handleClosed();
        },
      );
    },
  );
  _SnackbarOverlayHost.show(overlay, request);
  return request.completer.future;
}

class _SnackbarRequest {
  _SnackbarRequest({
    required this.builder,
    required this.strategy,
  });

  final SeedSnackbar Function(
    SeedSnackbarController controller,
    VoidCallback handleClosed,
  ) builder;
  final SeedSnackbarStrategy strategy;
  final Completer<void> completer = Completer<void>();
}

class _SnackbarOverlayHost {
  static final Map<OverlayState, _SnackbarOverlay> _overlays =
      <OverlayState, _SnackbarOverlay>{};

  static void show(OverlayState overlay, _SnackbarRequest request) {
    final _SnackbarOverlay host = _overlays.putIfAbsent(
      overlay,
      () => _SnackbarOverlay(overlay),
    );
    host.add(request);
  }

  static void release(_SnackbarOverlay overlay) {
    _overlays.remove(overlay.overlay);
  }
}

class _SnackbarOverlay {
  _SnackbarOverlay(this.overlay);

  final OverlayState overlay;
  final List<_SnackbarRequest> _queue = <_SnackbarRequest>[];
  _SnackbarRequest? _active;
  OverlayEntry? _entry;

  void add(_SnackbarRequest request) {
    if (request.strategy == SeedSnackbarStrategy.queued) {
      if (_active != null) {
        _queue.add(request);
        return;
      }
      _show(request);
      return;
    }
    if (_active != null) {
      _removeActiveImmediate();
    }
    if (_queue.isNotEmpty) {
      final List<_SnackbarRequest> pending = List<_SnackbarRequest>.of(_queue);
      _queue.clear();
      for (final _SnackbarRequest queued in pending) {
        if (!queued.completer.isCompleted) {
          queued.completer.complete();
        }
      }
    }
    _show(request);
  }

  void _show(_SnackbarRequest request) {
    _active = request;
    final SeedSnackbarController controller = SeedSnackbarController();
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext context) {
        return Positioned.fill(
          child: SeedSnackbarRegion(
            child: request.builder(controller, () {
              _handleClosed(request);
            }),
          ),
        );
      },
    );
    _entry = entry;
    overlay.insert(entry);
  }

  void _removeActiveImmediate() {
    final _SnackbarRequest? active = _active;
    _active = null;
    final OverlayEntry? entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
    if (active != null && !active.completer.isCompleted) {
      active.completer.complete();
    }
  }

  void _handleClosed(_SnackbarRequest request) {
    if (!identical(_active, request)) {
      if (!request.completer.isCompleted) {
        request.completer.complete();
      }
      return;
    }
    _active = null;
    final OverlayEntry? entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
    if (!request.completer.isCompleted) {
      request.completer.complete();
    }
    if (_queue.isNotEmpty) {
      final _SnackbarRequest next = _queue.removeAt(0);
      _show(next);
      return;
    }
    _SnackbarOverlayHost.release(this);
  }
}
