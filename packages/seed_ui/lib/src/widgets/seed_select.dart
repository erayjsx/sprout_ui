import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart'
    show KeyDownEvent, KeyRepeatEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedSelectSize { large, medium }

enum SeedSelectPlacement { bottom, top }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX2 = 8;
const double _dimensionX2_5 = 10;
const double _dimensionX3 = 12;
const double _dimensionX3_5 = 14;
const double _dimensionX4 = 16;
const double _dimensionX4_5 = 18;
const double _dimensionX5 = 20;
const double _dimensionX10 = 40;
const double _dimensionX13 = 52;
const double _itemPrefixLarge = 22;
const double _dividerHeight = 1;
const double _defaultMaxHeight = 480;
const double _defaultGutter = 8;
const double _defaultOverflowPadding = 8;
const double _shadowOffsetY = 4;
const double _shadowBlur = 16;
const double _menuEnterScale = 0.95;
const Color _shadowLight = Color(0x1F000000);
const Color _shadowDark = Color(0xCC000000);
const int _typeaheadResetMilliseconds = 500;

class SeedSelect extends StatefulWidget {
  const SeedSelect({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.multiple = false,
    this.values,
    this.defaultValues,
    this.onValuesChange,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.size = SeedSelectSize.large,
    this.enabled = true,
    this.invalid = false,
    this.readOnly = false,
    this.placeholder,
    this.label,
    this.labelWeight = SeedTypography.medium,
    this.description,
    this.errorMessage,
    this.prefixIcon,
    this.suffixIcon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.maxHeight = _defaultMaxHeight,
    this.gutter = _defaultGutter,
    this.overflowPadding = _defaultOverflowPadding,
    this.placement = SeedSelectPlacement.bottom,
    this.formatValue,
    this.items = const <SeedSelectItem>[],
    this.children,
  })  : assert(maxHeight > 0),
        assert(gutter >= 0),
        assert(overflowPadding >= 0);

  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final bool multiple;
  final Set<String>? values;
  final Set<String>? defaultValues;
  final ValueChanged<Set<String>>? onValuesChange;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final SeedSelectSize size;
  final bool enabled;
  final bool invalid;
  final bool readOnly;
  final String? placeholder;
  final String? label;
  final FontWeight labelWeight;
  final String? description;
  final String? errorMessage;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final double maxHeight;
  final double gutter;
  final double overflowPadding;
  final SeedSelectPlacement placement;
  final String Function(List<SeedSelectItem> items)? formatValue;
  final List<SeedSelectItem> items;
  final List<Widget>? children;

  @override
  State<SeedSelect> createState() => _SeedSelectState();
}

class _SeedSelectState extends State<SeedSelect> with TickerProviderStateMixin {
  late String? _uncontrolledValue;
  late Set<String> _uncontrolledValues;
  late bool _uncontrolledOpen;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  late final AnimationController _animationController;
  late final CurvedAnimation _curvedAnimation;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _triggerKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = <int, GlobalKey>{};
  int? _activeIndex;
  Timer? _typeaheadTimer;
  String _typeaheadBuffer = '';

  bool get _resolvedOpen => widget.open ?? _uncontrolledOpen;

  bool get _interactive => widget.enabled && !widget.readOnly;

  String? get _resolvedValue {
    if (widget.multiple) {
      return null;
    }
    return widget.value ?? _uncontrolledValue;
  }

  Set<String> get _resolvedValues {
    if (!widget.multiple) {
      final String? single = _resolvedValue;
      return single == null ? const <String>{} : <String>{single};
    }
    if (widget.values != null) {
      return widget.values!;
    }
    final Set<String> result = <String>{..._uncontrolledValues};
    if (result.isEmpty && widget.defaultValue != null) {
      result.add(widget.defaultValue!);
    }
    if (result.isEmpty && widget.value != null) {
      result.add(widget.value!);
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
    _uncontrolledValues = <String>{...?widget.defaultValues};
    _uncontrolledOpen = widget.defaultOpen;
    _attachFocusNode();
    _animationController = AnimationController(
      vsync: this,
      duration: SeedMotion.d3,
      reverseDuration: SeedMotion.d2,
    )..addStatusListener(_handleAnimationStatus);
    _curvedAnimation = CurvedAnimation(
      parent: _animationController,
      curve: SeedMotion.enter,
      reverseCurve: SeedMotion.exit,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _syncOverlay();
    });
  }

