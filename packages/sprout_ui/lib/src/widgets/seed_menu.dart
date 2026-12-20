import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _menuPaddingY = 8;
const double _menuGap = 8;
const double _menuDefaultGutter = 8;
const double _menuDefaultOverflowPadding = 8;
const double _menuDefaultMaxHeight = 480;
const double _menuDividerMarginX = 16;
const double _menuDividerHeight = 1;
const double _menuGroupLabelPaddingX = 16;
const double _menuItemMarginX = 8;
const double _menuItemInnerPaddingX = 8;
const double _menuBodyGap = 2;
const double _menuResponsiveBreakpoint = 1280;
const double _menuEnterScale = 0.95;
const double _menuShadowOffsetY = 4;
const double _menuShadowBlur = 16;
const Color _menuLightShadowColor = Color(0x1F000000);
const Color _menuDarkShadowColor = Color(0xCC000000);

enum SeedMenuSize { small, medium, responsive }

enum SeedMenuTone { neutral, critical }

enum SeedMenuPlacement {
  topStart,
  top,
  topEnd,
  leftStart,
  left,
  leftEnd,
  rightStart,
  right,
  rightEnd,
  bottomStart,
  bottom,
  bottomEnd,
}

enum SeedMenuOpenChangeReason {
  trigger,
  escapeKeyDown,
  interactOutside,
  cascadeDismiss,
  itemClick,
}

typedef SeedMenuOpenChangeCallback = void Function(
  bool open,
  SeedMenuOpenChangeReason reason,
);

enum _SeedMenuSide { top, bottom, left, right }

enum _SeedMenuAlign { start, center, end }

enum _SeedMenuInitialFocus { none, first, last }

SeedMenuSize _resolveMenuSize(SeedMenuSize size, BuildContext context) {
  if (size == SeedMenuSize.responsive) {
    return MediaQuery.sizeOf(context).width >= _menuResponsiveBreakpoint
        ? SeedMenuSize.small
        : SeedMenuSize.medium;
  }
  return size;
}

