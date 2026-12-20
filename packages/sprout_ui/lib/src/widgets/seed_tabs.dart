import 'package:flutter/services.dart'
    show KeyDownEvent, KeyRepeatEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedTabsVariant { line, chip }

enum SeedTabsChipVariant { neutralSolid, neutralOutline }

enum SeedTabsSize { small, medium, large }

enum SeedTabsTriggerLayout { fill, hug }

enum SeedTabsTone { layer, transparent }

const double _dimensionX0_5 = 2;
const double _dimensionX1_5 = 6;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _dimensionX4 = 16;
const double _dimensionX12 = 48;
const double _dimensionX13 = 52;
const double _indicatorHeight = 2;
const double _globalGutter = _dimensionX4;
const double _tabBorderWidth = 1;
const double _notificationDotSize = 6;
const double _chipDisabledOpacity = 0.5;
const ValueKey<String> _indicatorKey = ValueKey<String>('seed_tabs_indicator');

class SeedTabs extends StatefulWidget {
  const SeedTabs({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.variant = SeedTabsVariant.line,
    this.chipVariant = SeedTabsChipVariant.neutralSolid,
    this.size,
    this.triggerLayout = SeedTabsTriggerLayout.fill,
    this.tone = SeedTabsTone.layer,
    this.semanticLabel,
    required this.children,
  }) : assert(
          size == null ||
              (variant == SeedTabsVariant.chip
                  ? size != SeedTabsSize.small
                  : size != SeedTabsSize.large),
          variant == SeedTabsVariant.chip
              ? 'Chip tabs support medium and large sizes.'
              : 'Line tabs support small and medium sizes.',
        );

  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final SeedTabsVariant variant;
  final SeedTabsChipVariant chipVariant;
  final SeedTabsSize? size;
  final SeedTabsTriggerLayout triggerLayout;
  final SeedTabsTone tone;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<SeedTabs> createState() => _SeedTabsState();
}

class _SeedTabsState extends State<SeedTabs> {
  late String? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(covariant SeedTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != null) {
      _uncontrolledValue = widget.value;
    }
  }

  String? get _resolvedValue => widget.value ?? _uncontrolledValue;

  void _selectValue(String next) {
    if (next == _resolvedValue) {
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
    final bool isChip = widget.variant == SeedTabsVariant.chip;
    final SeedTabsSize requested =
        widget.size ?? (isChip ? SeedTabsSize.medium : SeedTabsSize.small);
    final SeedTabsSize resolvedSize;
    if (isChip) {
      resolvedSize =
          requested == SeedTabsSize.small ? SeedTabsSize.medium : requested;
    } else {
      resolvedSize =
          requested == SeedTabsSize.large ? SeedTabsSize.medium : requested;
    }

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widget.children,
    );
    if (widget.semanticLabel != null) {
      content = Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: content,
      );
    }

    return _SeedTabsScope(
      value: _resolvedValue,
      select: _selectValue,
      variant: widget.variant,
      chipVariant: widget.chipVariant,
      size: resolvedSize,
      triggerLayout: widget.triggerLayout,
      tone: widget.tone,
      child: content,
    );
  }
}

class _SeedTabsScope extends InheritedWidget {
  const _SeedTabsScope({
    required this.value,
    required this.select,
    required this.variant,
    required this.chipVariant,
    required this.size,
    required this.triggerLayout,
    required this.tone,
    required super.child,
  });

  final String? value;
  final ValueChanged<String> select;
  final SeedTabsVariant variant;
  final SeedTabsChipVariant chipVariant;
  final SeedTabsSize size;
  final SeedTabsTriggerLayout triggerLayout;
  final SeedTabsTone tone;

  static _SeedTabsScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedTabsScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedTabsScope oldWidget) {
    return value != oldWidget.value ||
        select != oldWidget.select ||
        variant != oldWidget.variant ||
        chipVariant != oldWidget.chipVariant ||
        size != oldWidget.size ||
        triggerLayout != oldWidget.triggerLayout ||
        tone != oldWidget.tone;
  }
}

class SeedTabList extends StatefulWidget {
  const SeedTabList({
    super.key,
    required this.tabs,
    this.scrollController,
    this.semanticLabel,
  });

  final List<SeedTab> tabs;
  final ScrollController? scrollController;
  final String? semanticLabel;

  @override
  State<SeedTabList> createState() => _SeedTabListState();
}

