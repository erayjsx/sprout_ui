import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';
import 'seed_radio.dart';

enum SeedSelectBoxMode { single, multiple, check }

enum SeedSelectBoxLayout { horizontal, vertical }

enum SeedSelectBoxControl { checkmark, radiomark, none }

enum SeedSelectBoxFooterVisibility { whenSelected, whenNotSelected, always }

const double _dimensionX0_5 = 2;
const double _dimensionX1 = 4;
const double _dimensionX1_5 = 6;
const double _dimensionX2_5 = 10;
const double _dimensionX3 = 12;
const double _dimensionX4 = 16;
const double _dimensionX5 = 20;
const double _prefixIconSize = 22;
const double _checkmarkSize = _dimensionX5;
const double _checkmarkIconSize = 15;
const double _borderWidth = 1;
const double _selectedBorderWidth = 2;
const Duration _footerExpandHeightDuration = Duration(milliseconds: 400);
const Duration _footerCollapseOpacityDuration = Duration(milliseconds: 400);

class SeedSelectBoxGroup extends StatefulWidget {
  const SeedSelectBoxGroup({
    super.key,
    this.mode = SeedSelectBoxMode.single,
    this.columns = 1,
    this.value,
    this.defaultValue,
    this.values,
    this.defaultValues = const <String>{},
    this.onValueChange,
    this.onValuesChange,
    this.disabled = false,
    this.enabled = true,
    this.semanticLabel,
    required this.children,
  }) : assert(
          columns >= 1 && columns <= 3,
          'columns must be between 1 and 3.',
        );

  final SeedSelectBoxMode mode;
  final int columns;
  final String? value;
  final String? defaultValue;
  final Set<String>? values;
  final Set<String> defaultValues;
  final ValueChanged<String>? onValueChange;
  final ValueChanged<Set<String>>? onValuesChange;
  final bool disabled;
  final bool enabled;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<SeedSelectBoxGroup> createState() => _SeedSelectBoxGroupState();
}

class _SeedSelectBoxGroupState extends State<SeedSelectBoxGroup> {
  String? _uncontrolledValue;
  Set<String> _uncontrolledValues = <String>{};

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
    _uncontrolledValues = <String>{...widget.defaultValues};
  }

  bool get _isDisabled => widget.disabled || !widget.enabled;

  String? get _resolvedValue => widget.value ?? _uncontrolledValue;

  Set<String> get _resolvedValues => widget.values ?? _uncontrolledValues;

  void _selectSingle(String next) {
    if (_isDisabled || _resolvedValue == next) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _uncontrolledValue = next;
      });
    }
    widget.onValueChange?.call(next);
  }

  void _toggleMultiple(String itemValue) {
    if (_isDisabled) {
      return;
    }
    final Set<String> next = <String>{..._resolvedValues};
    if (!next.add(itemValue)) {
      next.remove(itemValue);
    }
    if (widget.values == null) {
      setState(() {
        _uncontrolledValues = next;
      });
    }
    widget.onValuesChange?.call(Set<String>.unmodifiable(next));
  }

  Widget _buildGrid() {
    final List<Widget> children = widget.children;
    final int columns = widget.columns;
    if (columns == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _dimensionX3,
        children: children,
      );
    }
    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < children.length; index += columns) {
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: _dimensionX3));
      }
      final List<Widget> cells = <Widget>[];
      for (int column = 0; column < columns; column++) {
        if (column > 0) {
          cells.add(const SizedBox(width: _dimensionX3));
        }
        final int childIndex = index + column;
        cells.add(
          Expanded(
            child: childIndex < children.length
                ? children[childIndex]
                : const SizedBox.shrink(),
          ),
        );
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool disabled = _isDisabled;
    final SeedSelectBoxLayout layout = widget.columns > 1
        ? SeedSelectBoxLayout.vertical
        : SeedSelectBoxLayout.horizontal;
    final Widget scope = _SeedSelectBoxGroupScope(
      mode: widget.mode,
      layout: layout,
      disabled: disabled,
      singleValue: _resolvedValue,
      multiValues: _resolvedValues,
      selectSingle: _selectSingle,
      toggleMultiple: _toggleMultiple,
      child: _buildGrid(),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: !disabled,
      label: widget.semanticLabel,
      child: scope,
    );
  }
}

class _SeedSelectBoxGroupScope extends InheritedWidget {
  const _SeedSelectBoxGroupScope({
    required this.mode,
    required this.layout,
    required this.disabled,
    required this.singleValue,
    required this.multiValues,
    required this.selectSingle,
    required this.toggleMultiple,
    required super.child,
  });

