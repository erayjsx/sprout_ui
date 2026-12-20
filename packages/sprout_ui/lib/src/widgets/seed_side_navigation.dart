import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedSideNavigationTone { neutral, transparent }

const double _rootWidth = 240;
const double _collapsedWidth = 56;
const double _headerMinHeight = 64;
const double _edgePadding = 8;
const double _contentBottomPadding = 24;
const double _groupGap = 8;
const double _groupLabelPadding = 6;
const double _triggerSize = 40;
const double _triggerPadding = 10;
const double _triggerIconSize = 18;
const double _itemHeight = 44;
const double _itemPaddingX = 8;
const double _itemCollapsedPaddingX = 10;
const double _prefixIconSize = 20;
const double _prefixIconGap = 12;
const double _suffixIconSize = 16;
const double _trailingGap = 6;
const double _contentFadeHeight = 24;
const double _dividerWidth = 1;
const double _sideNavigationLargeBreakpoint = 1280;
const String _openSidebarLabel = '사이드바 열기';
const String _closeSidebarLabel = '사이드바 닫기';

class SeedSideNavigation extends StatefulWidget {
  const SeedSideNavigation({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.tone = SeedSideNavigationTone.neutral,
    this.collapsed,
    this.defaultCollapsed = false,
    this.onCollapsedChanged,
    this.semanticLabel,
  });

  final Widget child;
  final Widget? header;
  final Widget? footer;
  final SeedSideNavigationTone tone;
  final bool? collapsed;
  final bool defaultCollapsed;
  final ValueChanged<bool>? onCollapsedChanged;
  final String? semanticLabel;

  @override
  State<SeedSideNavigation> createState() => _SeedSideNavigationState();
}

class _SeedSideNavigationState extends State<SeedSideNavigation> {
  late bool _internalCollapsed;
  bool? _wasLargeViewport;

  @override
  void initState() {
    super.initState();
    _internalCollapsed = widget.defaultCollapsed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isLarge =
        MediaQuery.sizeOf(context).width >= _sideNavigationLargeBreakpoint;
    if (_wasLargeViewport == null) {
      _wasLargeViewport = isLarge;
      if (widget.collapsed == null && !widget.defaultCollapsed && !isLarge) {
        _internalCollapsed = true;
      }
      return;
    }
    if (_wasLargeViewport != isLarge) {
      _wasLargeViewport = isLarge;
      if (widget.collapsed == null) {
        _internalCollapsed = !isLarge;
      }
    }
  }

  bool get _collapsed => widget.collapsed ?? _internalCollapsed;

  void _toggleCollapsed() {
    final bool next = !_collapsed;
    if (widget.collapsed == null) {
      setState(() {
        _internalCollapsed = next;
      });
    }
    widget.onCollapsedChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool neutral = widget.tone == SeedSideNavigationTone.neutral;
    final bool collapsed = _collapsed;
    final Widget body = Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: neutral ? colors.palette.gray100 : colors.bgTransparent,
          border: neutral
              ? Border(
                  right: BorderSide(
                    color: colors.strokeNeutralMuted,
                    width: _dividerWidth,
                  ),
                )
              : null,
        ),
        child: ClipRect(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.header != null) widget.header!,
              Expanded(child: widget.child),
              if (widget.footer != null) widget.footer!,
            ],
          ),
        ),
      ),
    );

    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: _SeedSideNavigationScope(
        collapsed: collapsed,
        toggleCollapsed: _toggleCollapsed,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SeedMotion.d4,
          curve: SeedMotion.easing,
          width: collapsed ? _collapsedWidth : _rootWidth,
          child: body,
        ),
      ),
    );
  }
}

class SeedSideNavigationHeader extends StatelessWidget {
  const SeedSideNavigationHeader({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _headerMinHeight),
      child: Padding(
        padding: const EdgeInsets.all(_edgePadding),
        child: child,
      ),
    );
  }
}