  @override
  void didUpdateWidget(covariant SeedSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode();
      _attachFocusNode();
    }
    if (widget.value != null && oldWidget.value != widget.value) {
      _uncontrolledValue = widget.value;
    }
    if (widget.values != null && oldWidget.values != widget.values) {
      _uncontrolledValues = <String>{...widget.values!};
    }
    if (widget.open != null && oldWidget.open != widget.open) {
      if (widget.open == false) {
        _activeIndex = null;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (!_interactive && _resolvedOpen) {
        _setOpen(false);
        return;
      }
      _syncOverlay();
      _refreshOverlay();
    });
  }

  void _attachFocusNode() {
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
      _ownsFocusNode = false;
    } else {
      _focusNode = FocusNode(debugLabel: 'SeedSelect');
      _ownsFocusNode = true;
    }
    _focusNode.addListener(_handleFocusChanged);
  }

  void _detachFocusNode() {
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    _ownsFocusNode = false;
  }

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }
    if (!_focusNode.hasFocus && _resolvedOpen && _overlayEntry != null) {
      _setOpen(false);
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (!mounted) {
      return;
    }
    if (status == AnimationStatus.dismissed && !_resolvedOpen) {
      _removeOverlay();
    }
  }

  @override
  void dispose() {
    _typeaheadTimer?.cancel();
    final OverlayEntry? entry = _overlayEntry;
    _overlayEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
    _curvedAnimation.dispose();
    _animationController.removeStatusListener(_handleAnimationStatus);
    _animationController.dispose();
    _detachFocusNode();
    super.dispose();
  }

  void _syncOverlay() {
    if (!mounted) {
      return;
    }
    final bool open = _resolvedOpen;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (open) {
      if (_overlayEntry == null) {
        _insertOverlay();
      } else if (_overlayEntry!.mounted) {
        _overlayEntry!.markNeedsBuild();
      }
      if (!_focusNode.hasFocus && _focusNode.canRequestFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_resolvedOpen) {
            return;
          }
          if (!_focusNode.hasFocus && _focusNode.canRequestFocus) {
            _focusNode.requestFocus();
          }
        });
      }
      if (reduceMotion) {
        _animationController.duration = Duration.zero;
        _animationController.reverseDuration = Duration.zero;
        _animationController.value = 1;
      } else {
        _animationController.duration = SeedMotion.d3;
        _animationController.reverseDuration = SeedMotion.d2;
        if (_animationController.status != AnimationStatus.forward &&
            _animationController.status != AnimationStatus.completed) {
          _animationController.forward();
        }
      }
      _scrollToInitialTargetAfterFrame();
    } else if (_overlayEntry != null) {
      _animationController.duration = SeedMotion.d3;
      _animationController.reverseDuration = SeedMotion.d2;
      if (reduceMotion) {
        _removeOverlay();
      } else if (_animationController.status != AnimationStatus.dismissed) {
        _animationController.reverse();
      } else {
        _removeOverlay();
      }
    }
  }

  void _insertOverlay() {
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext overlayContext) => _buildOverlay(overlayContext),
    );
    _overlayEntry = entry;
    overlay.insert(entry);
  }

  void _removeOverlay() {
    final OverlayEntry? entry = _overlayEntry;
    _overlayEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  void _refreshOverlay() {
    final OverlayEntry? entry = _overlayEntry;
    if (entry != null && entry.mounted) {
      entry.markNeedsBuild();
    }
  }

  List<_SeedSelectGroupData> _collectGroups() {
    final List<_SeedSelectGroupData> groups = <_SeedSelectGroupData>[];
    final List<Widget> raw = <Widget>[
      ...?widget.children,
      ...widget.items,
    ];
    final List<SeedSelectItem> implicitItems = <SeedSelectItem>[];
    String? implicitLabel;

    void flushImplicit() {
      if (implicitItems.isEmpty) {
        return;
      }
      groups.add(
        _SeedSelectGroupData(
          label: implicitLabel,
          items: List<SeedSelectItem>.unmodifiable(implicitItems),
        ),
      );
      implicitItems.clear();
      implicitLabel = null;
    }

    for (final Widget entry in raw) {
      if (entry is SeedSelectGroup) {
        flushImplicit();
        final List<SeedSelectItem> groupItems =
            entry.children.whereType<SeedSelectItem>().toList();
        if (groupItems.isNotEmpty) {
          groups.add(
            _SeedSelectGroupData(
              label: entry.label,
              items: List<SeedSelectItem>.unmodifiable(groupItems),
            ),
          );
        }
        continue;
      }
      if (entry is SeedSelectItem) {
        if (implicitItems.isEmpty) {
          implicitItems.add(entry);
          implicitLabel = entry.groupLabel;
        } else if (implicitLabel == entry.groupLabel) {
          implicitItems.add(entry);
        } else {
          flushImplicit();
          implicitItems.add(entry);
          implicitLabel = entry.groupLabel;
        }
      }
    }
    flushImplicit();
    return groups;
  }

  List<SeedSelectItem> _flattenItems(List<_SeedSelectGroupData> groups) {
    return <SeedSelectItem>[
      for (final _SeedSelectGroupData group in groups) ...group.items,
    ];
  }

  List<SeedSelectItem> _selectedItems(List<SeedSelectItem> allItems) {
    final Set<String> values = _resolvedValues;
    if (values.isEmpty) {
      return const <SeedSelectItem>[];
    }
    final Map<String, SeedSelectItem> byValue = <String, SeedSelectItem>{
      for (final SeedSelectItem item in allItems) item.value: item,
    };
    final List<SeedSelectItem> result = <SeedSelectItem>[];
    for (final String value in values) {
      final SeedSelectItem? item = byValue[value];
      if (item != null) {
        result.add(item);
      }
    }
    return result;
  }

  bool _isSelected(SeedSelectItem item) {
    if (widget.multiple) {
      return _resolvedValues.contains(item.value);
    }
    return _resolvedValue == item.value;
  }

  String _displayText(List<SeedSelectItem> selected) {
    if (widget.formatValue != null) {
      return widget.formatValue!(selected);
    }
    return selected.map((SeedSelectItem item) => item.resolvedTextValue).join(
          ', ',
        );
  }

  Widget? _resolvePrefixIcon(List<SeedSelectItem> selected) {
    final Set<String> values = _resolvedValues;
    if (values.length == 1 &&
        selected.length == 1 &&
        selected.first.value == values.first &&
        selected.first.prefixIcon != null) {
      return selected.first.prefixIcon;
    }
    return widget.prefixIcon;
  }

  void _handleTriggerTap() {
    if (!_interactive) {
      return;
    }
    if (_resolvedOpen) {
      _setOpen(false);
      return;
    }
    _activeIndex = null;
    _setOpen(true);
  }

  void _setOpen(bool next) {
    if (next && !_interactive) {
      return;
    }
    final bool current = _resolvedOpen;
    if (current == next) {
      return;
    }
    if (!next) {
      _activeIndex = null;
      _clearTypeahead();
    }
    if (widget.open == null) {
      setState(() {
        _uncontrolledOpen = next;
      });
      widget.onOpenChange?.call(next);
      _syncOverlay();
    } else {
      setState(() {});
      widget.onOpenChange?.call(next);
    }
  }

  void _openWithKeyboardSeed() {
    if (!_interactive) {
      return;
    }
    final List<SeedSelectItem> allItems = _flattenItems(_collectGroups());
    final int? selectedIndex = _selectedIndex(allItems);
    _activeIndex = selectedIndex ?? _firstEnabledIndex(allItems);
    _setOpen(true);
  }

  int? _selectedIndex(List<SeedSelectItem> allItems) {
    for (int index = 0; index < allItems.length; index++) {
      if (_isSelected(allItems[index])) {
        return index;
      }
    }
    return null;
  }

  int? _firstEnabledIndex(List<SeedSelectItem> allItems) {
    for (int index = 0; index < allItems.length; index++) {
      if (allItems[index].enabled) {
        return index;
      }
    }
    return null;
  }

  int? _lastEnabledIndex(List<SeedSelectItem> allItems) {
    for (int index = allItems.length - 1; index >= 0; index--) {
      if (allItems[index].enabled) {
        return index;
      }
    }
    return null;
  }

  int? _nextEnabledIndex(
    List<SeedSelectItem> allItems,
    int from,
    int delta,
  ) {
    final int length = allItems.length;
    if (length == 0) {
      return null;
    }
    for (int step = 1; step <= length; step++) {
      final int index = ((from + delta * step) % length + length) % length;
      if (allItems[index].enabled) {
        return index;
      }
    }
    return null;
  }

  void _setActiveIndex(int? index, {int direction = 0}) {
    if (_activeIndex == index) {
      return;
    }
    _activeIndex = index;
    _refreshOverlay();
    if (index != null) {
      _ensureItemVisible(index, direction: direction);
    }
  }

  void _handleItemHover(int index, SeedSelectItem item) {
    if (!item.enabled || !_interactive) {
      return;
    }
    if (_activeIndex != index) {
      _activeIndex = index;
      _refreshOverlay();
    }
  }

  void _handleItemTap(SeedSelectItem item) {
    if (!_interactive || !item.enabled) {
      return;
    }
    if (widget.multiple) {
      final Set<String> current = _resolvedValues;
      final Set<String> next = <String>{...current};
      if (next.contains(item.value)) {
        next.remove(item.value);
      } else {
        next.add(item.value);
      }
      if (widget.values == null) {
        setState(() {
          _uncontrolledValues = next;
        });
      } else {
        setState(() {});
      }
      widget.onValuesChange?.call(next);
      _refreshOverlay();
      return;
    }
    final bool changed = _resolvedValue != item.value;
    if (changed) {
      if (widget.value == null) {
        setState(() {
          _uncontrolledValue = item.value;
        });
      }
      widget.onValueChange?.call(item.value);
    }
    _setOpen(false);
  }

  void _commitActiveItem(List<SeedSelectItem> allItems) {
    final int? index = _activeIndex;
    if (index == null || index < 0 || index >= allItems.length) {
      _setOpen(false);
      return;
    }
    final SeedSelectItem item = allItems[index];
    if (!item.enabled) {
      return;
    }
    _handleItemTap(item);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_interactive) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final List<SeedSelectItem> allItems = _flattenItems(_collectGroups());
    if (!_resolvedOpen) {
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter ||
          key == LogicalKeyboardKey.space) {
        if (key == LogicalKeyboardKey.space && _typeaheadBuffer.isNotEmpty) {
          if (_handleTypeahead(event)) {
            return KeyEventResult.handled;
          }
        }
        _openWithKeyboardSeed();
        return KeyEventResult.handled;
      }
      if (_handleTypeahead(event)) {
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    switch (key) {
      case LogicalKeyboardKey.arrowDown:
        final int? next = _activeIndex == null
            ? (_selectedIndex(allItems) ?? _firstEnabledIndex(allItems))
            : _nextEnabledIndex(allItems, _activeIndex!, 1);
        _setActiveIndex(next, direction: 1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        final int? next = _activeIndex == null
            ? (_selectedIndex(allItems) ?? _firstEnabledIndex(allItems))
            : _nextEnabledIndex(allItems, _activeIndex!, -1);
        _setActiveIndex(next, direction: -1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        _setActiveIndex(_firstEnabledIndex(allItems), direction: -1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        _setActiveIndex(_lastEnabledIndex(allItems), direction: 1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
      case LogicalKeyboardKey.space:
        _commitActiveItem(allItems);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _setOpen(false);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.tab:
        _setOpen(false);
        return KeyEventResult.ignored;
      default:
        if (_handleTypeahead(event)) {
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
    }
  }

  bool _handleTypeahead(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return false;
    }
    final String? character = event.character;
    final int? codePoint =
        character == null || character.isEmpty ? null : character.codeUnitAt(0);
    if (codePoint == null || codePoint < 0x20 || codePoint == 0x7F) {
      return false;
    }
    if (!_resolvedOpen && widget.multiple) {
      return false;
    }
    _typeaheadTimer?.cancel();
    _typeaheadBuffer += character!.toLowerCase();
    _typeaheadTimer = Timer(
      const Duration(milliseconds: _typeaheadResetMilliseconds),
      () {
        _typeaheadBuffer = '';
      },
    );
    final List<SeedSelectItem> allItems = _flattenItems(_collectGroups());
    final int? start = _activeIndex ?? _selectedIndex(allItems);
    for (int offset = 1; offset <= allItems.length; offset++) {
      final int index =
          start == null ? offset - 1 : ((start + offset) % allItems.length);
      final SeedSelectItem item = allItems[index];
      if (!item.enabled) {
        continue;
      }
      final String searchable =
          (item.typeaheadLabel ?? item.resolvedTextValue).toLowerCase();
      if (searchable.startsWith(_typeaheadBuffer)) {
        if (_resolvedOpen) {
          _setActiveIndex(index, direction: 1);
        } else if (!widget.multiple) {
          if (widget.value == null) {
            setState(() {
              _uncontrolledValue = item.value;
            });
          }
          widget.onValueChange?.call(item.value);
        }
        return true;
      }
    }
    return false;
  }

  void _clearTypeahead() {
    _typeaheadTimer?.cancel();
    _typeaheadTimer = null;
    _typeaheadBuffer = '';
  }

  void _scrollToInitialTargetAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _overlayEntry == null) {
        return;
      }
      final List<SeedSelectItem> allItems = _flattenItems(_collectGroups());
      final int? target = _activeIndex ?? _selectedIndex(allItems);
      if (target == null) {
        return;
      }
      final BuildContext? targetContext = _itemKeys[target]?.currentContext;
      if (targetContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.5,
        duration: Duration.zero,
      );
    });
  }

  void _ensureItemVisible(int index, {int direction = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _overlayEntry == null) {
        return;
      }
      final BuildContext? targetContext = _itemKeys[index]?.currentContext;
      if (targetContext == null) {
        return;
      }
      final bool reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      final ScrollPositionAlignmentPolicy policy = direction < 0
          ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
          : ScrollPositionAlignmentPolicy.keepVisibleAtEnd;
      Scrollable.ensureVisible(
        targetContext,
        duration: reduceMotion ? Duration.zero : SeedMotion.d2,
        curve: SeedMotion.easing,
        alignmentPolicy: policy,
      );
    });
  }

  double _estimateMenuHeight(
    List<_SeedSelectGroupData> groups,
    _SeedSelectMetrics metrics,
  ) {
    double height = _dimensionX2 * 2;
    for (int groupIndex = 0; groupIndex < groups.length; groupIndex++) {
      final _SeedSelectGroupData group = groups[groupIndex];
      if (groupIndex > 0) {
        height += _dimensionX2 * 2 + _dividerHeight;
      }
      if (group.label != null && group.label!.isNotEmpty) {
        height += metrics.groupLabelPaddingY * 2 +
            _lineHeight(metrics.groupLabelScale);
      }
      for (final SeedSelectItem item in group.items) {
        height +=
            metrics.itemPaddingY * 2 + _lineHeight(metrics.itemLabelScale);
        if (item.description != null) {
          height += _dimensionX0_5 + _lineHeight(metrics.itemDescriptionScale);
        }
      }
    }
    return height;
  }

  double _lineHeight(int scale) {
    final TextStyle style = SeedTypography.fromScale(scale);
    return (style.height ?? 1) * (style.fontSize ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final List<_SeedSelectGroupData> groups = _collectGroups();
    final List<SeedSelectItem> allItems = _flattenItems(groups);
    final List<SeedSelectItem> selected = _selectedItems(allItems);
    final bool showPlaceholder = selected.isEmpty;
    final String display = showPlaceholder ? '' : _displayText(selected);
    final Widget? prefixIcon = _resolvePrefixIcon(selected);
    final bool open = _resolvedOpen;

    final Widget trigger = CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        key: _triggerKey,
        child: SeedSelectTrigger(
          value: display,
          placeholder: widget.placeholder,
          prefixIcon: prefixIcon,
          suffixIcon: widget.suffixIcon,
          open: open,
          size: widget.size,
          enabled: widget.enabled,
          invalid: widget.invalid,
          readOnly: widget.readOnly,
          semanticLabel: widget.semanticLabel ?? widget.label,
          onTap: _interactive ? _handleTriggerTap : null,
          onKeyEvent: _handleKeyEvent,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
        ),
      ),
    );

    final List<Widget> children = <Widget>[];
    if (widget.label != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
          child: Text(
            widget.label!,
            style: SeedTypography.fromScale(
              5,
              weight: widget.labelWeight,
            ).copyWith(color: colors.fgNeutral),
          ),
        ),
      );
    }
    children.add(trigger);
    final bool showError = widget.invalid && widget.errorMessage != null;
    final bool showDescription = widget.description != null;
    if (showError || showDescription) {
      final TextStyle helperStyle = SeedTypography.fromScale(
        4,
        weight: SeedTypography.regular,
      ).copyWith(
        color: showError ? colors.fgCritical : colors.fgNeutralSubtle,
      );
      Widget helper;
      if (showError) {
        helper = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1.5, right: _dimensionX1),
              child: Icon(
                Icons.error,
                size: _dimensionX4,
                color: colors.fgCritical,
              ),
            ),
            Expanded(
              child: Text(widget.errorMessage!, style: helperStyle),
            ),
          ],
        );
      } else {
        helper = Text(widget.description!, style: helperStyle);
      }
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _dimensionX0_5),
          child: helper,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _dimensionX2,
      children: children,
    );
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final MediaQueryData media = MediaQuery.of(overlayContext);
    final SeedColors colors = SeedColors.of(overlayContext);
    final SeedRadii radii = SeedRadii.of(overlayContext);
    final bool isDark = Theme.of(overlayContext).brightness == Brightness.dark;
    final bool reduceMotion = media.disableAnimations;
    final _SeedSelectMetrics metrics =
        _SeedSelectMetrics.resolve(widget.size, radii);
    final List<_SeedSelectGroupData> groups = _collectGroups();

    double triggerTop = 0;
    double triggerWidth = 240;
    double triggerHeight = metrics.triggerHeight;
    final BuildContext? triggerContext = _triggerKey.currentContext;
    final RenderObject? renderObject = triggerContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final Offset origin = renderObject.localToGlobal(Offset.zero);
      triggerTop = origin.dy;
      triggerWidth = renderObject.size.width;
      triggerHeight = renderObject.size.height;
    }
    final double safeTop = media.padding.top + widget.overflowPadding;
    final double safeBottom =
        media.size.height - media.padding.bottom - widget.overflowPadding;
    final double spaceBelow = math.max(
      0,
      safeBottom - (triggerTop + triggerHeight + widget.gutter),
    );
    final double spaceAbove = math.max(
      0,
      (triggerTop - widget.gutter) - safeTop,
    );
    final double estimatedHeight = _estimateMenuHeight(groups, metrics);
    final bool flipToTop = widget.placement == SeedSelectPlacement.top ||
        (spaceBelow < math.min(estimatedHeight, widget.maxHeight) &&
            spaceAbove > spaceBelow);
    final double availableHeight = flipToTop ? spaceAbove : spaceBelow;
    final double resolvedMaxHeight = math.min(
      widget.maxHeight,
      math.max(0, availableHeight),
    );
    final double progress =
        reduceMotion ? 1 : _curvedAnimation.value.clamp(0.0, 1.0);
    final double opacity = progress;
    final double scale = _menuEnterScale + (1 - _menuEnterScale) * progress;
    final Alignment transformAlignment =
        flipToTop ? Alignment.bottomCenter : Alignment.topCenter;

    final Widget menu = _SeedSelectMenu(
      width: triggerWidth,
      maxHeight: resolvedMaxHeight,
      backgroundColor: colors.bgLayerFloating,
      shadowColor: isDark ? _shadowDark : _shadowLight,
      borderRadius: BorderRadius.circular(radii.r5),
      itemKeys: _itemKeys,
      groups: groups,
      size: widget.size,
      activeIndex: _activeIndex,
      isSelected: _isSelected,
      semanticLabel: widget.semanticLabel ?? widget.label,
      onHover: _handleItemHover,
      onTap: _handleItemTap,
    );

    final Widget positioned = CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      targetAnchor: flipToTop ? Alignment.topLeft : Alignment.bottomLeft,
      followerAnchor: flipToTop ? Alignment.bottomLeft : Alignment.topLeft,
      offset: Offset(0, flipToTop ? -widget.gutter : widget.gutter),
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          alignment: transformAlignment,
          child: menu,
        ),
      ),
    );

    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => _setOpen(false),
              child: const SizedBox.expand(),
            ),
          ),
          positioned,
        ],
      ),
    );
  }
}

