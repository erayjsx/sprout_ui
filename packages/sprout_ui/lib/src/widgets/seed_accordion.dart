import 'dart:math' as math;

import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedAccordionVariant { inline, separated }

enum SeedAccordionSize { medium, large, responsive }

const double _responsiveBreakpoint = 768;

class SeedAccordion extends StatefulWidget {
  const SeedAccordion({
    super.key,
    required this.children,
    this.values,
    this.defaultValues = const <String>[],
    this.onValuesChange,
    this.multiple = false,
    this.disabled = false,
    this.variant = SeedAccordionVariant.inline,
    this.size = SeedAccordionSize.medium,
    this.semanticLabel,
  });

  final List<Widget> children;
  final List<String>? values;
  final List<String> defaultValues;
  final ValueChanged<List<String>>? onValuesChange;
  final bool multiple;
  final bool disabled;
  final SeedAccordionVariant variant;
  final SeedAccordionSize size;
  final String? semanticLabel;

  @override
  State<SeedAccordion> createState() => _SeedAccordionState();
}

class _SeedAccordionState extends State<SeedAccordion> {
  late List<String> _uncontrolledValues;
  final Map<String, _SeedAccordionFocusEntry> _focusEntries =
      <String, _SeedAccordionFocusEntry>{};

  @override
  void initState() {
    super.initState();
    _uncontrolledValues = List<String>.of(widget.defaultValues);
  }

  List<String> get _rawValues => widget.values ?? _uncontrolledValues;

  List<String> get _effectiveValues {
    final List<String> raw = _rawValues;
    return widget.multiple ? raw : raw.take(1).toList();
  }

  void _toggleValue(String value) {
    if (widget.disabled) {
      return;
    }
    final List<String> current = _effectiveValues;
    late final List<String> next;
    if (widget.multiple) {
      next = current.contains(value)
          ? current.where((String item) => item != value).toList()
          : <String>[...current, value];
    } else if (current.isNotEmpty && current.first == value) {
      next = <String>[];
    } else {
      next = <String>[value];
    }
    if (widget.values == null) {
      setState(() {
        _uncontrolledValues = next;
      });
    }
    widget.onValuesChange?.call(List<String>.of(next));
  }

  void _registerFocus(String value, int index, FocusNode node, bool enabled) {
    _focusEntries[value] = _SeedAccordionFocusEntry(
      value: value,
      index: index,
      node: node,
      enabled: enabled,
    );
  }

  void _updateFocus(String value, int index, FocusNode node, bool enabled) {
    _registerFocus(value, index, node, enabled);
  }

  void _unregisterFocus(String value, FocusNode node) {
    final _SeedAccordionFocusEntry? entry = _focusEntries[value];
    if (entry != null && identical(entry.node, node)) {
      _focusEntries.remove(value);
    }
  }

  List<_SeedAccordionFocusEntry> _enabledFocusEntries() {
    final List<_SeedAccordionFocusEntry> entries = _focusEntries.values
        .where((_SeedAccordionFocusEntry entry) => entry.enabled)
        .toList()
      ..sort((_SeedAccordionFocusEntry a, _SeedAccordionFocusEntry b) =>
          a.index.compareTo(b.index));
    return entries;
  }

  void _focusRelative(String value, int delta) {
    final List<_SeedAccordionFocusEntry> entries = _enabledFocusEntries();
    if (entries.isEmpty) {
      return;
    }
    final int currentIndex = entries
        .indexWhere((_SeedAccordionFocusEntry entry) => entry.value == value);
    if (currentIndex == -1) {
      entries.first.node.requestFocus();
      return;
    }
    final int nextIndex =
        (currentIndex + delta + entries.length) % entries.length;
    entries[nextIndex].node.requestFocus();
  }

  void _focusFirst() {
    final List<_SeedAccordionFocusEntry> entries = _enabledFocusEntries();
    if (entries.isNotEmpty) {
      entries.first.node.requestFocus();
    }
  }