String _menuNormalizeTypeahead(String input) {
  final String lower = input.toLowerCase();
  final StringBuffer buffer = StringBuffer();
  for (final int rune in lower.runes) {
    switch (rune) {
      case 0x00E0:
      case 0x00E1:
      case 0x00E2:
      case 0x00E3:
      case 0x00E4:
      case 0x00E5:
        buffer.write('a');
      case 0x00E6:
        buffer.write('ae');
      case 0x00E7:
        buffer.write('c');
      case 0x00E8:
      case 0x00E9:
      case 0x00EA:
      case 0x00EB:
        buffer.write('e');
      case 0x00EC:
      case 0x00ED:
      case 0x00EE:
      case 0x00EF:
        buffer.write('i');
      case 0x00F1:
        buffer.write('n');
      case 0x00F2:
      case 0x00F3:
      case 0x00F4:
      case 0x00F5:
      case 0x00F6:
      case 0x00F8:
        buffer.write('o');
      case 0x00F9:
      case 0x00FA:
      case 0x00FB:
      case 0x00FC:
        buffer.write('u');
      case 0x00FD:
      case 0x00FF:
        buffer.write('y');
      default:
        buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

class _SeedMenuMetrics {
  const _SeedMenuMetrics({
    required this.width,
    required this.groupLabelPaddingY,
    required this.groupLabelScale,
    required this.groupLabelWeight,
    required this.itemPaddingY,
    required this.itemGap,
    required this.prefixIconSize,
    required this.suffixIconSize,
    required this.labelScale,
    required this.descriptionScale,
  });

  final double width;
  final double groupLabelPaddingY;
  final int groupLabelScale;
  final FontWeight groupLabelWeight;
  final double itemPaddingY;
  final double itemGap;
  final double prefixIconSize;
  final double suffixIconSize;
  final int labelScale;
  final int descriptionScale;

  static _SeedMenuMetrics resolve(SeedMenuSize size) {
    switch (size) {
      case SeedMenuSize.medium:
        return const _SeedMenuMetrics(
          width: 240,
          groupLabelPaddingY: 10,
          groupLabelScale: 4,
          groupLabelWeight: SeedTypography.medium,
          itemPaddingY: 12,
          itemGap: 12,
          prefixIconSize: 22,
          suffixIconSize: 18,
          labelScale: 5,
          descriptionScale: 3,
        );
      case SeedMenuSize.small:
        return const _SeedMenuMetrics(
          width: 200,
          groupLabelPaddingY: 8,
          groupLabelScale: 3,
          groupLabelWeight: SeedTypography.regular,
          itemPaddingY: 10,
          itemGap: 8,
          prefixIconSize: 18,
          suffixIconSize: 16,
          labelScale: 4,
          descriptionScale: 2,
        );
      case SeedMenuSize.responsive:
        return resolve(SeedMenuSize.medium);
    }
  }
}

class _SeedMenuItemEntry {
  _SeedMenuItemEntry({
    required this.focusNode,
    required this.label,
    required this.typeaheadLabel,
    required this.enabled,
  });

  FocusNode focusNode;
  String label;
  String typeaheadLabel;
  bool enabled;
}

class _SeedMenuNavigationController {
  final List<_SeedMenuItemEntry> entries = <_SeedMenuItemEntry>[];

  void add(_SeedMenuItemEntry entry) {
    entries.add(entry);
  }

  void remove(_SeedMenuItemEntry entry) {
    entries.remove(entry);
  }

  List<_SeedMenuItemEntry> get _enabledEntries =>
      entries.where((_SeedMenuItemEntry entry) => entry.enabled).toList();

  void focusFirst() {
    final List<_SeedMenuItemEntry> enabled = _enabledEntries;
    if (enabled.isNotEmpty) {
      _focus(enabled.first);
    }
  }

  bool focusBoundary({required bool first}) {
    final List<_SeedMenuItemEntry> enabled = _enabledEntries;
    if (enabled.isEmpty) {
      return false;
    }
    _focus(first ? enabled.first : enabled.last);
    return true;
  }

  bool move(int delta) {
    final List<_SeedMenuItemEntry> enabled = _enabledEntries;
    if (enabled.isEmpty) {
      return false;
    }
    int currentIndex = enabled.indexWhere(
      (_SeedMenuItemEntry entry) => entry.focusNode.hasFocus,
    );
    if (currentIndex == -1) {
      currentIndex = delta > 0 ? -1 : 0;
    }
    final int nextIndex = (currentIndex + delta) % enabled.length;
    _focus(enabled[nextIndex]);
    return true;
  }

  bool focusMatching(String query) {
    final List<_SeedMenuItemEntry> enabled = _enabledEntries;
    final String normalizedQuery = _menuNormalizeTypeahead(query);
    if (enabled.isEmpty || normalizedQuery.isEmpty) {
      return false;
    }
    for (final _SeedMenuItemEntry entry in enabled) {
      if (_menuNormalizeTypeahead(entry.typeaheadLabel)
          .startsWith(normalizedQuery)) {
        _focus(entry);
        return true;
      }
    }
    return false;
  }

  void _focus(_SeedMenuItemEntry entry) {
    if (entry.focusNode.context != null) {
      entry.focusNode.requestFocus();
    }
  }
}

class _SeedMenuInteractionScope extends InheritedWidget {
  const _SeedMenuInteractionScope({
    required this.resolvedSize,
    required this.navigationController,
    required this.onItemTap,
    required super.child,
  });

  final SeedMenuSize resolvedSize;
  final _SeedMenuNavigationController? navigationController;
  final ValueChanged<Object?>? onItemTap;

  static _SeedMenuInteractionScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedMenuInteractionScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedMenuInteractionScope oldWidget) {
    return resolvedSize != oldWidget.resolvedSize ||
        navigationController != oldWidget.navigationController ||
        onItemTap != oldWidget.onItemTap;
  }
}

class SeedMenuGroupLabel extends StatelessWidget {
  const SeedMenuGroupLabel({
    super.key,
    required this.label,
    this.size,
  });

  final String label;
  final SeedMenuSize? size;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final _SeedMenuInteractionScope? scope =
        _SeedMenuInteractionScope.maybeOf(context);
    final SeedMenuSize resolvedSize = size != null
        ? _resolveMenuSize(size!, context)
        : (scope?.resolvedSize ?? SeedMenuSize.medium);
    final _SeedMenuMetrics metrics = _SeedMenuMetrics.resolve(resolvedSize);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _menuGroupLabelPaddingX,
        vertical: metrics.groupLabelPaddingY,
      ),
      child: Text(
        label,
        style: SeedTypography.fromScale(
          metrics.groupLabelScale,
          weight: metrics.groupLabelWeight,
        ).copyWith(color: colors.fgNeutralSubtle),
      ),
    );
  }
}

class SeedMenuGroup extends StatelessWidget {
  const SeedMenuGroup({
    super.key,
    this.label,
    required this.children,
    this.size,
  });

  final String? label;
  final List<Widget> children;
  final SeedMenuSize? size;

  @override
  Widget build(BuildContext context) {
    final _SeedMenuInteractionScope? scope =
        _SeedMenuInteractionScope.maybeOf(context);
    final SeedMenuSize resolvedSize = size != null
        ? _resolveMenuSize(size!, context)
        : (scope?.resolvedSize ?? SeedMenuSize.medium);
    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (label != null)
          ExcludeSemantics(
            child: SeedMenuGroupLabel(
              label: label!,
              size: resolvedSize,
            ),
          ),
        ...children,
      ],
    );
    if (label == null) {
      return column;
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: column,
    );
  }
}

class SeedMenuItem extends StatefulWidget {
  const SeedMenuItem({
    super.key,
    required this.label,
    this.description,
    this.prefixIcon,
    this.suffixIcon,
    this.tone = SeedMenuTone.neutral,
    this.enabled = true,
    this.selected = false,
    this.onTap,
    this.value,
    this.semanticLabel,
    this.typeaheadLabel,
    this.focusNode,
    this.autofocus = false,
    this.size,
  });

  final String label;
  final String? description;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final SeedMenuTone tone;
  final bool enabled;
  final bool selected;
  final VoidCallback? onTap;
  final Object? value;
  final String? semanticLabel;
  final String? typeaheadLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final SeedMenuSize? size;

  @override
  State<SeedMenuItem> createState() => _SeedMenuItemState();
}