class SeedSelectTrigger extends StatefulWidget {
  const SeedSelectTrigger({
    super.key,
    this.value,
    this.placeholder,
    this.prefixIcon,
    this.suffixIcon,
    this.open = false,
    this.size = SeedSelectSize.large,
    this.enabled = true,
    this.invalid = false,
    this.readOnly = false,
    this.onTap,
    this.onKeyEvent,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String? value;
  final String? placeholder;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool open;
  final SeedSelectSize size;
  final bool enabled;
  final bool invalid;
  final bool readOnly;
  final VoidCallback? onTap;
  final FocusOnKeyEventCallback? onKeyEvent;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedSelectTrigger> createState() => _SeedSelectTriggerState();
}

class _SeedSelectTriggerState extends State<SeedSelectTrigger> {
  FocusNode? _internalFocusNode;
  bool _pressed = false;
  bool _focused = false;
  bool _pointerFocus = false;
  double _pressedScale = SeedMotion.pressScale;

  FocusNode get _effectiveFocusNode {
    if (widget.focusNode != null) {
      return widget.focusNode!;
    }
    return _internalFocusNode ??= FocusNode(debugLabel: 'SeedSelectTrigger');
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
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

  KeyEventResult _handleFocusKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && _pointerFocus) {
      setState(() {
        _pointerFocus = false;
      });
    }
    if (widget.onKeyEvent != null) {
      final KeyEventResult result = widget.onKeyEvent!(node, event);
      if (result != KeyEventResult.ignored) {
        return result;
      }
    }
    if (event is KeyDownEvent &&
        widget.enabled &&
        widget.onTap != null &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      widget.onTap!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedSelectMetrics metrics =
        _SeedSelectMetrics.resolve(widget.size, radii);
    final bool disabled = !widget.enabled;
    final bool interactive =
        widget.enabled && !widget.readOnly && widget.onTap != null;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool showingPlaceholder =
        widget.value == null || widget.value!.isEmpty;
    final Color background =
        disabled || widget.readOnly ? colors.bgDisabled : colors.bgTransparent;
    final Color pressedBackground = disabled || widget.readOnly
        ? colors.bgDisabled
        : colors.bgTransparentPressed;
    final Color valueColor = disabled
        ? colors.fgDisabled
        : widget.readOnly
            ? colors.fgNeutral
            : showingPlaceholder
                ? colors.fgPlaceholder
                : colors.fgNeutral;
    final Color placeholderColor =
        disabled ? colors.fgDisabled : colors.fgPlaceholder;
    final Color iconColor =
        disabled ? colors.fgDisabled : colors.fgNeutralMuted;
    final BorderRadius borderRadius =
        BorderRadius.circular(metrics.triggerRadius);
    final BoxBorder border = Border.all(
      color: widget.invalid
          ? colors.strokeCriticalSolid
          : colors.strokeNeutralWeak,
      width: widget.invalid ? 2 : 1,
    );
    final TextStyle valueStyle = SeedTypography.fromScale(
      metrics.valueScale,
      weight: SeedTypography.regular,
    ).copyWith(color: valueColor);
    final TextStyle placeholderStyle = SeedTypography.fromScale(
      metrics.valueScale,
      weight: SeedTypography.regular,
    ).copyWith(color: placeholderColor);
    final double targetScale = _pressed && !reduceMotion ? _pressedScale : 1;

    final Widget valueWidget = showingPlaceholder
        ? Text(
            widget.placeholder ?? '',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: placeholderStyle,
          )
        : Text(
            widget.value!,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: valueStyle,
          );

    final Widget suffix = AnimatedRotation(
      turns: widget.open ? 0.5 : 0,
      duration: reduceMotion
          ? Duration.zero
          : widget.open
              ? SeedMotion.d3
              : SeedMotion.d2,
      curve: SeedMotion.easing,
      child: SizedBox(
        width: metrics.iconSize,
        height: metrics.iconSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              color: iconColor,
              size: metrics.iconSize,
            ),
            child: widget.suffixIcon ?? const Icon(Icons.expand_more),
          ),
        ),
      ),
    );

