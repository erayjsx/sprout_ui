import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedHelpBubblePlacement {
  topStart,
  top,
  topEnd,
  rightStart,
  right,
  rightEnd,
  bottomStart,
  bottom,
  bottomEnd,
  leftStart,
  left,
  leftEnd,
}

const double _helpMaxWidth = 280;
const double _helpPaddingX = 12;
const double _helpPaddingY = 10;
const double _helpGap = 4;
const double _helpBodyGap = 2;
const double _helpOverflowPadding = 16;
const double _helpGutter = 4;
const double _helpArrowPadding = 14;
const double _helpArrowWidth = 12;
const double _helpArrowHeight = 8;
const double _helpArrowDepth = 8;
const double _helpArrowTipRadius = 2;
const double _helpEnterScale = 0.9;
const double _helpCloseSize = 14;
const double _helpCloseTargetSize = 38;
const double _helpCloseBodyRightPadding =
    _helpPaddingX + _helpCloseSize + _helpGap;

enum _HelpBubbleReason { trigger, closeButton, escapeKeyDown, interactOutside }

enum _HelpBubbleSide { top, bottom, left, right }

enum _HelpBubbleAlign { start, center, end }

class SeedHelpBubbleController extends ChangeNotifier {
  bool _isOpen = false;

  bool get isOpen => _isOpen;

  void show() => _setOpen(true);

  void hide() => _setOpen(false);

  void toggle() => _setOpen(!_isOpen);

  void _setOpen(bool value) {
    if (_isOpen == value) {
      return;
    }
    _isOpen = value;
    notifyListeners();
  }
}

class SeedHelpBubble extends StatefulWidget {
  const SeedHelpBubble({
    super.key,
    required this.child,
    this.title,
    this.description,
    this.content,
    this.placement = SeedHelpBubblePlacement.top,
    this.gutter = _helpGutter,
    this.overflowPadding = _helpOverflowPadding,
    this.arrowPadding = _helpArrowPadding,
    this.maxWidth = _helpMaxWidth,
    this.showCloseButton = false,
    this.closeButtonSemanticLabel,
    this.closeOnInteractOutside = true,
    this.closeOnEscape = true,
    this.flip = true,
    this.autofocus = false,
    this.autoFocus = false,
    this.trigger = true,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.onClose,
    this.controller,
    this.semanticLabel,
  })  : assert(
          title != null || description != null || content != null,
          'SeedHelpBubble requires a title, description, or content.',
        ),
        assert(
          open == null || controller == null,
          'Provide either open or controller, not both.',
        ),
        assert(gutter >= 0, 'gutter must not be negative.'),
        assert(overflowPadding >= 0, 'overflowPadding must not be negative.'),
        assert(arrowPadding >= 0, 'arrowPadding must not be negative.'),
        assert(maxWidth == null || maxWidth > 0,
            'maxWidth must be greater than zero.');

  final Widget child;
  final String? title;
  final String? description;
  final Widget? content;
  final SeedHelpBubblePlacement placement;
  final double gutter;
  final double overflowPadding;
  final double arrowPadding;
  final double? maxWidth;
  final bool showCloseButton;
  final String? closeButtonSemanticLabel;
  final bool closeOnInteractOutside;
  final bool closeOnEscape;
  final bool flip;
  final bool autofocus;
  final bool autoFocus;
  final bool trigger;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final VoidCallback? onClose;
  final SeedHelpBubbleController? controller;
  final String? semanticLabel;

  @override
  State<SeedHelpBubble> createState() => _SeedHelpBubbleState();
}

class _SeedHelpBubbleState extends State<SeedHelpBubble> {
  final GlobalKey _anchorKey = GlobalKey();
  final Object _tapRegionGroup = Object();
  bool _internalOpen = false;
  bool _effectiveOpen = false;
  OverlayEntry? _entry;
  MediaQueryData? _mediaQuery;
  int? _activePointer;
  Offset? _pointerDownPosition;