  final SeedSelectBoxMode mode;
  final SeedSelectBoxLayout layout;
  final bool disabled;
  final String? singleValue;
  final Set<String> multiValues;
  final ValueChanged<String> selectSingle;
  final ValueChanged<String> toggleMultiple;

  static _SeedSelectBoxGroupScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedSelectBoxGroupScope>();
  }

  static bool _sameSet(Set<String> a, Set<String> b) {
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

  @override
  bool updateShouldNotify(covariant _SeedSelectBoxGroupScope oldWidget) {
    return mode != oldWidget.mode ||
        layout != oldWidget.layout ||
        disabled != oldWidget.disabled ||
        singleValue != oldWidget.singleValue ||
        !_sameSet(multiValues, oldWidget.multiValues);
  }
}

class SeedSelectBox extends StatefulWidget {
  const SeedSelectBox({
    super.key,
    this.value,
    this.mode,
    this.selected,
    this.defaultSelected = false,
    this.onChanged,
    this.title,
    this.titleChild,
    this.description,
    this.descriptionChild,
    this.prefix,
    this.avatar,
    this.badge,
    this.suffix,
    this.footer,
    this.footerVisibility = SeedSelectBoxFooterVisibility.whenSelected,
    this.control,
    this.layout,
    this.disabled = false,
    this.enabled = true,
    this.scaleOnPress = true,
    this.semanticLabel,
    this.semanticHint,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          title == null || titleChild == null,
          'Provide either title or titleChild, not both.',
        ),
        assert(
          description == null || descriptionChild == null,
          'Provide either description or descriptionChild, not both.',
        );

  final String? value;
  final SeedSelectBoxMode? mode;
  final bool? selected;
  final bool defaultSelected;
  final ValueChanged<bool>? onChanged;
  final String? title;
  final Widget? titleChild;
  final String? description;
  final Widget? descriptionChild;
  final Widget? prefix;
  final Widget? avatar;
  final Widget? badge;
  final Widget? suffix;
  final Widget? footer;
  final SeedSelectBoxFooterVisibility footerVisibility;
  final SeedSelectBoxControl? control;
  final SeedSelectBoxLayout? layout;
  final bool disabled;
  final bool enabled;
  final bool scaleOnPress;
  final String? semanticLabel;
  final String? semanticHint;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedSelectBox> createState() => _SeedSelectBoxState();
}

class _SeedSelectBoxState extends State<SeedSelectBox> {
  late bool _internalSelected;
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  bool _pressed = false;
  double _pressedScale = SeedMotion.pressScale;
  bool _hovered = false;
  bool _focused = false;
  _SeedSelectBoxGroupScope? _group;