class _SeedTabListState extends State<SeedTabList> {
  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _tabKeys = <String, GlobalKey>{};
  final Map<String, FocusNode> _internalFocusNodes = <String, FocusNode>{};
  final Map<String, FocusNode> _attachedFocusNodes = <String, FocusNode>{};
  final Map<String, VoidCallback> _focusListeners = <String, VoidCallback>{};

  ScrollController? _internalScrollController;
  ScrollController? _listeningController;
  String? _focusedValue;
  String? _currentSelectedValue;
  String? _lastEnsuredValue;
  ValueChanged<String>? _scopeSelect;
  bool _currentIsChip = false;
  bool _usesScroll = false;
  Rect? _indicatorRect;
  bool _measureScheduled = false;

  ScrollController get _effectiveController =>
      widget.scrollController ?? _internalScrollController!;

  @override
  void initState() {
    super.initState();
    if (widget.scrollController == null) {
      _internalScrollController = ScrollController();
    }
    _attachScrollController();
    _syncTabResources();
  }

  @override
  void didUpdateWidget(covariant SeedTabList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool controllerChanged =
        oldWidget.scrollController != widget.scrollController;
    if (controllerChanged) {
      _listeningController?.removeListener(_handleScroll);
      _listeningController = null;
      if (oldWidget.scrollController == null &&
          widget.scrollController != null) {
        _internalScrollController?.dispose();
        _internalScrollController = null;
      } else if (oldWidget.scrollController != null &&
          widget.scrollController == null) {
        _internalScrollController = ScrollController();
      }
      _attachScrollController();
    }
    _syncTabResources();
  }

  @override
  void dispose() {
    _listeningController?.removeListener(_handleScroll);
    _listeningController = null;
    _internalScrollController?.dispose();
    _internalScrollController = null;
    for (final String value in _attachedFocusNodes.keys.toList()) {
      _detachFocusListener(value);
    }
    for (final FocusNode node in _internalFocusNodes.values) {
      node.dispose();
    }
    _internalFocusNodes.clear();
    super.dispose();
  }

  void _attachScrollController() {
    final ScrollController controller = _effectiveController;
    if (identical(_listeningController, controller)) {
      return;
    }
    _listeningController?.removeListener(_handleScroll);
    _listeningController = controller;
    controller.addListener(_handleScroll);
  }

  FocusNode _resolveFocusNode(SeedTab tab) {
    final FocusNode? external = tab.focusNode;
    if (external != null) {
      return external;
    }
    return _internalFocusNodes.putIfAbsent(
      tab.value,
      () => FocusNode(debugLabel: 'SeedTab-${tab.value}'),
    );
  }

  void _syncTabResources() {
    final Set<String> values =
        widget.tabs.map((SeedTab tab) => tab.value).toSet();
    final List<String> stale = _attachedFocusNodes.keys
        .where((String value) => !values.contains(value))
        .toList();
    for (final String value in stale) {
      _detachFocusListener(value);
      _internalFocusNodes.remove(value)?.dispose();
      _tabKeys.remove(value);
      if (_focusedValue == value) {
        _focusedValue = null;
      }
    }
    for (final SeedTab tab in widget.tabs) {
      _tabKeys.putIfAbsent(
        tab.value,
        () => GlobalKey(debugLabel: 'SeedTab-${tab.value}'),
      );
      final FocusNode node = _resolveFocusNode(tab);
      if (!identical(_attachedFocusNodes[tab.value], node)) {
        _detachFocusListener(tab.value);
        final String value = tab.value;
        void listener() {
          if (!mounted) {
            return;
          }
          if (node.hasFocus) {
            if (_focusedValue != value) {
              setState(() {
                _focusedValue = value;
              });
            }
          } else if (_focusedValue == value) {
            setState(() {
              _focusedValue = null;
            });
          }
        }

        _focusListeners[value] = listener;
        _attachedFocusNodes[value] = node;
        node.addListener(listener);
      }
    }
  }

  void _detachFocusListener(String value) {
    final FocusNode? node = _attachedFocusNodes.remove(value);
    final VoidCallback? listener = _focusListeners.remove(value);
    if (node != null && listener != null) {
      node.removeListener(listener);
    }
  }

  void _handleScroll() {
    if (!mounted) {
      return;
    }
    _measureSelection(allowEnsure: false);
  }