  bool get _reduceMotion =>
      _mediaQuery?.disableAnimations ?? MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _internalOpen = widget.defaultOpen;
    widget.controller?.addListener(_handleControllerChanged);
    _effectiveOpen = _resolveOpen();
    if (_effectiveOpen) {
      _scheduleInsert();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mediaQuery = MediaQuery.of(context);
    if (_entry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _entry?.markNeedsBuild();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant SeedHelpBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
    }
    final bool next = _resolveOpen();
    if (next != _effectiveOpen) {
      _effectiveOpen = next;
      if (next) {
        _scheduleInsert(deferExisting: true);
      } else {
        _requestHide(deferUpdate: true);
      }
    } else if (_entry != null) {
      _scheduleOverlayRebuild();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _removeEntry();
    super.dispose();
  }

  bool _resolveOpen() {
    if (widget.open != null) {
      return widget.open!;
    }
    if (widget.controller != null) {
      return widget.controller!.isOpen;
    }
    return _internalOpen;
  }

  void _handleControllerChanged() {
    if (!mounted) {
      return;
    }
    final bool next = _resolveOpen();
    if (next == _effectiveOpen) {
      return;
    }
    setState(() {
      _effectiveOpen = next;
    });
    if (next) {
      _scheduleInsert();
    } else {
      _requestHide();
    }
  }

  void _applyOpen(bool next) {
    if (_effectiveOpen == next) {
      return;
    }
    setState(() {
      _effectiveOpen = next;
    });
    if (next) {
      _scheduleInsert();
    } else {
      _requestHide();
    }
  }

  void _requestOpen(bool next, _HelpBubbleReason reason) {
    if (next == _effectiveOpen) {
      return;
    }
    if (widget.open != null) {
      if (!next) {
        widget.onClose?.call();
      }
      widget.onOpenChange?.call(next);
      return;
    }
    if (!next) {
      widget.onClose?.call();
    }
    if (widget.controller != null) {
      widget.controller!._setOpen(next);
    } else {
      _applyOpen(next);
    }
    widget.onOpenChange?.call(next);
  }

  void _scheduleInsert({bool deferExisting = false}) {
    if (_entry != null) {
      if (deferExisting) {
        _scheduleOverlayRebuild();
      } else {
        _entry!.markNeedsBuild();
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_effectiveOpen || _entry != null) {
        return;
      }
      _insertEntry();
    });
  }