  void _focusLast() {
    final List<_SeedAccordionFocusEntry> entries = _enabledFocusEntries();
    if (entries.isNotEmpty) {
      entries.last.node.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> openValues = _effectiveValues.toSet();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final SeedAccordionSize resolvedSize =
            _resolveSize(widget.size, constraints);
        final _SeedAccordionMetrics metrics =
            _SeedAccordionMetrics.resolve(resolvedSize);
        final double gap = widget.variant == SeedAccordionVariant.separated
            ? metrics.sectionGap
            : 0;
        final List<Widget> children = <Widget>[];
        for (int index = 0; index < widget.children.length; index++) {
          if (index > 0 && gap > 0) {
            children.add(SizedBox(height: gap));
          }
          children.add(
            _SeedAccordionItemPosition(
              index: index,
              isLast: index == widget.children.length - 1,
              child: _SeedAccordionScope(
                variant: widget.variant,
                metrics: metrics,
                disabled: widget.disabled,
                openValues: openValues,
                toggle: _toggleValue,
                registerFocus: _registerFocus,
                updateFocus: _updateFocus,
                unregisterFocus: _unregisterFocus,
                focusRelative: _focusRelative,
                focusFirst: _focusFirst,
                focusLast: _focusLast,
                child: widget.children[index],
              ),
            ),
          );
        }
        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
      },
    );
  }

  static SeedAccordionSize _resolveSize(
    SeedAccordionSize size,
    BoxConstraints constraints,
  ) {
    if (size != SeedAccordionSize.responsive) {
      return size;
    }
    final bool isWide = constraints.hasBoundedWidth &&
        constraints.maxWidth >= _responsiveBreakpoint;
    return isWide ? SeedAccordionSize.large : SeedAccordionSize.medium;
  }
}

class _SeedAccordionFocusEntry {
  const _SeedAccordionFocusEntry({
    required this.value,
    required this.index,
    required this.node,
    required this.enabled,
  });

  final String value;
  final int index;
  final FocusNode node;
  final bool enabled;
}

class _SeedAccordionMetrics {
  const _SeedAccordionMetrics({
    required this.paddingY,
    required this.titleScale,
    required this.descriptionScale,
    required this.suffixIconSize,
    required this.sectionGap,
  });

  final double paddingY;
  final int titleScale;
  final int descriptionScale;
  final double suffixIconSize;
  final double sectionGap;

  static const double pressedMarginX = 6;
  static const double pressedPaddingX = 10;
  static const double triggerPaddingX = 16;
  static const double pressedCornerRadius = 10;
  static const double prefixGap = 12;
  static const double prefixIconSize = 22;
  static const double suffixGap = 12;
  static const double bodyGap = 2;
  static const double dividerPaddingX = 12;
  static const double dividerHeight = 1;
  static const double borderWidth = 1;

  static _SeedAccordionMetrics resolve(SeedAccordionSize size) {
    switch (size) {
      case SeedAccordionSize.medium:
        return const _SeedAccordionMetrics(
          paddingY: 16,
          titleScale: 5,
          descriptionScale: 3,
          suffixIconSize: 20,
          sectionGap: 12,
        );
      case SeedAccordionSize.large:
        return const _SeedAccordionMetrics(
          paddingY: 20,
          titleScale: 7,
          descriptionScale: 5,
          suffixIconSize: 24,
          sectionGap: 16,
        );
      case SeedAccordionSize.responsive:
        return const _SeedAccordionMetrics(
          paddingY: 16,
          titleScale: 5,
          descriptionScale: 3,
          suffixIconSize: 20,
          sectionGap: 12,
        );
    }
  }
}

class _SeedAccordionScope extends InheritedWidget {
  const _SeedAccordionScope({
    required this.variant,
    required this.metrics,
    required this.disabled,
    required this.openValues,
    required this.toggle,
    required this.registerFocus,
    required this.updateFocus,
    required this.unregisterFocus,
    required this.focusRelative,
    required this.focusFirst,
    required this.focusLast,
    required super.child,
  });

  final SeedAccordionVariant variant;
  final _SeedAccordionMetrics metrics;
  final bool disabled;
  final Set<String> openValues;
  final ValueChanged<String> toggle;
  final void Function(String value, int index, FocusNode node, bool enabled)
      registerFocus;
  final void Function(String value, int index, FocusNode node, bool enabled)
      updateFocus;
  final void Function(String value, FocusNode node) unregisterFocus;
  final void Function(String value, int delta) focusRelative;
  final VoidCallback focusFirst;
  final VoidCallback focusLast;