    final List<Widget> rowChildren = <Widget>[];
    final Widget? triggerPrefixIcon = widget.prefixIcon;
    if (triggerPrefixIcon != null) {
      rowChildren.add(
        SizedBox(
          width: metrics.iconSize,
          height: metrics.iconSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: iconColor,
                size: metrics.iconSize,
              ),
              child: triggerPrefixIcon,
            ),
          ),
        ),
      );
      rowChildren.add(SizedBox(width: metrics.triggerGap));
    }
    rowChildren.add(Expanded(child: valueWidget));
    rowChildren.add(SizedBox(width: metrics.triggerGap));
    rowChildren.add(suffix);

    final Widget contentRow = ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowChildren,
      ),
    );

    final Widget scaledContent = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: targetScale),
      duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: contentRow,
    );

    final String? resolvedSemanticLabel =
        widget.semanticLabel ?? widget.placeholder;
    final String? resolvedSemanticValue = widget.semanticLabel != null
        ? (showingPlaceholder ? widget.placeholder : widget.value)
        : null;

    final Widget surface = ExcludeFocus(
      child: SeedPressSurface(
        onTap: interactive
            ? () {
                if (!_pointerFocus) {
                  setState(() {
                    _pointerFocus = true;
                  });
                }
                _effectiveFocusNode.requestFocus();
                widget.onTap?.call();
              }
            : null,
        enabled: widget.enabled,
        scaleOnPress: false,
        backgroundColor: background,
        pressedBackgroundColor: pressedBackground,
        borderRadius: borderRadius,
        border: border,
        padding: EdgeInsets.symmetric(horizontal: metrics.triggerPaddingX),
        minHeight: metrics.triggerHeight,
        semanticLabel: resolvedSemanticLabel,
        isButton: true,
        cursor: disabled
            ? SystemMouseCursors.forbidden
            : widget.readOnly
                ? SystemMouseCursors.basic
                : interactive
                    ? SystemMouseCursors.click
                    : SystemMouseCursors.basic,
        onPressStateChanged: _handlePressStateChanged,
        child: SizedBox(
          height: metrics.triggerHeight,
          child: scaledContent,
        ),
      ),
    );

    final Widget focusable = Focus(
      focusNode: _effectiveFocusNode,
      autofocus: widget.autofocus,
      canRequestFocus: widget.enabled,
      onKeyEvent: _handleFocusKeyEvent,
      onFocusChange: (bool focused) {
        if (_focused != focused || (!focused && _pointerFocus)) {
          setState(() {
            _focused = focused;
            if (!focused) {
              _pointerFocus = false;
            }
          });
        }
      },
      child: CustomPaint(
        foregroundPainter: _focused &&
                widget.enabled &&
                !_pointerFocus &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional
            ? _SeedSelectFocusRingPainter(
                color: colors.strokeFocusRing,
                borderRadius: borderRadius,
              )
            : null,
        child: Semantics(
          expanded: widget.open,
          value: resolvedSemanticValue,
          readOnly: widget.readOnly ? true : null,
          validationResult: widget.invalid
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: surface,
        ),
      ),
    );

    return focusable;
  }
}