  @override
  void initState() {
    super.initState();
    _internalSelected = widget.defaultSelected;
    _attachFocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _group = _SeedSelectBoxGroupScope.maybeOf(context);
    if (_isDisabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  void didUpdateWidget(covariant SeedSelectBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode();
      _attachFocusNode();
    }
    if (oldWidget.selected != widget.selected && widget.selected != null) {
      _internalSelected = widget.selected!;
    }
    if (_isDisabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  void dispose() {
    _detachFocusNode();
    super.dispose();
  }

  void _attachFocusNode() {
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
      _ownsFocusNode = false;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocusChange);
  }

  void _detachFocusNode() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
  }

  void _handleFocusChange() {
    if (!mounted) {
      return;
    }
    final bool focused = _focusNode.hasFocus;
    if (focused != _focused) {
      setState(() {
        _focused = focused;
      });
    }
  }

  SeedSelectBoxMode get _effectiveMode =>
      widget.mode ?? _group?.mode ?? SeedSelectBoxMode.check;

  SeedSelectBoxLayout get _effectiveLayout =>
      widget.layout ?? _group?.layout ?? SeedSelectBoxLayout.horizontal;

  SeedSelectBoxControl get _effectiveControl =>
      widget.control ??
      (_effectiveMode == SeedSelectBoxMode.single
          ? SeedSelectBoxControl.radiomark
          : SeedSelectBoxControl.checkmark);

  bool get _isDisabled =>
      widget.disabled || !widget.enabled || (_group?.disabled ?? false);

  bool get _isSelected {
    final bool? controlled = widget.selected;
    if (controlled != null) {
      return controlled;
    }
    final _SeedSelectBoxGroupScope? group = _group;
    final String? itemValue = widget.value;
    if (group != null && itemValue != null) {
      switch (_effectiveMode) {
        case SeedSelectBoxMode.single:
          return group.singleValue == itemValue;
        case SeedSelectBoxMode.multiple:
          return group.multiValues.contains(itemValue);
        case SeedSelectBoxMode.check:
          break;
      }
    }
    return _internalSelected;
  }

  void _handlePressStateChanged(bool pressed) {
    if (_isDisabled && pressed) {
      return;
    }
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
    if (_pressed != pressed || _pressedScale != scale) {
      setState(() {
        _pressed = pressed;
        _pressedScale = scale;
      });
    }
  }

  void _setHovered(bool hovered) {
    final bool next = hovered && !_isDisabled;
    if (_hovered != next && mounted) {
      setState(() {
        _hovered = next;
      });
    }
  }

  void _toggle() {
    if (_isDisabled) {
      return;
    }
    final SeedSelectBoxMode mode = _effectiveMode;
    final bool wasSelected = _isSelected;
    bool next;
    switch (mode) {
      case SeedSelectBoxMode.single:
        if (wasSelected) {
          return;
        }
        next = true;
        final _SeedSelectBoxGroupScope? group = _group;
        final String? itemValue = widget.value;
        if (group != null && itemValue != null) {
          group.selectSingle(itemValue);
        } else if (widget.selected == null) {
          setState(() {
            _internalSelected = true;
          });
        }
      case SeedSelectBoxMode.multiple:
        next = !wasSelected;
        final _SeedSelectBoxGroupScope? group = _group;
        final String? itemValue = widget.value;
        if (group != null && itemValue != null) {
          group.toggleMultiple(itemValue);
        } else if (widget.selected == null) {
          setState(() {
            _internalSelected = next;
          });
        }
      case SeedSelectBoxMode.check:
        next = !wasSelected;
        if (widget.selected == null) {
          setState(() {
            _internalSelected = next;
          });
        }
    }
    widget.onChanged?.call(next);
  }

  void _handleSemanticsTap() {
    if (_isDisabled) {
      return;
    }
    SeedHaptics.selection();
    _toggle();
  }

  void _handleKeyboardActivate() {
    if (_isDisabled) {
      return;
    }
    SeedHaptics.selection();
    _toggle();
  }

  Widget _buildPrefix(SeedColors colors, bool disabled) {
    final Widget? prefix = widget.prefix;
    if (prefix == null) {
      return const SizedBox.shrink();
    }
    final Color prefixColor = disabled ? colors.fgDisabled : colors.fgNeutral;
    return SizedBox(
      width: _prefixIconSize,
      height: _prefixIconSize,
      child: Center(
        child: IconTheme(
          data: IconThemeData(color: prefixColor, size: _prefixIconSize),
          child: prefix,
        ),
      ),
    );
  }

  Widget _buildBody(
    SeedTypography typography,
    Color titleColor,
    Color descriptionColor,
  ) {
    final TextStyle titleStyle = typography.body.copyWith(
      fontWeight: SeedTypography.medium,
      color: titleColor,
    );
    final TextStyle descriptionStyle = typography.caption.copyWith(
      color: descriptionColor,
    );
    Widget? titleWidget;
    if (widget.titleChild != null) {
      titleWidget = DefaultTextStyle(
        style: titleStyle,
        child: widget.titleChild!,
      );
    } else if (widget.title != null) {
      titleWidget = Text(widget.title!, style: titleStyle);
    }
    Widget? descriptionWidget;
    if (widget.descriptionChild != null) {
      descriptionWidget = DefaultTextStyle(
        style: descriptionStyle,
        child: widget.descriptionChild!,
      );
    } else if (widget.description != null) {
      descriptionWidget = Text(widget.description!, style: descriptionStyle);
    }
    final bool hasTitleRow = titleWidget != null || widget.badge != null;
    final Widget? titleRow = hasTitleRow
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (titleWidget != null)
                Flexible(fit: FlexFit.loose, child: titleWidget),
              if (titleWidget != null && widget.badge != null)
                const SizedBox(width: _dimensionX1),
              if (widget.badge != null) widget.badge!,
            ],
          )
        : null;
    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: hasTitleRow && descriptionWidget != null ? _dimensionX0_5 : 0,
      children: <Widget>[
        if (titleRow != null) titleRow,
        if (descriptionWidget != null) descriptionWidget,
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(right: _dimensionX1),
      child: body,
    );
  }

  Widget? _buildSuffix(
    SeedSelectBoxControl control,
    bool selected,
    bool disabled,
  ) {
    if (widget.suffix != null) {
      return widget.suffix;
    }
    switch (control) {
      case SeedSelectBoxControl.checkmark:
        return SeedSelectBoxCheckmark(
          selected: selected,
          pressed: _pressed,
          hovered: _hovered,
          disabled: disabled,
        );
      case SeedSelectBoxControl.radiomark:
        return SeedRadiomark(
          checked: selected,
          tone: SeedRadioTone.neutral,
          size: SeedRadioSize.medium,
          disabled: disabled,
          pressed: _pressed,
          hovered: _hovered,
        );
      case SeedSelectBoxControl.none:
        return null;
    }
  }