class _SeedMenuItemState extends State<SeedMenuItem> {
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  _SeedMenuItemEntry? _entry;
  _SeedMenuNavigationController? _hostController;
  _SeedMenuInteractionScope? _scope;
  bool _pressed = false;
  bool _hovered = false;
  double _pressedScale = SeedMotion.pressScale;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_handleFocusChanged);
    _entry = _SeedMenuItemEntry(
      focusNode: _focusNode,
      label: widget.label,
      typeaheadLabel: widget.typeaheadLabel ?? widget.label,
      enabled: widget.enabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final _SeedMenuInteractionScope? nextScope =
        _SeedMenuInteractionScope.maybeOf(context);
    if (nextScope != _scope) {
      if (_hostController != null && _entry != null) {
        _hostController!.remove(_entry!);
      }
      _scope = nextScope;
      _hostController = nextScope?.navigationController;
      if (_hostController != null && _entry != null) {
        _hostController!.add(_entry!);
      }
    }
  }

  @override
  void didUpdateWidget(covariant SeedMenuItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_handleFocusChanged);
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _focusNode = widget.focusNode ?? FocusNode();
      _ownsFocusNode = widget.focusNode == null;
      _focusNode.addListener(_handleFocusChanged);
      _entry?.focusNode = _focusNode;
    }
    _entry?.label = widget.label;
    _entry?.typeaheadLabel = widget.typeaheadLabel ?? widget.label;
    _entry?.enabled = widget.enabled;
    if (!widget.enabled) {
      _hovered = false;
      _pressed = false;
    }
  }

  void _handleFocusChanged() {
    if (!_focusNode.hasFocus) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (Scrollable.maybeOf(context) != null) {
        Scrollable.ensureVisible(
          context,
          duration: Duration.zero,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  void _handlePressStateChanged(bool pressed) {
    if (!mounted) {
      return;
    }
    double scale = 1;
    if (pressed && !MediaQuery.disableAnimationsOf(context)) {
      final RenderObject? renderObject = context.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        scale = SeedMotion.scaleForSize(renderObject.size);
      } else {
        scale = SeedMotion.pressScale;
      }
    }
    setState(() {
      _pressed = pressed;
      _pressedScale = scale;
    });
  }

  void _handleHoverChanged(bool hovered) {
    if (!widget.enabled || _hovered == hovered) {
      return;
    }
    setState(() => _hovered = hovered);
  }

  void _handleTap() {
    widget.onTap?.call();
    _scope?.onItemTap?.call(widget.value);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    if (_hostController != null && _entry != null) {
      _hostController!.remove(_entry!);
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedMenuInteractionScope? scope =
        _SeedMenuInteractionScope.maybeOf(context);
    final SeedMenuSize resolvedSize = widget.size != null
        ? _resolveMenuSize(widget.size!, context)
        : (scope?.resolvedSize ?? SeedMenuSize.medium);
    final _SeedMenuMetrics metrics = _SeedMenuMetrics.resolve(resolvedSize);
    final bool interactive = widget.enabled;
    final Color toneColor = !interactive
        ? colors.fgDisabled
        : widget.tone == SeedMenuTone.critical
            ? colors.fgCritical
            : colors.fgNeutral;
    final Color descriptionColor =
        interactive ? colors.fgNeutralSubtle : colors.fgDisabled;
    final bool highlighted = interactive && (_pressed || _hovered);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double targetScale = _pressed && !reduceMotion ? _pressedScale : 1;

    final Widget row = Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (widget.prefixIcon != null) ...<Widget>[
          SizedBox(
            width: metrics.prefixIconSize,
            height: metrics.prefixIconSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  color: toneColor,
                  size: metrics.prefixIconSize,
                ),
                child: widget.prefixIcon!,
              ),
            ),
          ),
          SizedBox(width: metrics.itemGap),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.label,
                style: SeedTypography.fromScale(
                  metrics.labelScale,
                  weight: SeedTypography.regular,
                ).copyWith(color: toneColor),
              ),
              if (widget.description != null) ...<Widget>[
                const SizedBox(height: _menuBodyGap),
                Text(
                  widget.description!,
                  style: SeedTypography.fromScale(
                    metrics.descriptionScale,
                    weight: SeedTypography.regular,
                  ).copyWith(color: descriptionColor),
                ),
              ],
            ],
          ),
        ),
        if (widget.suffixIcon != null) ...<Widget>[
          SizedBox(width: metrics.itemGap),
          SizedBox(
            width: metrics.suffixIconSize,
            height: metrics.suffixIconSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  color: toneColor,
                  size: metrics.suffixIconSize,
                ),
                child: widget.suffixIcon!,
              ),
            ),
          ),
        ],
      ],
    );

    final Widget scaledRow = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: targetScale),
      duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: row,
    );

    final Widget surface = MouseRegion(
      onEnter: interactive ? (_) => _handleHoverChanged(true) : null,
      onExit: interactive ? (_) => _handleHoverChanged(false) : null,
      child: SeedPressSurface(
        onTap: interactive ? _handleTap : null,
        enabled: interactive,
        scaleOnPress: false,
        backgroundColor:
            highlighted ? colors.bgTransparentPressed : colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r3),
        padding: EdgeInsets.symmetric(
          horizontal: _menuItemInnerPaddingX,
          vertical: metrics.itemPaddingY,
        ),
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        cursor: interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onPressStateChanged: _handlePressStateChanged,
        child: scaledRow,
      ),
    );

    Widget result = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _menuItemMarginX),
      child: surface,
    );
    if (widget.selected) {
      result = Semantics(selected: true, child: result);
    }
    return result;
  }
}