class SeedSelectGroup extends StatelessWidget {
  const SeedSelectGroup({
    super.key,
    this.label,
    required this.children,
  });

  final String? label;
  final List<SeedSelectItem> children;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedSelectMetrics metrics =
        _SeedSelectMetrics.resolve(SeedSelectSize.large, radii);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (label != null && label!.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _dimensionX4,
                vertical: metrics.groupLabelPaddingY,
              ),
              child: ExcludeSemantics(
                child: Text(
                  label!,
                  style: SeedTypography.fromScale(
                    metrics.groupLabelScale,
                    weight: metrics.groupLabelWeight,
                  ).copyWith(color: colors.fgNeutralSubtle),
                ),
              ),
            ),
          for (final SeedSelectItem item in children) item,
        ],
      ),
    );
  }
}

class SeedSelectItem extends StatefulWidget {
  const SeedSelectItem({
    super.key,
    required this.value,
    this.label,
    this.child,
    this.textValue,
    this.typeaheadLabel,
    this.description,
    this.prefixIcon,
    this.indicator,
    this.groupLabel,
    this.enabled = true,
    this.selected = false,
    this.highlighted = false,
    this.size,
    this.onTap,
    this.semanticLabel,
  }) : assert(
          label != null || child != null,
          'SeedSelectItem requires a label or child.',
        );