  void _scheduleOverlayRebuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _entry != null) {
        _entry!.markNeedsBuild();
      }
    });
  }

  void _insertEntry() {
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }
    final OverlayEntry entry = OverlayEntry(builder: _buildOverlayEntry);
    _entry = entry;
    overlay.insert(entry);
  }

  void _requestHide({bool deferUpdate = false}) {
    final OverlayEntry? entry = _entry;
    if (entry == null) {
      return;
    }
    if (_reduceMotion) {
      if (deferUpdate) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_effectiveOpen) {
            _removeEntry();
          }
        });
      } else {
        _removeEntry();
      }
      return;
    }
    if (deferUpdate) {
      _scheduleOverlayRebuild();
    } else {
      entry.markNeedsBuild();
    }
  }

  void _handleOverlayDismissed() {
    if (!mounted || _effectiveOpen) {
      return;
    }
    _removeEntry();
  }

  void _removeEntry() {
    final OverlayEntry? entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  Widget _buildOverlayEntry(BuildContext overlayContext) {
    final MediaQueryData media = _mediaQuery ??
        MediaQuery.maybeOf(overlayContext) ??
        const MediaQueryData();
    return Positioned.fill(
      child: _SeedHelpBubbleOverlay(
        anchorKey: _anchorKey,
        mediaQuery: media,
        open: _effectiveOpen,
        placement: widget.placement,
        gutter: widget.gutter,
        overflowPadding: widget.overflowPadding,
        arrowPadding: widget.arrowPadding,
        maxWidth: widget.maxWidth,
        showCloseButton: widget.showCloseButton,
        title: widget.title,
        description: widget.description,
        content: widget.content,
        closeButtonSemanticLabel: widget.closeButtonSemanticLabel,
        closeOnInteractOutside: widget.closeOnInteractOutside,
        closeOnEscape: widget.closeOnEscape,
        flip: widget.flip,
        autoFocus: widget.autofocus || widget.autoFocus,
        semanticLabel: widget.semanticLabel,
        tapRegionGroup: _tapRegionGroup,
        onRequestClose: _requestOpen,
        onDismissed: _handleOverlayDismissed,
      ),
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_activePointer != null) {
      return;
    }
    _activePointer = event.pointer;
    _pointerDownPosition = event.position;
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    final Offset? downPosition = _pointerDownPosition;
    _activePointer = null;
    _pointerDownPosition = null;
    if (downPosition != null &&
        (event.position - downPosition).distance > kTouchSlop) {
      return;
    }
    _requestOpen(!_effectiveOpen, _HelpBubbleReason.trigger);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_activePointer == event.pointer) {
      _activePointer = null;
      _pointerDownPosition = null;
    }
  }

  void _handleSemanticsTap() {
    if (!widget.trigger) {
      return;
    }
    _requestOpen(!_effectiveOpen, _HelpBubbleReason.trigger);
  }

  @override
  Widget build(BuildContext context) {
    _mediaQuery = MediaQuery.of(context);
    final Widget anchored = KeyedSubtree(key: _anchorKey, child: widget.child);
    final Widget interactive = widget.trigger
        ? CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.enter):
                  _handleSemanticsTap,
              const SingleActivator(LogicalKeyboardKey.space):
                  _handleSemanticsTap,
            },
            child: FocusableActionDetector(
              includeFocusSemantics: false,
              mouseCursor: SystemMouseCursors.click,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _handlePointerDown,
                onPointerUp: _handlePointerUp,
                onPointerCancel: _handlePointerCancel,
                child: anchored,
              ),
            ),
          )
        : anchored;
    return Semantics(
      expanded: _effectiveOpen,
      button: widget.trigger ? true : null,
      onTap: widget.trigger ? _handleSemanticsTap : null,
      child: TapRegion(
        groupId: _tapRegionGroup,
        child: interactive,
      ),
    );
  }
}

class _SeedHelpBubbleOverlay extends StatefulWidget {
  const _SeedHelpBubbleOverlay({
    required this.anchorKey,
    required this.mediaQuery,
    required this.open,
    required this.placement,
    required this.gutter,
    required this.overflowPadding,
    required this.arrowPadding,
    required this.maxWidth,
    required this.showCloseButton,
    required this.title,
    required this.description,
    required this.content,
    required this.closeButtonSemanticLabel,
    required this.closeOnInteractOutside,
    required this.closeOnEscape,
    required this.flip,
    required this.autoFocus,
    required this.semanticLabel,
    required this.tapRegionGroup,
    required this.onRequestClose,
    required this.onDismissed,
  });

  final GlobalKey anchorKey;
  final MediaQueryData mediaQuery;
  final bool open;
  final SeedHelpBubblePlacement placement;
  final double gutter;
  final double overflowPadding;
  final double arrowPadding;
  final double? maxWidth;
  final bool showCloseButton;
  final String? title;
  final String? description;
  final Widget? content;
  final String? closeButtonSemanticLabel;
  final bool closeOnInteractOutside;
  final bool closeOnEscape;
  final bool flip;
  final bool autoFocus;
  final String? semanticLabel;
  final Object tapRegionGroup;
  final void Function(bool open, _HelpBubbleReason reason) onRequestClose;
  final VoidCallback onDismissed;

  @override
  State<_SeedHelpBubbleOverlay> createState() => _SeedHelpBubbleOverlayState();
}