class SeedMenu extends StatefulWidget {
  const SeedMenu({
    super.key,
    required this.trigger,
    required this.groups,
    this.size = SeedMenuSize.medium,
    this.placement = SeedMenuPlacement.bottom,
    this.matchReferenceWidth = false,
    this.open,
    this.initialOpen = false,
    this.onOpenChange,
    this.enabled = true,
    this.closeOnOutsidePress = true,
    this.closeOnEscape = true,
    this.gutter = _menuDefaultGutter,
    this.overflowPadding = _menuDefaultOverflowPadding,
    this.maxHeight = _menuDefaultMaxHeight,
    this.width,
    this.semanticLabel,
    this.triggerSemanticLabel,
  })  : assert(width == null || width > 0, 'width must be greater than zero.'),
        assert(maxHeight > 0, 'maxHeight must be greater than zero.'),
        assert(gutter >= 0, 'gutter must not be negative.'),
        assert(overflowPadding >= 0, 'overflowPadding must not be negative.');

  final Widget trigger;
  final List<Widget> groups;
  final SeedMenuSize size;
  final SeedMenuPlacement placement;
  final bool matchReferenceWidth;
  final bool? open;
  final bool initialOpen;
  final SeedMenuOpenChangeCallback? onOpenChange;
  final bool enabled;
  final bool closeOnOutsidePress;
  final bool closeOnEscape;
  final double gutter;
  final double overflowPadding;
  final double maxHeight;
  final double? width;
  final String? semanticLabel;
  final String? triggerSemanticLabel;

  @override
  State<SeedMenu> createState() => _SeedMenuState();
}