  static _SeedAccordionScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedAccordionScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedAccordionScope oldWidget) {
    return variant != oldWidget.variant ||
        disabled != oldWidget.disabled ||
        metrics.paddingY != oldWidget.metrics.paddingY ||
        metrics.titleScale != oldWidget.metrics.titleScale ||
        metrics.descriptionScale != oldWidget.metrics.descriptionScale ||
        metrics.suffixIconSize != oldWidget.metrics.suffixIconSize ||
        metrics.sectionGap != oldWidget.metrics.sectionGap ||
        !_setEquals(openValues, oldWidget.openValues);
  }

  static bool _setEquals(Set<String> a, Set<String> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (final String value in a) {
      if (!b.contains(value)) {
        return false;
      }
    }
    return true;
  }
}

class _SeedAccordionItemPosition extends InheritedWidget {
  const _SeedAccordionItemPosition({
    required this.index,
    required this.isLast,
    required super.child,
  });

  final int index;
  final bool isLast;

  static _SeedAccordionItemPosition? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedAccordionItemPosition>();
  }

  @override
  bool updateShouldNotify(covariant _SeedAccordionItemPosition oldWidget) {
    return index != oldWidget.index || isLast != oldWidget.isLast;
  }
}

class SeedAccordionItem extends StatefulWidget {
  const SeedAccordionItem({
    super.key,
    required this.value,
    required this.title,
    this.description,
    this.prefix,
    this.suffixIcon,
    required this.content,
    this.disabled = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String value;
  final String title;
  final String? description;
  final Widget? prefix;
  final Widget? suffixIcon;
  final Widget content;
  final bool disabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedAccordionItem> createState() => _SeedAccordionItemState();
}

class _SeedAccordionItemState extends State<SeedAccordionItem> {
  late final FocusNode _internalFocusNode;
  bool _pressed = false;
  bool _hovered = false;
  _SeedAccordionScope? _scope;
  _SeedAccordionItemPosition? _order;
  bool _registered = false;
  _SeedAccordionScope? _registeredScope;
  FocusNode? _registeredNode;
  String? _registeredValue;
  int _registeredIndex = -1;
  bool _registeredEnabled = false;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  @override
  void initState() {
    super.initState();
    _internalFocusNode =
        FocusNode(debugLabel: 'SeedAccordionItem-${widget.value}');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = _SeedAccordionScope.maybeOf(context);
    _order = _SeedAccordionItemPosition.maybeOf(context);
    final bool disabled = widget.disabled || (_scope?.disabled ?? false);
    if (disabled) {
      _pressed = false;
      _hovered = false;
    }
    _syncRegistration();
  }

  @override
  void didUpdateWidget(covariant SeedAccordionItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && !oldWidget.disabled) {
      _pressed = false;
      _hovered = false;
    }
    if (oldWidget.value != widget.value ||
        oldWidget.disabled != widget.disabled ||
        oldWidget.focusNode != widget.focusNode) {
      _syncRegistration();
    }
  }

  void _syncRegistration() {
    final _SeedAccordionScope? scope = _scope;
    final _SeedAccordionItemPosition? order = _order;
    if (scope == null || order == null) {
      _removeRegistration();
      return;
    }
    final FocusNode node = _focusNode;
    final bool enabled = !(widget.disabled || scope.disabled);
    if (_registered &&
        (!identical(scope, _registeredScope) ||
            !identical(node, _registeredNode) ||
            widget.value != _registeredValue)) {
      _removeRegistration();
    }
    if (!_registered) {
      scope.registerFocus(widget.value, order.index, node, enabled);
      _registered = true;
      _registeredScope = scope;
      _registeredNode = node;
      _registeredValue = widget.value;
      _registeredIndex = order.index;
      _registeredEnabled = enabled;
      return;
    }
    if (_registeredIndex != order.index || _registeredEnabled != enabled) {
      scope.updateFocus(widget.value, order.index, node, enabled);
      _registeredIndex = order.index;
      _registeredEnabled = enabled;
    }
  }

  void _removeRegistration() {
    if (_registered &&
        _registeredScope != null &&
        _registeredValue != null &&
        _registeredNode != null) {
      _registeredScope!.unregisterFocus(_registeredValue!, _registeredNode!);
    }
    _registered = false;
    _registeredScope = null;
    _registeredNode = null;
    _registeredValue = null;
    _registeredIndex = -1;
    _registeredEnabled = false;
  }

  @override
  void dispose() {
    _removeRegistration();
    _internalFocusNode.dispose();
    super.dispose();
  }

  void _handlePressStateChanged(bool pressed) {
    if (_pressed == pressed) {
      return;
    }
    setState(() {
      _pressed = pressed;
    });
  }

  void _handleHoverChanged(bool hovered) {
    if (!mounted) {
      return;
    }
    final bool enabled = !(widget.disabled || (_scope?.disabled ?? false));
    if (!enabled || _hovered == hovered) {
      return;
    }
    setState(() {
      _hovered = hovered;
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final _SeedAccordionScope? scope = _scope;
    if (scope == null) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      scope.focusRelative(widget.value, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      scope.focusRelative(widget.value, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      scope.focusFirst();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      scope.focusLast();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedAccordionScope? scope = _SeedAccordionScope.maybeOf(context);
    final _SeedAccordionItemPosition? order =
        _SeedAccordionItemPosition.maybeOf(context);
    final SeedAccordionVariant variant =
        scope?.variant ?? SeedAccordionVariant.inline;
    final _SeedAccordionMetrics metrics = scope?.metrics ??
        _SeedAccordionMetrics.resolve(SeedAccordionSize.medium);
    final bool enabled = !(widget.disabled || (scope?.disabled ?? false));
    final bool open = scope?.openValues.contains(widget.value) ?? false;
    final bool isLast = order?.isLast ?? true;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Color titleColor = enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color descriptionColor =
        enabled ? colors.fgNeutralSubtle : colors.fgDisabled;
    final Color prefixColor = titleColor;
    final Color suffixColor =
        enabled ? colors.fgNeutralSubtle : colors.fgDisabled;

    final TextStyle titleStyle = SeedTypography.fromScale(
      metrics.titleScale,
      weight: SeedTypography.medium,
    ).copyWith(color: titleColor);
    final TextStyle descriptionStyle = SeedTypography.fromScale(
      metrics.descriptionScale,
      weight: SeedTypography.medium,
    ).copyWith(color: descriptionColor);

    final Widget? prefixWidget = widget.prefix == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(
              right: _SeedAccordionMetrics.prefixGap,
            ),
            child: IconTheme(
              data: IconThemeData(
                color: prefixColor,
                size: _SeedAccordionMetrics.prefixIconSize,
              ),
              child: widget.prefix!,
            ),
          );

    final Widget suffixIcon =
        widget.suffixIcon ?? const Icon(Icons.keyboard_arrow_down);
    final Widget suffixWidget = Padding(
      padding: const EdgeInsets.only(
        left: _SeedAccordionMetrics.suffixGap,
      ),
      child: SizedBox(
        width: metrics.suffixIconSize,
        height: metrics.suffixIconSize,
        child: IconTheme(
          data: IconThemeData(
            color: suffixColor,
            size: metrics.suffixIconSize,
          ),
          child: ClipRect(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: open ? 1 : 0),
              duration: reduceMotion ? Duration.zero : SeedMotion.d6,
              curve: SeedMotion.easing,
              builder: (BuildContext context, double value, Widget? child) {
                return Transform.rotate(
                  angle: math.pi * value,
                  child: child,
                );
              },
              child: Center(child: suffixIcon),
            ),
          ),
        ),
      ),
    );

    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.title, style: titleStyle),
        if (widget.description != null) ...<Widget>[
          const SizedBox(height: _SeedAccordionMetrics.bodyGap),
          Text(widget.description!, style: descriptionStyle),
        ],
      ],
    );