class _SeedHelpBubbleOverlayState extends State<_SeedHelpBubbleOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;
  final FocusNode _contentFocusNode = FocusNode(debugLabel: 'SeedHelpBubble');
  final _HelpBubbleGeometry _geometry = _HelpBubbleGeometry();
  bool _dismissed = false;

  bool get _reduceMotion => widget.mediaQuery.disableAnimations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: SeedMotion.d4);
    _curved = CurvedAnimation(
      parent: _controller,
      curve: SeedMotion.enter,
      reverseCurve: SeedMotion.easing,
    );
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    if (widget.open) {
      if (_reduceMotion) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
      _scheduleFocusIfNeeded();
    }
  }

  @override
  void didUpdateWidget(covariant _SeedHelpBubbleOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != oldWidget.open) {
      if (widget.open) {
        if (_reduceMotion) {
          _controller.value = 1;
        } else {
          _controller.forward();
        }
        _scheduleFocusIfNeeded();
      } else if (_reduceMotion) {
        _notifyDismissed();
      } else {
        _controller.reverse().whenComplete(() {
          if (mounted && !widget.open) {
            _notifyDismissed();
          }
        });
      }
    } else if (widget.autoFocus && !oldWidget.autoFocus && widget.open) {
      _scheduleFocusIfNeeded();
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _curved.dispose();
    _controller.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  void _scheduleFocusIfNeeded() {
    if (!widget.autoFocus || !widget.open) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.open && !_contentFocusNode.hasFocus) {
        _contentFocusNode.requestFocus();
      }
    });
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!widget.open || !widget.closeOnEscape) {
      return false;
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onRequestClose(
        false,
        _HelpBubbleReason.escapeKeyDown,
      );
      return true;
    }
    return false;
  }

  void _notifyDismissed() {
    if (_dismissed) {
      return;
    }
    _dismissed = true;
    widget.onDismissed();
  }

  Rect? _resolveAnchorRect() {
    final BuildContext? anchorContext = widget.anchorKey.currentContext;
    final RenderObject? anchorObject = anchorContext?.findRenderObject();
    if (anchorObject is RenderBox &&
        anchorObject.hasSize &&
        anchorObject.attached) {
      final Offset topLeft = anchorObject.localToGlobal(Offset.zero);
      return topLeft & anchorObject.size;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    return AnimatedBuilder(
      animation: _curved,
      builder: (BuildContext context, Widget? child) {
        final double progress = _curved.value.clamp(0.0, 1.0);
        final bool reversing = _controller.status == AnimationStatus.reverse;
        final double scale =
            reversing ? 1 : _helpEnterScale + (1 - _helpEnterScale) * progress;
        final _HelpBubbleLayoutDelegate delegate = _HelpBubbleLayoutDelegate(
          geometry: _geometry,
          anchorRect: _resolveAnchorRect(),
          placement: widget.placement,
          gutter: widget.gutter,
          overflowPadding: widget.overflowPadding,
          arrowPadding: widget.arrowPadding,
          maxWidth: widget.maxWidth,
          flip: widget.flip,
          mediaQuery: widget.mediaQuery,
        );
        return CustomPaint(
          painter: _HelpBubbleArrowPainter(
            geometry: _geometry,
            color: colors.bgNeutralSolid,
          ),
          child: CustomMultiChildLayout(
            delegate: delegate,
            children: <Widget>[
              LayoutId(
                id: _HelpBubbleSlot.content,
                child: Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: scale,
                    alignment: _alignmentForPlacement(widget.placement),
                    child: TapRegion(
                      groupId: widget.tapRegionGroup,
                      onTapOutside: widget.closeOnInteractOutside
                          ? (PointerDownEvent event) {
                              widget.onRequestClose(
                                false,
                                _HelpBubbleReason.interactOutside,
                              );
                            }
                          : null,
                      child: Focus(
                        focusNode: _contentFocusNode,
                        child: Semantics(
                          role: SemanticsRole.dialog,
                          container: true,
                          explicitChildNodes: true,
                          label: widget.semanticLabel,
                          child: _SeedHelpBubbleSurface(
                            title: widget.title,
                            description: widget.description,
                            content: widget.content,
                            showCloseButton: widget.showCloseButton,
                            closeButtonSemanticLabel:
                                widget.closeButtonSemanticLabel,
                            onClose: () {
                              widget.onRequestClose(
                                false,
                                _HelpBubbleReason.closeButton,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SeedHelpBubbleSurface extends StatelessWidget {
  const _SeedHelpBubbleSurface({
    required this.title,
    required this.description,
    required this.content,
    required this.showCloseButton,
    required this.closeButtonSemanticLabel,
    required this.onClose,
  });

  final String? title;
  final String? description;
  final Widget? content;
  final bool showCloseButton;
  final String? closeButtonSemanticLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final TextStyle titleStyle = SeedTypography.fromScale(
      3,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgOnNeutralSolid);
    final TextStyle descriptionStyle =
        SeedTypography.fromScale(3).copyWith(color: colors.fgOnNeutralSolid);
    final List<Widget> bodyChildren = <Widget>[];
    if (title != null) {
      bodyChildren.add(Text(title!, style: titleStyle));
    }
    if (title != null && (description != null || content != null)) {
      bodyChildren.add(const SizedBox(height: _helpBodyGap));
    }
    if (description != null) {
      bodyChildren.add(Text(description!, style: descriptionStyle));
    }
    if (description != null && content != null) {
      bodyChildren.add(const SizedBox(height: _helpBodyGap));
    }
    if (content != null) {
      bodyChildren.add(
        DefaultTextStyle(
          style: descriptionStyle,
          child: content!,
        ),
      );
    }
    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bodyChildren,
    );
    final Widget closeButton = SeedPressSurface(
      onTap: onClose,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparent,
      borderRadius: BorderRadius.circular(radii.r3),
      padding: EdgeInsets.zero,
      semanticLabel: closeButtonSemanticLabel ??
          MaterialLocalizations.of(context).closeButtonTooltip,
      isButton: true,
      child: SizedBox(
        width: _helpCloseTargetSize,
        height: _helpCloseTargetSize,
        child: Center(
          child: Icon(
            Icons.close,
            size: _helpCloseSize,
            color: colors.fgOnNeutralSolid,
          ),
        ),
      ),
    );
    final double rightPadding =
        showCloseButton ? _helpCloseBodyRightPadding : _helpPaddingX;
    return Material(
      color: colors.bgNeutralSolid,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radii.r3),
      ),
      clipBehavior: Clip.none,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: showCloseButton ? _helpCloseTargetSize : 0,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                _helpPaddingX,
                _helpPaddingY,
                rightPadding,
                _helpPaddingY,
              ),
              child: body,
            ),
          ),
          if (showCloseButton)
            Positioned(
              top: 0,
              right: 0,
              child: closeButton,
            ),
        ],
      ),
    );
  }
}

enum _HelpBubbleSlot { content }

class _HelpBubbleGeometry {
  _HelpBubbleSide? side;
  Rect rect = Rect.zero;

  void set({required _HelpBubbleSide side, required Rect rect}) {
    this.side = side;
    this.rect = rect;
  }
}

class _HelpBubbleLayoutDelegate extends MultiChildLayoutDelegate {
  _HelpBubbleLayoutDelegate({
    required this.geometry,
    required this.anchorRect,
    required this.placement,
    required this.gutter,
    required this.overflowPadding,
    required this.arrowPadding,
    required this.maxWidth,
    required this.flip,
    required this.mediaQuery,
  });

  final _HelpBubbleGeometry geometry;
  final Rect? anchorRect;
  final SeedHelpBubblePlacement placement;
  final double gutter;
  final double overflowPadding;
  final double arrowPadding;
  final double? maxWidth;
  final bool flip;
  final MediaQueryData mediaQuery;

  @override
  void performLayout(Size size) {
    final double screenWidth =
        mediaQuery.size.width.isFinite && mediaQuery.size.width > 0
            ? mediaQuery.size.width
            : size.width;
    final double screenHeight =
        mediaQuery.size.height.isFinite && mediaQuery.size.height > 0
            ? mediaQuery.size.height
            : size.height;
    double safeLeft = mediaQuery.padding.left + overflowPadding;
    double safeTop = mediaQuery.padding.top + overflowPadding;
    double safeRight = screenWidth - mediaQuery.padding.right - overflowPadding;
    double safeBottom =
        screenHeight - mediaQuery.padding.bottom - overflowPadding;
    if (safeRight < safeLeft) {
      final double center = screenWidth / 2;
      safeLeft = center;
      safeRight = center;
    }
    if (safeBottom < safeTop) {
      final double center = screenHeight / 2;
      safeTop = center;
      safeBottom = center;
    }
    final Rect safeRect =
        Rect.fromLTRB(safeLeft, safeTop, safeRight, safeBottom);
    final double safeWidth = math.max(0, safeRect.width);
    final double safeHeight = math.max(0, safeRect.height);
    final double resolvedMaxWidth =
        maxWidth == null ? safeWidth : math.min(maxWidth!, safeWidth);
    final Size contentSize = layoutChild(
      _HelpBubbleSlot.content,
      BoxConstraints(
        maxWidth: math.max(0, resolvedMaxWidth),
        maxHeight: safeHeight,
      ),
    );
    final Rect resolvedAnchorRect = anchorRect ??
        Rect.fromCenter(
          center: safeRect.center,
          width: 0,
          height: 0,
        );
    final _HelpBubbleSide initialSide;
    final _HelpBubbleAlign alignment;
    switch (placement) {
      case SeedHelpBubblePlacement.topStart:
        initialSide = _HelpBubbleSide.top;
        alignment = _HelpBubbleAlign.start;
      case SeedHelpBubblePlacement.top:
        initialSide = _HelpBubbleSide.top;
        alignment = _HelpBubbleAlign.center;
      case SeedHelpBubblePlacement.topEnd:
        initialSide = _HelpBubbleSide.top;
        alignment = _HelpBubbleAlign.end;
      case SeedHelpBubblePlacement.rightStart:
        initialSide = _HelpBubbleSide.right;
        alignment = _HelpBubbleAlign.start;
      case SeedHelpBubblePlacement.right:
        initialSide = _HelpBubbleSide.right;
        alignment = _HelpBubbleAlign.center;
      case SeedHelpBubblePlacement.rightEnd:
        initialSide = _HelpBubbleSide.right;
        alignment = _HelpBubbleAlign.end;
      case SeedHelpBubblePlacement.bottomStart:
        initialSide = _HelpBubbleSide.bottom;
        alignment = _HelpBubbleAlign.start;
      case SeedHelpBubblePlacement.bottom:
        initialSide = _HelpBubbleSide.bottom;
        alignment = _HelpBubbleAlign.center;
      case SeedHelpBubblePlacement.bottomEnd:
        initialSide = _HelpBubbleSide.bottom;
        alignment = _HelpBubbleAlign.end;
      case SeedHelpBubblePlacement.leftStart:
        initialSide = _HelpBubbleSide.left;
        alignment = _HelpBubbleAlign.start;
      case SeedHelpBubblePlacement.left:
        initialSide = _HelpBubbleSide.left;
        alignment = _HelpBubbleAlign.center;
      case SeedHelpBubblePlacement.leftEnd:
        initialSide = _HelpBubbleSide.left;
        alignment = _HelpBubbleAlign.end;
    }
    Rect computeRootRect(_HelpBubbleSide side) {
      double left;
      double top;
      if (side == _HelpBubbleSide.top || side == _HelpBubbleSide.bottom) {
        switch (alignment) {
          case _HelpBubbleAlign.start:
            left = resolvedAnchorRect.left;
          case _HelpBubbleAlign.center:
            left = resolvedAnchorRect.center.dx - contentSize.width / 2;
          case _HelpBubbleAlign.end:
            left = resolvedAnchorRect.right - contentSize.width;
        }
        top = side == _HelpBubbleSide.top
            ? resolvedAnchorRect.top -
                gutter -
                _helpArrowDepth -
                contentSize.height
            : resolvedAnchorRect.bottom + gutter + _helpArrowDepth;
      } else {
        switch (alignment) {
          case _HelpBubbleAlign.start:
            top = resolvedAnchorRect.top;
          case _HelpBubbleAlign.center:
            top = resolvedAnchorRect.center.dy - contentSize.height / 2;
          case _HelpBubbleAlign.end:
            top = resolvedAnchorRect.bottom - contentSize.height;
        }
        left = side == _HelpBubbleSide.left
            ? resolvedAnchorRect.left -
                gutter -
                _helpArrowDepth -
                contentSize.width
            : resolvedAnchorRect.right + gutter + _helpArrowDepth;
      }
      return Rect.fromLTWH(
        left,
        top,
        contentSize.width,
        contentSize.height,
      );
    }

    _HelpBubbleSide resolvedSide = initialSide;
    Rect rootRect = computeRootRect(initialSide);
    if (flip) {
      final bool overflows = _overflowsSide(rootRect, initialSide, safeRect);
      if (overflows) {
        final _HelpBubbleSide opposite = _oppositeSide(initialSide);
        final Rect oppositeRect = computeRootRect(opposite);
        final bool oppositeOverflows =
            _overflowsSide(oppositeRect, opposite, safeRect);
        if (!oppositeOverflows) {
          resolvedSide = opposite;
          rootRect = oppositeRect;
        } else {
          final double currentOverflow =
              _overflowAmount(rootRect, initialSide, safeRect);
          final double oppositeOverflow =
              _overflowAmount(oppositeRect, opposite, safeRect);
          if (oppositeOverflow < currentOverflow) {
            resolvedSide = opposite;
            rootRect = oppositeRect;
          }
        }
      }
    }
    double left = rootRect.left;
    double top = rootRect.top;
    if (contentSize.width <= safeRect.width) {
      left = left.clamp(safeRect.left, safeRect.right - contentSize.width);
    } else {
      left = safeRect.left;
    }
    if (contentSize.height <= safeRect.height) {
      top = top.clamp(safeRect.top, safeRect.bottom - contentSize.height);
    } else {
      top = safeRect.top;
    }
    rootRect = Rect.fromLTWH(
      left,
      top,
      contentSize.width,
      contentSize.height,
    );
    positionChild(_HelpBubbleSlot.content, rootRect.topLeft);

    if (resolvedSide == _HelpBubbleSide.top ||
        resolvedSide == _HelpBubbleSide.bottom) {
      final double desiredCenter = resolvedAnchorRect.center.dx - rootRect.left;
      final double minCenter = arrowPadding + _helpArrowWidth / 2;
      final double maxCenter =
          contentSize.width - arrowPadding - _helpArrowWidth / 2;
      final double center = maxCenter >= minCenter
          ? desiredCenter.clamp(minCenter, maxCenter)
          : contentSize.width / 2;
      final double arrowLeft = rootRect.left + center - _helpArrowWidth / 2;
      final double arrowTop = resolvedSide == _HelpBubbleSide.top
          ? rootRect.bottom
          : rootRect.top - _helpArrowHeight;
      geometry.set(
        side: resolvedSide,
        rect: Rect.fromLTWH(
          arrowLeft,
          arrowTop,
          _helpArrowWidth,
          _helpArrowHeight,
        ),
      );
    } else {
      final double desiredCenter = resolvedAnchorRect.center.dy - rootRect.top;
      final double minCenter = arrowPadding + _helpArrowWidth / 2;
      final double maxCenter =
          contentSize.height - arrowPadding - _helpArrowWidth / 2;
      final double center = maxCenter >= minCenter
          ? desiredCenter.clamp(minCenter, maxCenter)
          : contentSize.height / 2;
      final double arrowLeft = resolvedSide == _HelpBubbleSide.left
          ? rootRect.right
          : rootRect.left - _helpArrowDepth;
      final double arrowTop = rootRect.top + center - _helpArrowWidth / 2;
      geometry.set(
        side: resolvedSide,
        rect: Rect.fromLTWH(
          arrowLeft,
          arrowTop,
          _helpArrowDepth,
          _helpArrowWidth,
        ),
      );
    }
  }

  bool _overflowsSide(
    Rect rect,
    _HelpBubbleSide side,
    Rect safeRect,
  ) {
    switch (side) {
      case _HelpBubbleSide.top:
        return rect.top < safeRect.top;
      case _HelpBubbleSide.bottom:
        return rect.bottom > safeRect.bottom;
      case _HelpBubbleSide.left:
        return rect.left < safeRect.left;
      case _HelpBubbleSide.right:
        return rect.right > safeRect.right;
    }
  }

  double _overflowAmount(
    Rect rect,
    _HelpBubbleSide side,
    Rect safeRect,
  ) {
    switch (side) {
      case _HelpBubbleSide.top:
        return math.max(0, safeRect.top - rect.top);
      case _HelpBubbleSide.bottom:
        return math.max(0, rect.bottom - safeRect.bottom);
      case _HelpBubbleSide.left:
        return math.max(0, safeRect.left - rect.left);
      case _HelpBubbleSide.right:
        return math.max(0, rect.right - safeRect.right);
    }
  }

  _HelpBubbleSide _oppositeSide(_HelpBubbleSide side) {
    switch (side) {
      case _HelpBubbleSide.top:
        return _HelpBubbleSide.bottom;
      case _HelpBubbleSide.bottom:
        return _HelpBubbleSide.top;
      case _HelpBubbleSide.left:
        return _HelpBubbleSide.right;
      case _HelpBubbleSide.right:
        return _HelpBubbleSide.left;
    }
  }

  @override
  bool shouldRelayout(covariant _HelpBubbleLayoutDelegate oldDelegate) {
    return oldDelegate.anchorRect != anchorRect ||
        oldDelegate.placement != placement ||
        oldDelegate.gutter != gutter ||
        oldDelegate.overflowPadding != overflowPadding ||
        oldDelegate.arrowPadding != arrowPadding ||
        oldDelegate.maxWidth != maxWidth ||
        oldDelegate.flip != flip ||
        oldDelegate.mediaQuery != mediaQuery;
  }
}

class _HelpBubbleArrowPainter extends CustomPainter {
  _HelpBubbleArrowPainter({
    required this.geometry,
    required this.color,
  });

  final _HelpBubbleGeometry geometry;
  final Color color;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final _HelpBubbleSide? side = geometry.side;
    final Rect rect = geometry.rect;
    if (side == null || rect.isEmpty) {
      return;
    }
    double rotation;
    switch (side) {
      case _HelpBubbleSide.top:
        rotation = 0;
      case _HelpBubbleSide.bottom:
        rotation = math.pi;
      case _HelpBubbleSide.left:
        rotation = -math.pi / 2;
      case _HelpBubbleSide.right:
        rotation = math.pi / 2;
    }
    final Path path = Path()
      ..moveTo(-_helpArrowWidth / 2, -_helpArrowHeight / 2)
      ..lineTo(_helpArrowWidth / 2, -_helpArrowHeight / 2)
      ..lineTo(
        _helpArrowTipRadius,
        _helpArrowHeight / 2 - _helpArrowTipRadius,
      )
      ..quadraticBezierTo(
        0,
        _helpArrowHeight / 2,
        -_helpArrowTipRadius,
        _helpArrowHeight / 2 - _helpArrowTipRadius,
      )
      ..close();
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(rotation);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HelpBubbleArrowPainter oldDelegate) {
    return true;
  }
}

Alignment _alignmentForPlacement(SeedHelpBubblePlacement placement) {
  switch (placement) {
    case SeedHelpBubblePlacement.topStart:
    case SeedHelpBubblePlacement.top:
    case SeedHelpBubblePlacement.topEnd:
      return Alignment.bottomCenter;
    case SeedHelpBubblePlacement.bottomStart:
    case SeedHelpBubblePlacement.bottom:
    case SeedHelpBubblePlacement.bottomEnd:
      return Alignment.topCenter;
    case SeedHelpBubblePlacement.leftStart:
    case SeedHelpBubblePlacement.left:
    case SeedHelpBubblePlacement.leftEnd:
      return Alignment.centerRight;
    case SeedHelpBubblePlacement.rightStart:
    case SeedHelpBubblePlacement.right:
    case SeedHelpBubblePlacement.rightEnd:
      return Alignment.centerLeft;
  }
}