class SeedSideNavigationContent extends StatefulWidget {
  const SeedSideNavigationContent({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  State<SeedSideNavigationContent> createState() =>
      _SeedSideNavigationContentState();
}

class _SeedSideNavigationContentState extends State<SeedSideNavigationContent> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final bool scrolled =
        _scrollController.hasClients && _scrollController.offset > 0;
    if (scrolled != _scrolled) {
      setState(() {
        _scrolled = scrolled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool collapsed =
        _SeedSideNavigationScope.maybeOf(context)?.collapsed ?? false;
    final double gap = collapsed ? 0 : _groupGap;
    final List<Widget> spacedChildren = <Widget>[];
    for (int index = 0; index < widget.children.length; index++) {
      if (index > 0 && gap > 0) {
        spacedChildren.add(SizedBox(height: gap));
      }
      spacedChildren.add(widget.children[index]);
    }

    final Widget scrollView = SingleChildScrollView(
      controller: _scrollController,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _edgePadding,
          _edgePadding,
          _edgePadding,
          _contentBottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: spacedChildren,
        ),
      ),
    );

    final Widget faded = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect bounds) {
        final double start = bounds.height <= _contentFadeHeight
            ? 0
            : 1 - _contentFadeHeight / bounds.height;
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: <double>[0, start, 1],
        ).createShader(bounds);
      },
      child: scrollView,
    );

    return Stack(
      children: <Widget>[
        Positioned.fill(child: faded),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedContainer(
              duration:
                  reduceMotion ? Duration.zero : SeedMotion.colorTransition,
              curve: SeedMotion.easing,
              height: _dividerWidth,
              color: _scrolled
                  ? colors.strokeNeutralMuted
                  : colors.strokeNeutralMuted.withAlpha(0),
            ),
          ),
        ),
      ],
    );
  }
}

class SeedSideNavigationFooter extends StatelessWidget {
  const SeedSideNavigationFooter({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(_edgePadding),
      child: child,
    );
  }
}

class SeedSideNavigationGroup extends StatelessWidget {
  const SeedSideNavigationGroup({
    super.key,
    this.label,
    required this.children,
  });

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool collapsed =
        _SeedSideNavigationScope.maybeOf(context)?.collapsed ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (label != null && !collapsed)
          Padding(
            padding: const EdgeInsets.all(_groupLabelPadding),
            child: Text(
              label!,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: typography.label.copyWith(
                fontWeight: SeedTypography.bold,
                color: colors.fgNeutralMuted,
              ),
            ),
          ),
        ...children,
      ],
    );
  }
}

class SeedSideNavigationTrigger extends StatefulWidget {
  const SeedSideNavigationTrigger({
    super.key,
    this.onTap,
    this.icon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onTap;
  final Widget? icon;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedSideNavigationTrigger> createState() =>
      _SeedSideNavigationTriggerState();
}

class _SeedSideNavigationTriggerState extends State<SeedSideNavigationTrigger> {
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
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedSideNavigationScope? scope =
        _SeedSideNavigationScope.maybeOf(context);
    final bool collapsed = scope?.collapsed ?? false;
    final String label = widget.semanticLabel ??
        (collapsed ? _openSidebarLabel : _closeSidebarLabel);
    final Widget iconWidget =
        widget.icon ?? const Icon(Icons.view_sidebar_outlined);
    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          } else {
            scope?.toggleCollapsed();
          }
        },
        scaleOnPress: false,
        backgroundColor:
            _hovered ? colors.bgTransparentPressed : colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r2),
        padding: const EdgeInsets.all(_triggerPadding),
        minWidth: _triggerSize,
        minHeight: _triggerSize,
        semanticLabel: label,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        child: SizedBox(
          width: _prefixIconSize,
          height: _prefixIconSize,
          child: IconTheme(
            data: IconThemeData(
              color: colors.fgNeutralSubtle,
              size: _triggerIconSize,
            ),
            child: Center(child: iconWidget),
          ),
        ),
      ),
    );
  }
}