  final String value;
  final String? label;
  final Widget? child;
  final String? textValue;
  final String? typeaheadLabel;
  final String? description;
  final Widget? prefixIcon;
  final Widget? indicator;
  final String? groupLabel;
  final bool enabled;
  final bool selected;
  final bool highlighted;
  final SeedSelectSize? size;
  final VoidCallback? onTap;
  final String? semanticLabel;

  String get resolvedTextValue => textValue ?? label ?? value;

  @override
  State<SeedSelectItem> createState() => _SeedSelectItemState();
}

class _SeedSelectItemState extends State<SeedSelectItem> {
  bool _pressed = false;
  double _pressedScale = SeedMotion.pressScale;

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

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedSelectItemScope? scope = _SeedSelectItemScope.maybeOf(context);
    final SeedSelectSize size =
        widget.size ?? scope?.size ?? SeedSelectSize.large;
    final _SeedSelectMetrics metrics = _SeedSelectMetrics.resolve(size, radii);
    final bool selected = scope?.selected ?? widget.selected;
    final bool highlighted = scope?.highlighted ?? widget.highlighted;
    final bool enabled = (scope?.enabled ?? true) && widget.enabled;
    final VoidCallback? resolvedOnTap = scope?.onTap ?? widget.onTap;
    final bool interactive = enabled && resolvedOnTap != null;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color backgroundColor = enabled && (_pressed || highlighted)
        ? colors.bgTransparentPressed
        : colors.bgTransparent;
    final Color pressedBackgroundColor =
        enabled ? colors.bgTransparentPressed : colors.bgTransparent;
    final Color labelColor = enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color contentColor = enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color descriptionColor =
        enabled ? colors.fgNeutralSubtle : colors.fgDisabled;
    final TextStyle labelStyle = SeedTypography.fromScale(
      metrics.itemLabelScale,
      weight: SeedTypography.regular,
    ).copyWith(color: labelColor);
    final TextStyle descriptionStyle = SeedTypography.fromScale(
      metrics.itemDescriptionScale,
      weight: SeedTypography.regular,
    ).copyWith(color: descriptionColor);