  void _scheduleMeasure() {
    if (_measureScheduled) {
      return;
    }
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) {
        return;
      }
      _measureSelection(allowEnsure: true);
    });
  }

  void _measureSelection({required bool allowEnsure}) {
    if (!mounted) {
      return;
    }
    final String? selectedValue = _currentSelectedValue;
    if (selectedValue == null) {
      if (_indicatorRect != null) {
        setState(() {
          _indicatorRect = null;
        });
      }
      _lastEnsuredValue = null;
      return;
    }
    final GlobalKey? tabKey = _tabKeys[selectedValue];
    final RenderObject? tabRenderObject =
        tabKey?.currentContext?.findRenderObject();
    final RenderObject? stackRenderObject =
        _stackKey.currentContext?.findRenderObject();
    if (tabRenderObject is! RenderBox ||
        stackRenderObject is! RenderBox ||
        !tabRenderObject.hasSize ||
        !stackRenderObject.hasSize ||
        !tabRenderObject.attached ||
        !stackRenderObject.attached) {
      if (tabKey == null ||
          tabKey.currentContext == null ||
          _indicatorRect != null) {
        if (_indicatorRect != null) {
          setState(() {
            _indicatorRect = null;
          });
        }
      }
      return;
    }
    final Offset offset =
        tabRenderObject.localToGlobal(Offset.zero, ancestor: stackRenderObject);
    final Rect rect = Rect.fromLTWH(
      offset.dx,
      offset.dy,
      tabRenderObject.size.width,
      tabRenderObject.size.height,
    );
    if (!_currentIsChip && _indicatorRect != rect) {
      setState(() {
        _indicatorRect = rect;
      });
    }
    if (allowEnsure && _lastEnsuredValue != selectedValue) {
      _lastEnsuredValue = selectedValue;
      _ensureTabVisible(tabRenderObject, stackRenderObject);
    }
  }

  void _ensureTabVisible(RenderBox tabBox, RenderBox stackBox) {
    if (!_usesScroll) {
      return;
    }
    final ScrollController controller = _effectiveController;
    if (!controller.hasClients) {
      return;
    }
    final ScrollPosition position = controller.position;
    final Offset offset = tabBox.localToGlobal(Offset.zero, ancestor: stackBox);
    final double contentLeft = offset.dx + position.pixels;
    final double contentRight = contentLeft + tabBox.size.width;
    final double viewport = position.viewportDimension;
    final double margin = _dimensionX4;
    double? target;
    if (contentLeft < position.pixels + margin) {
      target = contentLeft - margin;
    } else if (contentRight > position.pixels + viewport - margin) {
      target = contentRight - viewport + margin;
    }
    if (target == null) {
      return;
    }
    final double clamped = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((clamped - position.pixels).abs() <= 0.5) {
      return;
    }
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      controller.jumpTo(clamped);
    } else {
      controller.animateTo(
        clamped,
        duration: SeedMotion.d4,
        curve: SeedMotion.easing,
      );
    }
  }

  FocusNode? _focusNodeForValue(String value) {
    return _attachedFocusNodes[value] ?? _internalFocusNodes[value];
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final bool isPrev = key == LogicalKeyboardKey.arrowLeft;
    final bool isNext = key == LogicalKeyboardKey.arrowRight;
    final bool isFirst = key == LogicalKeyboardKey.home;
    final bool isLast = key == LogicalKeyboardKey.end;
    if (!isPrev && !isNext && !isFirst && !isLast) {
      return KeyEventResult.ignored;
    }
    final List<SeedTab> enabled = widget.tabs
        .where((SeedTab tab) => !tab.disabled)
        .toList(growable: false);
    if (enabled.isEmpty) {
      return KeyEventResult.ignored;
    }
    final String? currentValue = _focusedValue ?? _currentSelectedValue;
    int currentIndex = -1;
    if (currentValue != null) {
      currentIndex =
          enabled.indexWhere((SeedTab tab) => tab.value == currentValue);
    }
    final int targetIndex;
    if (isFirst) {
      targetIndex = 0;
    } else if (isLast) {
      targetIndex = enabled.length - 1;
    } else if (isPrev) {
      targetIndex = currentIndex <= 0 ? enabled.length - 1 : currentIndex - 1;
    } else {
      targetIndex = currentIndex < 0 || currentIndex >= enabled.length - 1
          ? 0
          : currentIndex + 1;
    }
    final SeedTab target = enabled[targetIndex];
    _scopeSelect?.call(target.value);
    _focusNodeForValue(target.value)?.requestFocus();
    return KeyEventResult.handled;
  }

  Widget _buildTabWrapper(SeedTab tab, String? selectedValue) {
    final GlobalKey key = _tabKeys[tab.value]!;
    final FocusNode? focusNode = _focusNodeForValue(tab.value);
    focusNode?.skipTraversal = tab.value != selectedValue;
    return KeyedSubtree(
      key: key,
      child: _SeedTabItemScope(
        selected: selectedValue == tab.value,
        onTap: tab.disabled ? null : () => _scopeSelect?.call(tab.value),
        focusNode: focusNode,
        child: tab,
      ),
    );
  }

  Widget _buildIndicator(SeedColors colors, bool reduceMotion) {
    final Rect? rect = _indicatorRect;
    if (rect == null) {
      return const SizedBox.shrink();
    }
    final bool isFill = _currentTriggerLayout == SeedTabsTriggerLayout.fill;
    final double inset = isFill ? _globalGutter : 0;
    final double width = rect.width - inset * 2;
    if (width <= 0) {
      return const SizedBox.shrink();
    }
    return AnimatedPositioned(
      key: _indicatorKey,
      duration: reduceMotion ? Duration.zero : SeedMotion.d4,
      curve: SeedMotion.easing,
      left: rect.left + inset,
      width: width,
      height: _indicatorHeight,
      bottom: 0,
      child: ColoredBox(color: colors.fgNeutral),
    );
  }

  SeedTabsTriggerLayout _currentTriggerLayout = SeedTabsTriggerLayout.fill;

  @override
  Widget build(BuildContext context) {
    assert(widget.tabs.length > 0, 'SeedTabList requires tabs.');
    assert(
      widget.tabs.map((SeedTab tab) => tab.value).toSet().length ==
          widget.tabs.length,
      'SeedTabList values must be unique.',
    );
    final _SeedTabsScope? scope = _SeedTabsScope.maybeOf(context);
    assert(scope != null, 'SeedTabList must be placed inside a SeedTabs.');
    final SeedColors colors = SeedColors.of(context);
    final bool isChip = scope?.variant == SeedTabsVariant.chip;
    final SeedTabsTriggerLayout triggerLayout =
        scope?.triggerLayout ?? SeedTabsTriggerLayout.fill;
    final SeedTabsTone tone = scope?.tone ?? SeedTabsTone.layer;
    final String? selectedValue = scope?.value;
    final bool usesScroll =
        isChip || triggerLayout == SeedTabsTriggerLayout.hug;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    _currentSelectedValue = selectedValue;
    _scopeSelect = scope?.select;
    _currentIsChip = isChip;
    _currentTriggerLayout = triggerLayout;
    _usesScroll = usesScroll;

    final List<Widget> tabs = <Widget>[
      for (final SeedTab tab in widget.tabs)
        _buildTabWrapper(tab, selectedValue),
    ];

    final Widget listContent;
    if (isChip) {
      final List<Widget> rowChildren = <Widget>[];
      for (int index = 0; index < tabs.length; index++) {
        if (index > 0) {
          rowChildren.add(const SizedBox(width: _dimensionX2));
        }
        rowChildren.add(tabs[index]);
      }
      listContent = SingleChildScrollView(
        controller: _effectiveController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: rowChildren,
        ),
      );
    } else if (triggerLayout == SeedTabsTriggerLayout.hug) {
      listContent = SingleChildScrollView(
        controller: _effectiveController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _globalGutter),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: tabs,
        ),
      );
    } else {
      listContent = Row(
        children: <Widget>[
          for (final Widget tab in tabs) Expanded(child: tab),
        ],
      );
    }

    Widget list;
    if (isChip) {
      list = listContent;
    } else {
      list = DecoratedBox(
        decoration: BoxDecoration(
          color: tone == SeedTabsTone.layer ? colors.bgLayer : null,
          border: Border(
            bottom: BorderSide(
              color: colors.strokeNeutralMuted,
              width: _tabBorderWidth,
            ),
          ),
        ),
        child: listContent,
      );
    }

    final List<Widget> stackChildren = <Widget>[
      list,
      if (!isChip) _buildIndicator(colors, reduceMotion),
    ];

    _scheduleMeasure();

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          key: _stackKey,
          fit: StackFit.passthrough,
          children: stackChildren,
        ),
      ),
    );
  }
}