class SeedSideNavigationItem extends StatelessWidget {
  const SeedSideNavigationItem({
    super.key,
    required this.label,
    this.prefixIcon,
    this.badge,
    this.suffix,
    this.selected = false,
    this.disabled = false,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final String label;
  final Widget? prefixIcon;
  final Widget? badge;
  final Widget? suffix;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    Widget? trailing;
    if (badge != null || suffix != null) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (badge != null) badge!,
          if (badge != null && suffix != null)
            const SizedBox(width: _trailingGap),
          if (suffix != null)
            SizedBox(
              width: _suffixIconSize,
              height: _suffixIconSize,
              child: IconTheme(
                data: IconThemeData(
                  color: colors.fgNeutralSubtle,
                  size: _suffixIconSize,
                ),
                child: Center(child: suffix!),
              ),
            ),
        ],
      );
    }
    Widget row = _SeedSideNavigationRow(
      label: label,
      prefixIcon: prefixIcon,
      trailing: trailing,
      selected: selected,
      disabled: disabled,
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
    );
    if (selected) {
      row = Semantics(selected: true, child: row);
    }
    return row;
  }
}

class SeedSideNavigationCollapsible extends StatefulWidget {
  const SeedSideNavigationCollapsible({
    super.key,
    required this.label,
    required this.children,
    this.prefixIcon,
    this.open,
    this.defaultOpen = false,
    this.onOpenChanged,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final String label;
  final List<SeedSideNavigationItem> children;
  final Widget? prefixIcon;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChanged;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  State<SeedSideNavigationCollapsible> createState() =>
      _SeedSideNavigationCollapsibleState();
}

class _SeedSideNavigationCollapsibleState
    extends State<SeedSideNavigationCollapsible> {
  late bool _internalOpen;

  bool get _hasSelectedChild =>
      widget.children.any((SeedSideNavigationItem item) => item.selected);

  @override
  void initState() {
    super.initState();
    _internalOpen = widget.defaultOpen || _hasSelectedChild;
  }

  @override
  void didUpdateWidget(covariant SeedSideNavigationCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open == null && _hasSelectedChild) {
      final bool hadSelectedChild = oldWidget.children
          .any((SeedSideNavigationItem item) => item.selected);
      if (!hadSelectedChild) {
        _internalOpen = true;
      }
    }
  }

  bool get _resolvedOpen => widget.open ?? _internalOpen;

  void _setOpen(bool next) {
    if (widget.open == null) {
      setState(() {
        _internalOpen = next;
      });
    }
    widget.onOpenChanged?.call(next);
  }

  void _toggle() {
    _setOpen(!_resolvedOpen);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedSideNavigationScope? scope =
        _SeedSideNavigationScope.maybeOf(context);
    final bool collapsed = scope?.collapsed ?? false;
    final bool resolvedOpen = _resolvedOpen;
    final bool hasSelectedChild = _hasSelectedChild;
    final bool triggerSelected = collapsed && hasSelectedChild;

    VoidCallback? handleTap;
    if (!widget.disabled) {
      handleTap = () {
        if (collapsed) {
          if (!resolvedOpen) {
            _setOpen(true);
          }
          scope?.toggleCollapsed();
        } else {
          _toggle();
        }
      };
    }

    final Widget chevron = AnimatedRotation(
      turns: resolvedOpen ? 0 : 0.5,
      duration: reduceMotion ? Duration.zero : SeedMotion.d4,
      curve: SeedMotion.easing,
      child: const Icon(Icons.keyboard_arrow_up_rounded),
    );

    Widget trigger = _SeedSideNavigationRow(
      label: widget.label,
      prefixIcon: widget.prefixIcon,
      trailing: SizedBox(
        width: _suffixIconSize,
        height: _suffixIconSize,
        child: IconTheme(
          data: IconThemeData(
            color: colors.fgNeutralSubtle,
            size: _suffixIconSize,
          ),
          child: Center(child: chevron),
        ),
      ),
      selected: triggerSelected,
      disabled: widget.disabled,
      onTap: handleTap,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel,
    );

    if (triggerSelected) {
      trigger = Semantics(selected: true, child: trigger);
    }
    if (!collapsed) {
      trigger = Semantics(expanded: resolvedOpen, child: trigger);
    }

    final bool showPanel = !collapsed && resolvedOpen;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        trigger,
        AnimatedSize(
          duration: reduceMotion ? Duration.zero : SeedMotion.d4,
          curve: SeedMotion.easing,
          alignment: Alignment.topCenter,
          child: showPanel
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.children,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class SeedSideNavigationInset extends StatelessWidget {
  const SeedSideNavigationInset({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: child,
      ),
    );
  }
}

class _SeedSideNavigationRow extends StatefulWidget {
  const _SeedSideNavigationRow({
    required this.label,
    this.prefixIcon,
    this.trailing,
    this.selected = false,
    this.disabled = false,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final String label;
  final Widget? prefixIcon;
  final Widget? trailing;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  State<_SeedSideNavigationRow> createState() => _SeedSideNavigationRowState();
}

class _SeedSideNavigationRowState extends State<_SeedSideNavigationRow> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  void didUpdateWidget(covariant _SeedSideNavigationRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && _hovered) {
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool collapsed =
        _SeedSideNavigationScope.maybeOf(context)?.collapsed ?? false;
    final Color labelColor = widget.disabled
        ? colors.fgDisabled
        : widget.selected
            ? colors.fgNeutral
            : colors.fgNeutralMuted;
    final Color iconColor = widget.disabled
        ? colors.fgDisabled
        : widget.selected
            ? colors.fgNeutral
            : colors.palette.gray600;
    final Color backgroundColor =
        widget.selected ? colors.bgTransparentSelected : colors.bgTransparent;
    final Color pressedBackgroundColor = widget.selected
        ? colors.bgTransparentSelectedPressed
        : colors.bgTransparentPressed;
    final Color resolvedBackground =
        _hovered && !widget.disabled ? pressedBackgroundColor : backgroundColor;
    final String effectiveLabel = widget.semanticLabel ?? widget.label;

    final Widget prefixSlot = SizedBox(
      width: _prefixIconSize,
      height: _prefixIconSize,
      child: widget.prefixIcon == null
          ? null
          : IconTheme(
              data: IconThemeData(
                color: iconColor,
                size: _prefixIconSize,
              ),
              child: Center(child: widget.prefixIcon),
            ),
    );

    final double minExpandedWidth = _prefixIconSize + _prefixIconGap;
    final Widget content = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        if (collapsed || maxWidth < minExpandedWidth) {
          return Align(
            alignment: Alignment.centerLeft,
            child: prefixSlot,
          );
        }
        Widget? trailingWidget;
        if (widget.trailing != null) {
          final double trailingMaxWidth =
              math.max(0, maxWidth - minExpandedWidth);
          trailingWidget = ConstrainedBox(
            constraints: BoxConstraints(maxWidth: trailingMaxWidth),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: widget.trailing,
            ),
          );
        }
        return Row(
          children: <Widget>[
            prefixSlot,
            const SizedBox(width: _prefixIconGap),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: _trailingGap),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: typography.label.copyWith(color: labelColor),
                ),
              ),
            ),
            if (trailingWidget != null) trailingWidget,
          ],
        );
      },
    );

    final Widget surface = SeedPressSurface(
      onTap: widget.disabled ? null : (widget.onTap ?? () {}),
      enabled: !widget.disabled,
      scaleOnPress: false,
      backgroundColor: resolvedBackground,
      pressedBackgroundColor: pressedBackgroundColor,
      borderRadius: BorderRadius.circular(radii.r25),
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? _itemCollapsedPaddingX : _itemPaddingX,
      ),
      minHeight: _itemHeight,
      semanticLabel: collapsed ? effectiveLabel : widget.semanticLabel,
      isButton: true,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      child: SizedBox(
        height: _itemHeight,
        child: content,
      ),
    );

    Widget interactive = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: surface,
    );
    if (collapsed && effectiveLabel.isNotEmpty) {
      interactive = Tooltip(
        message: effectiveLabel,
        waitDuration: const Duration(milliseconds: 300),
        child: interactive,
      );
    }
    return interactive;
  }
}

class _SeedSideNavigationScope extends InheritedWidget {
  const _SeedSideNavigationScope({
    required this.collapsed,
    required this.toggleCollapsed,
    required super.child,
  });

  final bool collapsed;
  final VoidCallback toggleCollapsed;

  static _SeedSideNavigationScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedSideNavigationScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedSideNavigationScope oldWidget) {
    return collapsed != oldWidget.collapsed;
  }
}