    final Widget labelWidget = widget.label != null
        ? Text(widget.label!, style: labelStyle)
        : DefaultTextStyle(style: labelStyle, child: widget.child!);

    final List<Widget> rowChildren = <Widget>[];
    final Widget? itemPrefixIcon = widget.prefixIcon;
    if (itemPrefixIcon != null) {
      rowChildren.add(
        SizedBox(
          width: metrics.itemPrefixSize,
          height: metrics.itemPrefixSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: contentColor,
                size: metrics.itemPrefixSize,
              ),
              child: itemPrefixIcon,
            ),
          ),
        ),
      );
      rowChildren.add(SizedBox(width: metrics.itemGap));
    }
    rowChildren.add(
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _dimensionX0_5,
          children: <Widget>[
            labelWidget,
            if (widget.description != null)
              Text(widget.description!, style: descriptionStyle),
          ],
        ),
      ),
    );
    if (selected) {
      rowChildren.add(SizedBox(width: metrics.itemGap));
      rowChildren.add(
        SizedBox(
          width: metrics.itemIndicatorSize,
          height: metrics.itemIndicatorSize,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: contentColor,
                size: metrics.itemIndicatorSize,
              ),
              child: widget.indicator ?? const Icon(Icons.check),
            ),
          ),
        ),
      );
    }

    final Widget content = ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowChildren,
      ),
    );
    final double targetScale = _pressed && !reduceMotion ? _pressedScale : 1;
    final Widget scaledContent = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: targetScale),
      duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: content,
    );

    final Widget surface = ExcludeFocus(
      child: SeedPressSurface(
        onTap: interactive ? resolvedOnTap : null,
        enabled: enabled,
        scaleOnPress: false,
        backgroundColor: backgroundColor,
        pressedBackgroundColor: pressedBackgroundColor,
        borderRadius: BorderRadius.circular(radii.r3),
        padding: EdgeInsets.symmetric(
          horizontal: _dimensionX2,
          vertical: metrics.itemPaddingY,
        ),
        semanticLabel: widget.semanticLabel ?? widget.resolvedTextValue,
        isButton: true,
        cursor: interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onPressStateChanged: _handlePressStateChanged,
        child: scaledContent,
      ),
    );

    final VoidCallback? handleHover = scope?.onHover;
    final Widget hoverable = MouseRegion(
      onEnter: enabled && handleHover != null ? (_) => handleHover() : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX2),
        child: surface,
      ),
    );

    final String? resolvedSemanticLabel =
        widget.semanticLabel ?? widget.resolvedTextValue;
    final String? resolvedSemanticHint =
        widget.semanticLabel == null ? widget.description : null;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: enabled,
      label: resolvedSemanticLabel,
      hint: resolvedSemanticHint,
      onTap: interactive ? resolvedOnTap : null,
      child: hoverable,
    );
  }
}

class _SeedSelectGroupData {
  const _SeedSelectGroupData({
    this.label,
    required this.items,
  });

  final String? label;
  final List<SeedSelectItem> items;
}

class _SeedSelectItemScope extends InheritedWidget {
  const _SeedSelectItemScope({
    required this.selected,
    required this.highlighted,
    required this.enabled,
    required this.size,
    required this.onTap,
    required this.onHover,
    required super.child,
  });

  final bool selected;
  final bool highlighted;
  final bool enabled;
  final SeedSelectSize size;
  final VoidCallback onTap;
  final VoidCallback onHover;

  static _SeedSelectItemScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedSelectItemScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedSelectItemScope oldWidget) {
    return selected != oldWidget.selected ||
        highlighted != oldWidget.highlighted ||
        enabled != oldWidget.enabled ||
        size != oldWidget.size ||
        onTap != oldWidget.onTap ||
        onHover != oldWidget.onHover;
  }
}

class _SeedSelectMenu extends StatelessWidget {
  const _SeedSelectMenu({
    required this.width,
    required this.maxHeight,
    required this.backgroundColor,
    required this.shadowColor,
    required this.borderRadius,
    required this.itemKeys,
    required this.groups,
    required this.size,
    required this.activeIndex,
    required this.isSelected,
    required this.semanticLabel,
    required this.onHover,
    required this.onTap,
  });