    final Widget contentRow = Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (prefixWidget != null) prefixWidget,
        Expanded(child: body),
        suffixWidget,
      ],
    );

    final double titleLineHeight =
        (titleStyle.fontSize ?? 0) * (titleStyle.height ?? 1);
    final double descriptionLineHeight = widget.description == null
        ? 0
        : (descriptionStyle.fontSize ?? 0) * (descriptionStyle.height ?? 1);
    final double bodyHeight = titleLineHeight +
        (widget.description == null
            ? 0
            : _SeedAccordionMetrics.bodyGap + descriptionLineHeight);
    final double contentHeight = math.max(
      bodyHeight,
      math.max(
        widget.prefix == null ? 0 : _SeedAccordionMetrics.prefixIconSize,
        metrics.suffixIconSize,
      ),
    );

    final bool separated = variant == SeedAccordionVariant.separated;
    final Widget trigger = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width =
            constraints.hasBoundedWidth ? constraints.maxWidth : 0;
        final double height = contentHeight + metrics.paddingY * 2;
        final double targetScale = _pressed && enabled && !reduceMotion
            ? SeedMotion.scaleForSize(Size(width, height))
            : 1;
        final Widget scaledContent = AnimatedScale(
          scale: targetScale,
          duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
          curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
          child: contentRow,
        );
        final bool highlighted = enabled && (_pressed || _hovered);
        final Widget innerSurface = AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
          curve: SeedMotion.easing,
          margin: EdgeInsets.symmetric(
            horizontal: separated ? 0 : _SeedAccordionMetrics.pressedMarginX,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: separated
                ? _SeedAccordionMetrics.triggerPaddingX
                : _SeedAccordionMetrics.pressedPaddingX,
            vertical: metrics.paddingY,
          ),
          decoration: BoxDecoration(
            color: highlighted
                ? colors.bgTransparentPressed
                : colors.bgTransparent,
            borderRadius: BorderRadius.circular(
              separated ? 0 : _SeedAccordionMetrics.pressedCornerRadius,
            ),
          ),
          child: scaledContent,
        );
        return MouseRegion(
          onEnter: enabled ? (_) => _handleHoverChanged(true) : null,
          onExit: enabled ? (_) => _handleHoverChanged(false) : null,
          child: SeedPressSurface(
            onTap: enabled && scope != null
                ? () => scope.toggle(widget.value)
                : null,
            enabled: enabled,
            scaleOnPress: false,
            backgroundColor: colors.bgTransparent,
            pressedBackgroundColor: colors.bgTransparent,
            padding: EdgeInsets.zero,
            semanticLabel: widget.semanticLabel,
            isButton: false,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            cursor: enabled ? null : SystemMouseCursors.forbidden,
            onPressStateChanged: enabled ? _handlePressStateChanged : null,
            child: innerSurface,
          ),
        );
      },
    );

    Widget interactiveTrigger = Semantics(
      container: true,
      header: true,
      button: true,
      expanded: open,
      enabled: enabled,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _handleKeyEvent,
        child: trigger,
      ),
    );
    if (!enabled) {
      interactiveTrigger = ExcludeFocus(child: interactiveTrigger);
    }

    final Widget panel = _SeedAccordionContent(
      open: open,
      reduceMotion: reduceMotion,
      child: Semantics(
        container: true,
        child: widget.content,
      ),
    );

    final List<Widget> itemChildren = <Widget>[
      interactiveTrigger,
      panel,
      if (variant == SeedAccordionVariant.inline && !isLast)
        Container(
          height: _SeedAccordionMetrics.dividerHeight,
          margin: const EdgeInsets.symmetric(
            horizontal: _SeedAccordionMetrics.dividerPaddingX,
          ),
          color: colors.strokeNeutralSubtle,
        ),
    ];

    Widget item = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: itemChildren,
    );

    if (variant == SeedAccordionVariant.separated) {
      item = Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radii.r3),
          border: Border.all(
            color: colors.strokeNeutralWeak,
            width: _SeedAccordionMetrics.borderWidth,
          ),
        ),
        child: item,
      );
    }

    return item;
  }
}