class _SeedTabItemScope extends InheritedWidget {
  const _SeedTabItemScope({
    required this.selected,
    required this.onTap,
    required this.focusNode,
    required super.child,
  });

  final bool selected;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  static _SeedTabItemScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedTabItemScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedTabItemScope oldWidget) {
    return selected != oldWidget.selected ||
        onTap != oldWidget.onTap ||
        focusNode != oldWidget.focusNode;
  }
}

class SeedTab extends StatelessWidget {
  const SeedTab({
    super.key,
    required this.value,
    this.label,
    this.child,
    this.badge,
    this.notification = false,
    this.disabled = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.onTap,
  })  : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
          label != null || child != null,
          'SeedTab requires a label or child.',
        ),
        assert(
          !(notification && badge != null),
          'Provide either notification or badge, not both.',
        );

  final String value;
  final String? label;
  final Widget? child;
  final Widget? badge;
  final bool notification;
  final bool disabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool? selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final _SeedTabsScope? tabsScope = _SeedTabsScope.maybeOf(context);
    final _SeedTabItemScope? itemScope = _SeedTabItemScope.maybeOf(context);
    final SeedTabsVariant variant = tabsScope?.variant ?? SeedTabsVariant.line;
    final bool isChip = variant == SeedTabsVariant.chip;
    final SeedTabsChipVariant chipVariant =
        tabsScope?.chipVariant ?? SeedTabsChipVariant.neutralSolid;
    final SeedTabsSize size =
        tabsScope?.size ?? (isChip ? SeedTabsSize.medium : SeedTabsSize.small);
    final bool isSelected =
        itemScope != null ? itemScope.selected : (selected ?? false);
    final VoidCallback? effectiveOnTap =
        itemScope != null ? itemScope.onTap : onTap;
    final FocusNode? effectiveFocusNode =
        itemScope != null ? itemScope.focusNode : focusNode;
    final bool interactive = !disabled && effectiveOnTap != null;

    final Color contentColor;
    if (isChip) {
      contentColor = isSelected ? colors.fgOnNeutralSolid : colors.fgNeutral;
    } else if (disabled) {
      contentColor = colors.fgDisabled;
    } else {
      contentColor = isSelected ? colors.fgNeutral : colors.fgNeutralSubtle;
    }

    final TextStyle textStyle;
    if (isChip) {
      textStyle = typography.label.copyWith(color: contentColor);
    } else if (size == SeedTabsSize.medium) {
      textStyle = typography.title.copyWith(color: contentColor);
    } else {
      textStyle = typography.labelStrong.copyWith(color: contentColor);
    }

    final Widget labelWidget;
    if (label != null) {
      labelWidget = Text(
        label!,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: textStyle,
      );
    } else {
      labelWidget = DefaultTextStyle(
        style: textStyle,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: child!,
      );
    }

    Widget content = labelWidget;
    if (notification || badge != null) {
      final Widget badgeWidget = badge ??
          _TabsNotificationDot(
            color: colors.bgBrandSolid,
            radius: radii.full,
          );
      if (isChip) {
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            labelWidget,
            const SizedBox(width: _dimensionX1_5),
            badgeWidget,
          ],
        );
      } else {
        content = _LineTabBadgeOverlay(
          gap: _dimensionX0_5,
          label: labelWidget,
          badge: badgeWidget,
        );
      }
    }

    final Widget surface;
    if (isChip) {
      final _ChipTabMetrics metrics = _ChipTabMetrics.of(size);
      final bool isOutline = chipVariant == SeedTabsChipVariant.neutralOutline;
      final Color background = isSelected
          ? colors.bgNeutralSolid
          : (isOutline ? colors.bgTransparent : colors.bgNeutralWeakAlpha);
      final Color pressedBackground = isSelected
          ? colors.bgNeutralSolidPressed
          : (isOutline
              ? colors.bgTransparentPressed
              : colors.bgNeutralWeakAlphaPressed);
      final BoxBorder? border = !isSelected && isOutline
          ? Border.all(
              color: colors.strokeNeutralWeak,
              width: _tabBorderWidth,
            )
          : null;
      surface = _ChipTabHoverSurface(
        onTap: interactive ? effectiveOnTap : null,
        enabled: !disabled,
        backgroundColor: background,
        pressedBackgroundColor: pressedBackground,
        borderRadius: BorderRadius.circular(radii.full),
        border: border,
        padding: EdgeInsets.symmetric(horizontal: metrics.paddingX),
        minWidth: metrics.minWidth,
        minHeight: metrics.minHeight,
        semanticLabel: semanticLabel,
        focusNode: effectiveFocusNode,
        autofocus: autofocus,
        cursor: disabled ? SystemMouseCursors.forbidden : null,
        child: SizedBox(
          height: metrics.minHeight,
          child: Center(child: content),
        ),
      );
    } else {
      final _LineTabMetrics metrics = _LineTabMetrics.of(size);
      surface = SeedPressSurface(
        onTap: interactive ? effectiveOnTap : null,
        enabled: !disabled,
        backgroundColor: colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparent,
        borderRadius: BorderRadius.zero,
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX2_5),
        minHeight: metrics.height,
        semanticLabel: semanticLabel,
        isButton: true,
        focusNode: effectiveFocusNode,
        autofocus: autofocus,
        cursor: disabled ? SystemMouseCursors.forbidden : null,
        child: SizedBox(
          height: metrics.height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: _dimensionX2_5),
              child: content,
            ),
          ),
        ),
      );
    }

    final Widget decorated = isChip
        ? (disabled
            ? Opacity(opacity: _chipDisabledOpacity, child: surface)
            : surface)
        : surface;

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        button: true,
        selected: isSelected,
        enabled: !disabled,
        focusable: !disabled,
        label: semanticLabel,
        excludeSemantics: true,
        onTap: interactive ? effectiveOnTap : null,
        child: decorated,
      );
    }
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !disabled,
      inMutuallyExclusiveGroup: true,
      child: decorated,
    );
  }
}