  final double width;
  final double maxHeight;
  final Color backgroundColor;
  final Color shadowColor;
  final BorderRadius borderRadius;
  final Map<int, GlobalKey> itemKeys;
  final List<_SeedSelectGroupData> groups;
  final SeedSelectSize size;
  final int? activeIndex;
  final bool Function(SeedSelectItem item) isSelected;
  final String? semanticLabel;
  final void Function(int index, SeedSelectItem item) onHover;
  final ValueChanged<SeedSelectItem> onTap;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedSelectMetrics metrics = _SeedSelectMetrics.resolve(size, radii);
    final List<Widget> groupWidgets = <Widget>[];
    int flatIndex = 0;
    for (int groupIndex = 0; groupIndex < groups.length; groupIndex++) {
      final _SeedSelectGroupData group = groups[groupIndex];
      if (groupIndex > 0) {
        groupWidgets.add(const SizedBox(height: _dimensionX2));
        groupWidgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _dimensionX4),
            child: SizedBox(
              height: _dividerHeight,
              child: ColoredBox(color: colors.strokeNeutralMuted),
            ),
          ),
        );
        groupWidgets.add(const SizedBox(height: _dimensionX2));
      }
      final List<Widget> groupChildren = <Widget>[];
      if (group.label != null && group.label!.isNotEmpty) {
        groupChildren.add(
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _dimensionX4,
              vertical: metrics.groupLabelPaddingY,
            ),
            child: ExcludeSemantics(
              child: Text(
                group.label!,
                style: SeedTypography.fromScale(
                  metrics.groupLabelScale,
                  weight: metrics.groupLabelWeight,
                ).copyWith(color: colors.fgNeutralSubtle),
              ),
            ),
          ),
        );
      }
      for (final SeedSelectItem item in group.items) {
        final int index = flatIndex;
        flatIndex++;
        final bool selected = isSelected(item);
        final bool highlighted = activeIndex == index;
        groupChildren.add(
          KeyedSubtree(
            key: itemKeys.putIfAbsent(index, () => GlobalKey()),
            child: _SeedSelectItemScope(
              selected: selected,
              highlighted: highlighted,
              enabled: item.enabled,
              size: size,
              onTap: () => onTap(item),
              onHover: () => onHover(index, item),
              child: item,
            ),
          ),
        );
      }
      groupWidgets.add(
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: group.label,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: groupChildren,
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Container(
        key: const ValueKey<String>('seed_select_menu'),
        width: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: shadowColor,
              offset: const Offset(0, _shadowOffsetY),
              blurRadius: _shadowBlur,
            ),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: _dimensionX2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: groupWidgets,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedSelectMetrics {
  const _SeedSelectMetrics({
    required this.triggerHeight,
    required this.triggerGap,
    required this.triggerPaddingX,
    required this.triggerRadius,
    required this.valueScale,
    required this.iconSize,
    required this.itemPaddingY,
    required this.itemGap,
    required this.itemPrefixSize,
    required this.itemIndicatorSize,
    required this.itemLabelScale,
    required this.itemDescriptionScale,
    required this.groupLabelPaddingY,
    required this.groupLabelScale,
    required this.groupLabelWeight,
  });

  final double triggerHeight;
  final double triggerGap;
  final double triggerPaddingX;
  final double triggerRadius;
  final int valueScale;
  final double iconSize;
  final double itemPaddingY;
  final double itemGap;
  final double itemPrefixSize;
  final double itemIndicatorSize;
  final int itemLabelScale;
  final int itemDescriptionScale;
  final double groupLabelPaddingY;
  final int groupLabelScale;
  final FontWeight groupLabelWeight;

  static _SeedSelectMetrics resolve(
    SeedSelectSize size,
    SeedRadii radii,
  ) {
    switch (size) {
      case SeedSelectSize.large:
        return _SeedSelectMetrics(
          triggerHeight: _dimensionX13,
          triggerGap: _dimensionX2_5,
          triggerPaddingX: _dimensionX4,
          triggerRadius: radii.r3,
          valueScale: 5,
          iconSize: _dimensionX5,
          itemPaddingY: _dimensionX3,
          itemGap: _dimensionX3,
          itemPrefixSize: _itemPrefixLarge,
          itemIndicatorSize: _dimensionX3_5,
          itemLabelScale: 5,
          itemDescriptionScale: 3,
          groupLabelPaddingY: _dimensionX2_5,
          groupLabelScale: 4,
          groupLabelWeight: SeedTypography.medium,
        );
      case SeedSelectSize.medium:
        return _SeedSelectMetrics(
          triggerHeight: _dimensionX10,
          triggerGap: _dimensionX2,
          triggerPaddingX: _dimensionX3_5,
          triggerRadius: radii.r2,
          valueScale: 4,
          iconSize: _dimensionX4,
          itemPaddingY: _dimensionX2_5,
          itemGap: _dimensionX2,
          itemPrefixSize: _dimensionX4_5,
          itemIndicatorSize: _dimensionX3,
          itemLabelScale: 4,
          itemDescriptionScale: 2,
          groupLabelPaddingY: _dimensionX2,
          groupLabelScale: 3,
          groupLabelWeight: SeedTypography.regular,
        );
    }
  }
}

class _SeedSelectFocusRingPainter extends CustomPainter {
  const _SeedSelectFocusRingPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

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
    final BorderRadius ringRadius = BorderRadius.only(
      topLeft: Radius.circular(borderRadius.topLeft.x + offset),
      topRight: Radius.circular(borderRadius.topRight.x + offset),
      bottomLeft: Radius.circular(borderRadius.bottomLeft.x + offset),
      bottomRight: Radius.circular(borderRadius.bottomRight.x + offset),
    );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(ringRadius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(covariant _SeedSelectFocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