class _SeedMenuState extends State<SeedMenu> {
  final GlobalKey _triggerKey = GlobalKey();
  final FocusNode _triggerFocusNode = FocusNode();
  final Object _tapRegionGroup = Object();
  late bool _uncontrolledOpen;
  OverlayEntry? _overlayEntry;
  GlobalKey<_SeedMenuOverlayHostState>? _overlayKey;
  _SeedMenuInitialFocus _nextInitialFocus = _SeedMenuInitialFocus.none;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.initialOpen;
    if (_isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen) {
          _showOverlay();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant SeedMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool wasOpen = oldWidget.open ?? _uncontrolledOpen;
    final bool nowOpen = _isOpen;
    if (wasOpen != nowOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (_isOpen) {
          _showOverlay();
        } else {
          _nextInitialFocus = _SeedMenuInitialFocus.none;
          _hideOverlay();
        }
      });
    } else if (nowOpen && _overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  Rect _anchorRectFor(OverlayState overlay) {
    final RenderObject? overlayObject = overlay.context.findRenderObject();
    final RenderBox? triggerBox =
        _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (triggerBox == null || !triggerBox.hasSize) {
      final Size screen = MediaQuery.sizeOf(context);
      return Rect.fromCenter(
        center: Offset(screen.width / 2, screen.height / 2),
        width: 0,
        height: 0,
      );
    }
    final Offset globalOffset = triggerBox.localToGlobal(Offset.zero);
    final Offset localOffset = overlayObject is RenderBox
        ? overlayObject.globalToLocal(globalOffset)
        : globalOffset;
    return localOffset & triggerBox.size;
  }

  void _showOverlay() {
    if (!mounted || !widget.enabled) {
      return;
    }
    final _SeedMenuInitialFocus initialFocus = _nextInitialFocus;
    _nextInitialFocus = _SeedMenuInitialFocus.none;
    if (_overlayEntry != null) {
      final OverlayEntry oldEntry = _overlayEntry!;
      _overlayEntry = null;
      _overlayKey = null;
      if (oldEntry.mounted) {
        oldEntry.remove();
      }
    }
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final GlobalKey<_SeedMenuOverlayHostState> key =
        GlobalKey<_SeedMenuOverlayHostState>();
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        final SeedMenuSize resolvedSize =
            _resolveMenuSize(widget.size, overlayContext);
        final _SeedMenuMetrics metrics = _SeedMenuMetrics.resolve(resolvedSize);
        return _SeedMenuOverlayHost(
          key: key,
          anchorRect: _anchorRectFor(overlay),
          resolvedSize: resolvedSize,
          placement: widget.placement,
          gutter: widget.gutter,
          overflowPadding: widget.overflowPadding,
          maxHeight: widget.maxHeight,
          preferredWidth: widget.width ?? metrics.width,
          matchReferenceWidth: widget.matchReferenceWidth,
          groups: widget.groups,
          semanticLabel: widget.semanticLabel,
          allowOutsideDismiss: widget.closeOnOutsidePress,
          allowEscape: widget.closeOnEscape,
          initialFocus: initialFocus,
          tapRegionGroup: _tapRegionGroup,
          onOutsidePress: () =>
              _requestClose(SeedMenuOpenChangeReason.interactOutside),
          onDismiss: _requestClose,
          onItemTap: (_) => _requestClose(SeedMenuOpenChangeReason.itemClick),
        );
      },
    );
    _overlayEntry = entry;
    _overlayKey = key;
    overlay.insert(entry);
  }

  void _hideOverlay() {
    final OverlayEntry? entry = _overlayEntry;
    if (entry == null) {
      return;
    }
    final GlobalKey<_SeedMenuOverlayHostState>? key = _overlayKey;
    final _SeedMenuOverlayHostState? overlayState = key?.currentState;
    void removeEntry() {
      if (_overlayEntry != entry) {
        return;
      }
      _overlayEntry = null;
      _overlayKey = null;
      if (entry.mounted) {
        entry.remove();
      }
      if (mounted && _triggerFocusNode.context != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isOpen && _triggerFocusNode.context != null) {
            _triggerFocusNode.requestFocus();
          }
        });
      }
    }

    if (overlayState != null) {
      overlayState.close(removeEntry);
    } else {
      removeEntry();
    }
  }

  void _requestClose(SeedMenuOpenChangeReason reason) {
    if (!mounted) {
      return;
    }
    if (reason == SeedMenuOpenChangeReason.interactOutside &&
        !widget.closeOnOutsidePress) {
      return;
    }
    if (reason == SeedMenuOpenChangeReason.escapeKeyDown &&
        !widget.closeOnEscape) {
      return;
    }
    _setOpen(false, reason);
  }

  void _setOpen(bool next, SeedMenuOpenChangeReason reason) {
    if (!mounted || next == _isOpen) {
      return;
    }
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
      widget.onOpenChange?.call(next, reason);
      if (next) {
        _showOverlay();
      } else {
        _hideOverlay();
      }
      return;
    }
    widget.onOpenChange?.call(next, reason);
  }

  void _toggleFromTrigger({
    _SeedMenuInitialFocus initialFocus = _SeedMenuInitialFocus.none,
  }) {
    if (!widget.enabled) {
      return;
    }
    if (_isOpen) {
      _nextInitialFocus = _SeedMenuInitialFocus.none;
      _setOpen(false, SeedMenuOpenChangeReason.trigger);
    } else {
      _nextInitialFocus = initialFocus;
      _setOpen(true, SeedMenuOpenChangeReason.trigger);
    }
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (_isOpen) {
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) {
        _toggleFromTrigger(initialFocus: _SeedMenuInitialFocus.first);
      }
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent) {
      if (key == LogicalKeyboardKey.arrowDown) {
        _toggleFromTrigger(initialFocus: _SeedMenuInitialFocus.first);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _toggleFromTrigger(initialFocus: _SeedMenuInitialFocus.last);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    final OverlayEntry? entry = _overlayEntry;
    _overlayEntry = null;
    _overlayKey = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
    _triggerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool open = _isOpen;
    return Focus(
      canRequestFocus: false,
      onKeyEvent: _handleTriggerKeyEvent,
      child: Semantics(
        expanded: open,
        child: TapRegion(
          groupId: _tapRegionGroup,
          child: SeedPressSurface(
            onTap: widget.enabled ? _toggleFromTrigger : null,
            enabled: widget.enabled,
            scaleOnPress: false,
            backgroundColor: colors.bgTransparent,
            pressedBackgroundColor: colors.bgTransparent,
            focusNode: _triggerFocusNode,
            isButton: true,
            semanticLabel: widget.triggerSemanticLabel,
            cursor: widget.enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.forbidden,
            child: KeyedSubtree(
              key: _triggerKey,
              child: widget.trigger,
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showSeedMenu<T>({
  required BuildContext context,
  required List<Widget> groups,
  SeedMenuSize size = SeedMenuSize.medium,
  SeedMenuPlacement placement = SeedMenuPlacement.bottom,
  bool matchReferenceWidth = false,
  double gutter = _menuDefaultGutter,
  double overflowPadding = _menuDefaultOverflowPadding,
  double maxHeight = _menuDefaultMaxHeight,
  double? width,
  String? semanticLabel,
  bool barrierDismissible = true,
}) {
  assert(width == null || width > 0, 'width must be greater than zero.');
  assert(maxHeight > 0, 'maxHeight must be greater than zero.');
  assert(gutter >= 0, 'gutter must not be negative.');
  assert(overflowPadding >= 0, 'overflowPadding must not be negative.');
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final Completer<T?> completer = Completer<T?>();
  final RenderObject? overlayObject = overlay.context.findRenderObject();
  final RenderBox? anchorBox = context.findRenderObject() as RenderBox?;
  Rect anchorRect;
  if (anchorBox != null && anchorBox.hasSize) {
    final Offset globalOffset = anchorBox.localToGlobal(Offset.zero);
    final Offset localOffset = overlayObject is RenderBox
        ? overlayObject.globalToLocal(globalOffset)
        : globalOffset;
    anchorRect = localOffset & anchorBox.size;
  } else {
    final Size screen = MediaQuery.sizeOf(context);
    anchorRect = Rect.fromCenter(
      center: Offset(screen.width / 2, screen.height / 2),
      width: 0,
      height: 0,
    );
  }
  final SeedMenuSize resolvedSize = _resolveMenuSize(size, context);
  final _SeedMenuMetrics metrics = _SeedMenuMetrics.resolve(resolvedSize);
  final GlobalKey<_SeedMenuOverlayHostState> key =
      GlobalKey<_SeedMenuOverlayHostState>();
  final Object tapRegionGroup = Object();
  bool closed = false;
  late OverlayEntry entry;

  void complete(T? value) {
    if (closed) {
      return;
    }
    closed = true;
    if (entry.mounted) {
      entry.remove();
    }
    if (!completer.isCompleted) {
      completer.complete(value);
    }
  }

  entry = OverlayEntry(
    builder: (BuildContext overlayContext) {
      return _SeedMenuOverlayHost(
        key: key,
        anchorRect: anchorRect,
        resolvedSize: resolvedSize,
        placement: placement,
        gutter: gutter,
        overflowPadding: overflowPadding,
        maxHeight: maxHeight,
        preferredWidth: width ?? metrics.width,
        matchReferenceWidth: matchReferenceWidth,
        groups: groups,
        semanticLabel: semanticLabel,
        allowOutsideDismiss: barrierDismissible,
        allowEscape: barrierDismissible,
        initialFocus: _SeedMenuInitialFocus.none,
        tapRegionGroup: tapRegionGroup,
        onOutsidePress: () {
          if (barrierDismissible) {
            complete(null);
          }
        },
        onDismiss: (SeedMenuOpenChangeReason reason) {
          if (reason == SeedMenuOpenChangeReason.escapeKeyDown &&
              !barrierDismissible) {
            return;
          }
          complete(null);
        },
        onItemTap: (Object? value) {
          complete(value is T ? value : null);
        },
      );
    },
  );
  overlay.insert(entry);
  return completer.future;
}

class _SeedMenuOverlayHost extends StatefulWidget {
  const _SeedMenuOverlayHost({
    super.key,
    required this.anchorRect,
    required this.resolvedSize,
    required this.placement,
    required this.gutter,
    required this.overflowPadding,
    required this.maxHeight,
    required this.preferredWidth,
    required this.matchReferenceWidth,
    required this.groups,
    required this.semanticLabel,
    required this.allowOutsideDismiss,
    required this.allowEscape,
    required this.initialFocus,
    required this.tapRegionGroup,
    required this.onOutsidePress,
    required this.onDismiss,
    required this.onItemTap,
  });

  final Rect anchorRect;
  final SeedMenuSize resolvedSize;
  final SeedMenuPlacement placement;
  final double gutter;
  final double overflowPadding;
  final double maxHeight;
  final double preferredWidth;
  final bool matchReferenceWidth;
  final List<Widget> groups;
  final String? semanticLabel;
  final bool allowOutsideDismiss;
  final bool allowEscape;
  final _SeedMenuInitialFocus initialFocus;
  final Object tapRegionGroup;
  final VoidCallback onOutsidePress;
  final ValueChanged<SeedMenuOpenChangeReason> onDismiss;
  final ValueChanged<Object?> onItemTap;

  @override
  State<_SeedMenuOverlayHost> createState() => _SeedMenuOverlayHostState();
}

class _SeedMenuOverlayHostState extends State<_SeedMenuOverlayHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  bool _started = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      reverseDuration: SeedMotion.d2,
    );
    _curve = CurvedAnimation(
      parent: _controller,
      curve: SeedMotion.enter,
      reverseCurve: SeedMotion.exit,
    );
    HardwareKeyboard.instance.addHandler(_handleHardwareKeyEvent);
  }

  bool _handleHardwareKeyEvent(KeyEvent event) {
    if (!widget.allowEscape) {
      return false;
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDismiss(SeedMenuOpenChangeReason.escapeKeyDown);
      return true;
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    }
  }

  void close(VoidCallback onClosed) {
    if (_closing) {
      return;
    }
    _closing = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onClosed());
      return;
    }
    _controller.reverse().whenComplete(() {
      if (mounted) {
        onClosed();
      }
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKeyEvent);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  Alignment _originAlignment(SeedMenuPlacement placement) {
    switch (placement) {
      case SeedMenuPlacement.topStart:
        return Alignment.bottomLeft;
      case SeedMenuPlacement.top:
        return Alignment.bottomCenter;
      case SeedMenuPlacement.topEnd:
        return Alignment.bottomRight;
      case SeedMenuPlacement.leftStart:
        return Alignment.topRight;
      case SeedMenuPlacement.left:
        return Alignment.centerRight;
      case SeedMenuPlacement.leftEnd:
        return Alignment.bottomRight;
      case SeedMenuPlacement.rightStart:
        return Alignment.topLeft;
      case SeedMenuPlacement.right:
        return Alignment.centerLeft;
      case SeedMenuPlacement.rightEnd:
        return Alignment.bottomLeft;
      case SeedMenuPlacement.bottomStart:
        return Alignment.topLeft;
      case SeedMenuPlacement.bottom:
        return Alignment.topCenter;
      case SeedMenuPlacement.bottomEnd:
        return Alignment.topRight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final Alignment origin = _originAlignment(widget.placement);
    final Widget panel = _SeedMenuPanel(
      groups: widget.groups,
      resolvedSize: widget.resolvedSize,
      semanticLabel: widget.semanticLabel,
      initialFocus: widget.initialFocus,
      onDismiss: (SeedMenuOpenChangeReason reason) {
        if (reason == SeedMenuOpenChangeReason.escapeKeyDown &&
            !widget.allowEscape) {
          return;
        }
        widget.onDismiss(reason);
      },
      onItemTap: widget.onItemTap,
    );
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CustomSingleChildLayout(
          delegate: _SeedMenuLayoutDelegate(
            anchorRect: widget.anchorRect,
            placement: widget.placement,
            gutter: widget.gutter,
            overflowPadding: widget.overflowPadding,
            safeInsets: media.padding,
            preferredWidth: widget.preferredWidth,
            matchReferenceWidth: widget.matchReferenceWidth,
            maxHeight: widget.maxHeight,
          ),
          child: TapRegion(
            groupId: widget.tapRegionGroup,
            onTapOutside: widget.allowOutsideDismiss
                ? (PointerDownEvent event) => widget.onOutsidePress()
                : null,
            child: AnimatedBuilder(
              animation: _curve,
              builder: (BuildContext context, Widget? child) {
                final double progress = _curve.value.clamp(0.0, 1.0);
                return Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: _menuEnterScale + (1 - _menuEnterScale) * progress,
                    alignment: origin,
                    child: child,
                  ),
                );
              },
              child: panel,
            ),
          ),
        ),
      ],
    );
  }
}

class _SeedMenuPanel extends StatefulWidget {
  const _SeedMenuPanel({
    required this.groups,
    required this.resolvedSize,
    required this.semanticLabel,
    required this.initialFocus,
    required this.onDismiss,
    required this.onItemTap,
  });

  final List<Widget> groups;
  final SeedMenuSize resolvedSize;
  final String? semanticLabel;
  final _SeedMenuInitialFocus initialFocus;
  final ValueChanged<SeedMenuOpenChangeReason> onDismiss;
  final ValueChanged<Object?> onItemTap;

  @override
  State<_SeedMenuPanel> createState() => _SeedMenuPanelState();
}

class _SeedMenuPanelState extends State<_SeedMenuPanel> {
  final _SeedMenuNavigationController _navigationController =
      _SeedMenuNavigationController();
  final FocusNode _panelFocusNode = FocusNode(debugLabel: 'SeedMenu');
  String _typeaheadBuffer = '';
  Timer? _typeaheadResetTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      switch (widget.initialFocus) {
        case _SeedMenuInitialFocus.first:
          _navigationController.focusFirst();
        case _SeedMenuInitialFocus.last:
          _navigationController.focusBoundary(first: false);
        case _SeedMenuInitialFocus.none:
          _panelFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _typeaheadResetTimer?.cancel();
    _panelFocusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      return _navigationController.move(1)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      return _navigationController.move(-1)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.home) {
      return _navigationController.focusBoundary(first: true)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.end) {
      return _navigationController.focusBoundary(first: false)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (event is KeyDownEvent &&
        !HardwareKeyboard.instance.isControlPressed &&
        !HardwareKeyboard.instance.isMetaPressed &&
        !HardwareKeyboard.instance.isAltPressed) {
      final String? character = event.character;
      if (character != null &&
          character.isNotEmpty &&
          character != ' ' &&
          character != '\n') {
        _typeaheadBuffer += character;
        _typeaheadResetTimer?.cancel();
        _typeaheadResetTimer = Timer(const Duration(milliseconds: 750), () {
          _typeaheadBuffer = '';
        });
        if (_navigationController.focusMatching(_typeaheadBuffer)) {
          return KeyEventResult.handled;
        }
        _typeaheadBuffer = character;
        if (_navigationController.focusMatching(_typeaheadBuffer)) {
          return KeyEventResult.handled;
        }
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final ThemeData theme = Theme.of(context);
    final Color shadowColor = theme.brightness == Brightness.dark
        ? _menuDarkShadowColor
        : _menuLightShadowColor;
    final List<Widget> children = <Widget>[];
    for (int index = 0; index < widget.groups.length; index++) {
      if (index > 0) {
        children.add(const SizedBox(height: _menuGap));
        children.add(
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: _menuDividerMarginX),
            child: SizedBox(
              height: _menuDividerHeight,
              child: ColoredBox(color: colors.strokeNeutralMuted),
            ),
          ),
        );
        children.add(const SizedBox(height: _menuGap));
      }
      children.add(widget.groups[index]);
    }
    final Widget scrollArea = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: _menuPaddingY),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    return Focus(
      focusNode: _panelFocusNode,
      canRequestFocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.menu,
        label: widget.semanticLabel,
        child: _SeedMenuInteractionScope(
          resolvedSize: widget.resolvedSize,
          navigationController: _navigationController,
          onItemTap: widget.onItemTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radii.r5),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: shadowColor,
                  offset: const Offset(0, _menuShadowOffsetY),
                  blurRadius: _menuShadowBlur,
                ),
              ],
            ),
            child: Material(
              color: colors.bgLayerFloating,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radii.r5),
              ),
              child: scrollArea,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedMenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _SeedMenuLayoutDelegate({
    required this.anchorRect,
    required this.placement,
    required this.gutter,
    required this.overflowPadding,
    required this.safeInsets,
    required this.preferredWidth,
    required this.matchReferenceWidth,
    required this.maxHeight,
  });

  final Rect anchorRect;
  final SeedMenuPlacement placement;
  final double gutter;
  final double overflowPadding;
  final EdgeInsets safeInsets;
  final double preferredWidth;
  final bool matchReferenceWidth;
  final double maxHeight;

  _SeedMenuSide get _side {
    switch (placement) {
      case SeedMenuPlacement.topStart:
      case SeedMenuPlacement.top:
      case SeedMenuPlacement.topEnd:
        return _SeedMenuSide.top;
      case SeedMenuPlacement.leftStart:
      case SeedMenuPlacement.left:
      case SeedMenuPlacement.leftEnd:
        return _SeedMenuSide.left;
      case SeedMenuPlacement.rightStart:
      case SeedMenuPlacement.right:
      case SeedMenuPlacement.rightEnd:
        return _SeedMenuSide.right;
      case SeedMenuPlacement.bottomStart:
      case SeedMenuPlacement.bottom:
      case SeedMenuPlacement.bottomEnd:
        return _SeedMenuSide.bottom;
    }
  }

  _SeedMenuAlign get _align {
    switch (placement) {
      case SeedMenuPlacement.topStart:
      case SeedMenuPlacement.bottomStart:
      case SeedMenuPlacement.leftStart:
      case SeedMenuPlacement.rightStart:
        return _SeedMenuAlign.start;
      case SeedMenuPlacement.top:
      case SeedMenuPlacement.bottom:
      case SeedMenuPlacement.left:
      case SeedMenuPlacement.right:
        return _SeedMenuAlign.center;
      case SeedMenuPlacement.topEnd:
      case SeedMenuPlacement.bottomEnd:
      case SeedMenuPlacement.leftEnd:
      case SeedMenuPlacement.rightEnd:
        return _SeedMenuAlign.end;
    }
  }

  Rect _bounds(Size size) {
    final double left = safeInsets.left + overflowPadding;
    final double top = safeInsets.top + overflowPadding;
    final double right =
        math.max(left, size.width - safeInsets.right - overflowPadding);
    final double bottom =
        math.max(top, size.height - safeInsets.bottom - overflowPadding);
    return Rect.fromLTRB(left, top, right, bottom);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final Size size = constraints.biggest;
    final Rect bounds = _bounds(size);
    final double availableWidth = math.max(0, bounds.width);
    final double availableHeight = math.max(0, bounds.height);
    final double requestedWidth =
        matchReferenceWidth ? anchorRect.width : preferredWidth;
    final double resolvedWidth =
        math.max(0, math.min(requestedWidth, availableWidth));
    final double resolvedMaxHeight = math.min(maxHeight, availableHeight);
    return BoxConstraints(
      minWidth: resolvedWidth,
      maxWidth: resolvedWidth,
      maxHeight: resolvedMaxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Rect bounds = _bounds(size);
    final double width = childSize.width;
    final double height = childSize.height;
    final _SeedMenuSide preferredSide = _side;
    _SeedMenuSide side = preferredSide;
    if (preferredSide == _SeedMenuSide.bottom ||
        preferredSide == _SeedMenuSide.top) {
      final double spaceBottom = bounds.bottom - (anchorRect.bottom + gutter);
      final double spaceTop = (anchorRect.top - gutter) - bounds.top;
      bool fitsBottom() => anchorRect.bottom + gutter + height <= bounds.bottom;
      bool fitsTop() => anchorRect.top - gutter - height >= bounds.top;
      if (preferredSide == _SeedMenuSide.bottom) {
        if (!fitsBottom() && (fitsTop() || spaceTop > spaceBottom)) {
          side = _SeedMenuSide.top;
        }
      } else {
        if (!fitsTop() && (fitsBottom() || spaceBottom > spaceTop)) {
          side = _SeedMenuSide.bottom;
        }
      }
    } else {
      final double spaceRight = bounds.right - (anchorRect.right + gutter);
      final double spaceLeft = (anchorRect.left - gutter) - bounds.left;
      bool fitsRight() => anchorRect.right + gutter + width <= bounds.right;
      bool fitsLeft() => anchorRect.left - gutter - width >= bounds.left;
      if (preferredSide == _SeedMenuSide.right) {
        if (!fitsRight() && (fitsLeft() || spaceLeft > spaceRight)) {
          side = _SeedMenuSide.left;
        }
      } else {
        if (!fitsLeft() && (fitsRight() || spaceRight > spaceLeft)) {
          side = _SeedMenuSide.right;
        }
      }
    }

    double x;
    double y;
    switch (side) {
      case _SeedMenuSide.bottom:
        y = anchorRect.bottom + gutter;
        x = _horizontalForAlign(width);
      case _SeedMenuSide.top:
        y = anchorRect.top - gutter - height;
        x = _horizontalForAlign(width);
      case _SeedMenuSide.right:
        x = anchorRect.right + gutter;
        y = _verticalForAlign(height);
      case _SeedMenuSide.left:
        x = anchorRect.left - gutter - width;
        y = _verticalForAlign(height);
    }
    final double maxX = math.max(bounds.left, bounds.right - width);
    final double maxY = math.max(bounds.top, bounds.bottom - height);
    x = x.clamp(bounds.left, maxX).toDouble();
    y = y.clamp(bounds.top, maxY).toDouble();
    return Offset(x, y);
  }

  double _horizontalForAlign(double width) {
    switch (_align) {
      case _SeedMenuAlign.start:
        return anchorRect.left;
      case _SeedMenuAlign.center:
        return anchorRect.center.dx - width / 2;
      case _SeedMenuAlign.end:
        return anchorRect.right - width;
    }
  }

  double _verticalForAlign(double height) {
    switch (_align) {
      case _SeedMenuAlign.start:
        return anchorRect.top;
      case _SeedMenuAlign.center:
        return anchorRect.center.dy - height / 2;
      case _SeedMenuAlign.end:
        return anchorRect.bottom - height;
    }
  }

  @override
  bool shouldRelayout(covariant _SeedMenuLayoutDelegate oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        placement != oldDelegate.placement ||
        gutter != oldDelegate.gutter ||
        overflowPadding != oldDelegate.overflowPadding ||
        safeInsets != oldDelegate.safeInsets ||
        preferredWidth != oldDelegate.preferredWidth ||
        matchReferenceWidth != oldDelegate.matchReferenceWidth ||
        maxHeight != oldDelegate.maxHeight;
  }
}