class _ChipTabHoverSurface extends StatefulWidget {
  const _ChipTabHoverSurface({
    required this.child,
    required this.onTap,
    required this.enabled,
    required this.backgroundColor,
    required this.pressedBackgroundColor,
    required this.borderRadius,
    required this.border,
    required this.padding,
    required this.minWidth,
    required this.minHeight,
    required this.semanticLabel,
    required this.focusNode,
    required this.autofocus,
    required this.cursor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final Color backgroundColor;
  final Color pressedBackgroundColor;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final EdgeInsetsGeometry padding;
  final double minWidth;
  final double minHeight;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;

  @override
  State<_ChipTabHoverSurface> createState() => _ChipTabHoverSurfaceState();
}

class _ChipTabHoverSurfaceState extends State<_ChipTabHoverSurface> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackground = widget.enabled && _hovered
        ? widget.pressedBackgroundColor
        : widget.backgroundColor;
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: widget.onTap,
        enabled: widget.enabled,
        backgroundColor: resolvedBackground,
        pressedBackgroundColor: widget.pressedBackgroundColor,
        borderRadius: widget.borderRadius,
        border: widget.border,
        padding: widget.padding,
        minWidth: widget.minWidth,
        minHeight: widget.minHeight,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: widget.cursor,
        child: widget.child,
      ),
    );
  }
}