class _SeedAccordionContent extends StatefulWidget {
  const _SeedAccordionContent({
    required this.open,
    required this.reduceMotion,
    required this.child,
  });

  final bool open;
  final bool reduceMotion;
  final Widget child;

  @override
  State<_SeedAccordionContent> createState() => _SeedAccordionContentState();
}

class _SeedAccordionContentState extends State<_SeedAccordionContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late bool _visible;

  @override
  void initState() {
    super.initState();
    _visible = widget.open;
    _controller = AnimationController(
      vsync: this,
      duration: SeedMotion.d6,
      value: widget.open ? 1 : 0,
    );
    _sizeAnimation = _controller.drive(
      CurveTween(curve: SeedMotion.easing),
    );
  }

  @override
  void didUpdateWidget(covariant _SeedAccordionContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _controller.value = widget.open ? 1 : 0;
      _visible = widget.open;
      return;
    }
    if (widget.open == oldWidget.open) {
      if (oldWidget.reduceMotion != widget.reduceMotion) {
        _controller.value = widget.open ? 1 : 0;
        _visible = widget.open;
      }
      return;
    }
    if (widget.open) {
      _visible = true;
      _controller.forward();
    } else {
      _controller.reverse().whenCompleteOrCancel(() {
        if (!mounted || widget.open) {
          return;
        }
        setState(() {
          _visible = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) {
      return const SizedBox.shrink();
    }
    return SizeTransition(
      sizeFactor: _sizeAnimation,
      alignment: AlignmentDirectional.topStart,
      child: FadeTransition(
        opacity: _sizeAnimation,
        child: widget.child,
      ),
    );
  }
}