  Widget? _buildFooter(
    BuildContext context,
    bool selected,
    bool hasFooter,
  ) {
    if (!hasFooter) {
      return null;
    }
    final bool open;
    switch (widget.footerVisibility) {
      case SeedSelectBoxFooterVisibility.whenSelected:
        open = selected;
      case SeedSelectBoxFooterVisibility.whenNotSelected:
        open = !selected;
      case SeedSelectBoxFooterVisibility.always:
        open = true;
    }
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Duration heightDuration = reduceMotion
        ? Duration.zero
        : (open ? _footerExpandHeightDuration : SeedMotion.d6);
    final Duration opacityDuration = reduceMotion
        ? Duration.zero
        : (open ? SeedMotion.d6 : _footerCollapseOpacityDuration);
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: open ? 1 : 0,
        duration: heightDuration,
        curve: SeedMotion.easing,
        child: AnimatedOpacity(
          opacity: open ? 1 : 0,
          duration: opacityDuration,
          curve: SeedMotion.easing,
          child: IgnorePointer(
            ignoring: !open,
            child: ExcludeSemantics(
              excluding: !open,
              child: widget.footer!,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool disabled = _isDisabled;
    final bool selected = _isSelected;
    final SeedSelectBoxMode mode = _effectiveMode;
    final SeedSelectBoxLayout layout = _effectiveLayout;
    final SeedSelectBoxControl control = _effectiveControl;
    final Color titleColor = disabled ? colors.fgDisabled : colors.fgNeutral;
    final Color descriptionColor =
        disabled ? colors.fgDisabled : colors.fgNeutralMuted;
    final BorderRadius borderRadius = BorderRadius.circular(radii.r3);

    final List<Widget> leading = <Widget>[
      if (widget.avatar != null) widget.avatar!,
      if (widget.prefix != null) _buildPrefix(colors, disabled),
    ];
    final double contentGap =
        layout == SeedSelectBoxLayout.vertical ? _dimensionX2_5 : _dimensionX3;
    final Widget body = _buildBody(typography, titleColor, descriptionColor);
    Widget content;
    if (layout == SeedSelectBoxLayout.horizontal) {
      final List<Widget> contentChildren = <Widget>[];
      for (final Widget child in leading) {
        contentChildren.add(child);
        contentChildren.add(SizedBox(width: contentGap));
      }
      contentChildren.add(Expanded(child: body));
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: contentChildren,
      );
    } else {
      final List<Widget> contentChildren = <Widget>[];
      for (final Widget child in leading) {
        contentChildren.add(child);
        contentChildren.add(SizedBox(height: contentGap));
      }
      contentChildren.add(body);
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: contentChildren,
      );
    }

    final Widget? suffix = _buildSuffix(control, selected, disabled);
    final Widget trigger = Padding(
      padding: layout == SeedSelectBoxLayout.vertical
          ? const EdgeInsets.symmetric(
              horizontal: _dimensionX4,
              vertical: _dimensionX5,
            )
          : const EdgeInsets.fromLTRB(
              _dimensionX5,
              _dimensionX4,
              _dimensionX4,
              _dimensionX4,
            ),
      child: Row(
        crossAxisAlignment: layout == SeedSelectBoxLayout.vertical
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: content),
          if (suffix != null) ...<Widget>[
            const SizedBox(width: _dimensionX1_5),
            suffix,
          ],
        ],
      ),
    );