class _LineTabBadgeOverlay extends StatelessWidget {
  const _LineTabBadgeOverlay({
    required this.gap,
    required this.label,
    required this.badge,
  });

  final double gap;
  final Widget label;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        label,
        Positioned(
          top: 0,
          right: -gap,
          child: FractionalTranslation(
            translation: const Offset(1, 0),
            child: badge,
          ),
        ),
      ],
    );
  }
}

class _TabsNotificationDot extends StatelessWidget {
  const _TabsNotificationDot({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _notificationDotSize,
      height: _notificationDotSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _LineTabMetrics {
  const _LineTabMetrics({required this.height});

  final double height;

  static _LineTabMetrics of(SeedTabsSize size) {
    switch (size) {
      case SeedTabsSize.small:
        return const _LineTabMetrics(height: 40);
      case SeedTabsSize.medium:
      case SeedTabsSize.large:
        return const _LineTabMetrics(height: 44);
    }
  }
}

class _ChipTabMetrics {
  const _ChipTabMetrics({
    required this.minHeight,
    required this.minWidth,
    required this.paddingX,
  });

  final double minHeight;
  final double minWidth;
  final double paddingX;

  static _ChipTabMetrics of(SeedTabsSize size) {
    switch (size) {
      case SeedTabsSize.medium:
      case SeedTabsSize.small:
        return const _ChipTabMetrics(
          minHeight: 36,
          minWidth: _dimensionX12,
          paddingX: _dimensionX2 + _dimensionX1_5,
        );
      case SeedTabsSize.large:
        return const _ChipTabMetrics(
          minHeight: 40,
          minWidth: _dimensionX13,
          paddingX: _dimensionX2_5 + _dimensionX1_5,
        );
    }
  }
}