    final Widget? footer = _buildFooter(
      context,
      selected,
      widget.footer != null,
    );
    final Color borderColor = !disabled && selected
        ? colors.strokeNeutralContrast
        : colors.strokeNeutralWeak;
    final double borderWidth = selected ? _selectedBorderWidth : _borderWidth;
    final Color idleBackground = !disabled && _hovered
        ? colors.bgTransparentPressed
        : colors.bgTransparent;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Widget surfaceContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        trigger,
        if (footer != null) footer,
      ],
    );
    final double contentScale =
        widget.scaleOnPress && _pressed && !disabled && !reduceMotion
            ? _pressedScale
            : 1;
    final Widget scaledContent = TweenAnimationBuilder<double>(
      key: const ValueKey<String>('seed_select_box_content_scale'),
      tween: Tween<double>(begin: 1, end: contentScale),
      duration: _pressed ? SeedMotion.pressDown : SeedMotion.pressRelease,
      curve: _pressed ? SeedMotion.pressCurve : SeedMotion.releaseCurve,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: surfaceContent,
    );

    final Widget pressSurface = SeedPressSurface(
      onTap: disabled ? null : _toggle,
      enabled: !disabled,
      backgroundColor: idleBackground,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor, width: borderWidth),
      padding: EdgeInsets.zero,
      scaleOnPress: false,
      clipBehavior: Clip.antiAlias,
      cursor: disabled ? SystemMouseCursors.forbidden : null,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onPressStateChanged: _handlePressStateChanged,
      child: scaledContent,
    );
    final Widget keyboardSurface = Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false):
            ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              _handleKeyboardActivate();
              return null;
            },
          ),
        },
        child: pressSurface,
      ),
    );
    final Widget hoverable = MouseRegion(
      onEnter: disabled ? null : (_) => _setHovered(true),
      onExit: disabled ? null : (_) => _setHovered(false),
      child: keyboardSurface,
    );

    final String? fallbackLabel =
        widget.title != null && widget.title!.isNotEmpty
            ? widget.title
            : widget.description;
    final String? resolvedSemanticLabel = widget.semanticLabel ?? fallbackLabel;
    final String? resolvedSemanticHint = widget.semanticHint ??
        (widget.title != null && widget.description != null
            ? widget.description
            : null);
    return Semantics(
      container: true,
      checked: selected,
      inMutuallyExclusiveGroup: mode == SeedSelectBoxMode.single ? true : null,
      enabled: !disabled,
      focusable: !disabled,
      focused: _focused,
      label: resolvedSemanticLabel,
      hint: resolvedSemanticHint,
      onTap: disabled ? null : _handleSemanticsTap,
      child: ExcludeSemantics(child: hoverable),
    );
  }
}

class SeedSelectBoxCheckmark extends StatelessWidget {
  const SeedSelectBoxCheckmark({
    super.key,
    this.selected = false,
    this.pressed = false,
    this.hovered = false,
    this.disabled = false,
    this.enabled = true,
    this.color,
  });

  final bool selected;
  final bool pressed;
  final bool hovered;
  final bool disabled;
  final bool enabled;
  final Color? color;

  bool get _isDisabled => disabled || !enabled;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color resolvedColor;
    if (color != null) {
      resolvedColor = color!;
    } else if (_isDisabled) {
      resolvedColor = colors.fgDisabled;
    } else if (selected) {
      resolvedColor = colors.fgNeutral;
    } else if (pressed || hovered) {
      resolvedColor = colors.fgNeutralSubtle;
    } else {
      resolvedColor = colors.fgPlaceholder;
    }
    final Duration duration =
        reduceMotion ? Duration.zero : SeedMotion.colorTransition;
    return SizedBox(
      width: _checkmarkSize,
      height: _checkmarkSize,
      child: Center(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: resolvedColor),
          duration: duration,
          curve: SeedMotion.easing,
          builder: (BuildContext context, Color? animatedColor, Widget? child) {
            return SizedBox(
              width: _checkmarkIconSize,
              height: _checkmarkIconSize,
              child: CustomPaint(
                painter: _SeedSelectBoxCheckmarkPainter(
                  color: animatedColor ?? resolvedColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SeedSelectBoxCheckmarkPainter extends CustomPainter {
  const _SeedSelectBoxCheckmarkPainter({required this.color});

  final Color color;

  static final Path _checkmarkPath = Path()
    ..moveTo(22.5517, 3.16422)
    ..cubicTo(21.8141, 2.5834, 20.7452, 2.71054, 20.1644, 3.4482)
    ..lineTo(9.56331, 16.9118)
    ..lineTo(3.72729, 10.8235)
    ..cubicTo(3.07759, 10.1457, 2.00145, 10.1229, 1.32367, 10.7726)
    ..cubicTo(0.645881, 11.4223, 0.623111, 12.4985, 1.27281, 13.1763)
    ..lineTo(8.462, 20.6763)
    ..cubicTo(8.80254, 21.0315, 9.28032, 21.2218, 9.77186, 21.1979)
    ..cubicTo(10.2634, 21.174, 10.7205, 20.9382, 11.0249, 20.5516)
    ..lineTo(22.8357, 5.55155)
    ..cubicTo(23.4165, 4.81389, 23.2894, 3.74505, 22.5517, 3.16422)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.shortestSide / 24;
    canvas.save();
    canvas.scale(scale, scale);
    canvas.drawPath(
      _checkmarkPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeedSelectBoxCheckmarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
