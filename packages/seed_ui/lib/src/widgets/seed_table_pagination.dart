import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_pagination.dart';
import 'seed_press_surface.dart';

const double _tablePaginationHeight = 40;
const double _tablePaginationRootGap = 16;
const double _tablePaginationGroupGap = 8;
const double _controlMinWidth = 96;
const double _selectPaddingX = 14;
const double _selectGap = 8;
const double _selectIconSize = 16;
const double _selectValueMinWidth = 44;
const double _selectPageRangeMaxHeight = 240;
const double _selectDefaultMaxHeight = 480;
const double _menuPaddingY = 8;
const double _menuGutter = 8;
const double _menuOverflowPadding = 8;
const double _menuItemOuterPaddingX = 8;
const double _menuItemInnerPaddingX = 8;
const double _menuItemPaddingY = 10;
const double _menuItemGap = 8;
const double _menuIndicatorSize = 12;
const double _menuItemEstimatedHeight = 39;
const double _menuMaxHeightLimit = 480;
const double _menuShadowBlurRadius = 16;
const Offset _menuShadowOffset = Offset(0, 4);
const Color _menuShadowLight = Color(0x1F000000);
const Color _menuShadowDark = Color(0xCC000000);
const int _maxAutoPageOptions = 200;
const int _defaultPageSize = 10;
const List<int> _defaultPageSizeOptions = <int>[10, 25, 50];
const String _defaultRootSemanticLabel = '표 페이지 탐색';
const String _defaultPageRangeSemanticLabel = '표시 범위';
const String _defaultPageSizeSemanticLabel = '페이지당 표시 개수';
const String _defaultPreviousSemanticLabel = '이전 페이지';
const String _defaultNextSemanticLabel = '다음 페이지';

String _formatNumber(int value) {
  final String digits = value.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[index]);
  }
  return value < 0 ? '-${buffer.toString()}' : buffer.toString();
}

class SeedTablePaginationValue {
  const SeedTablePaginationValue({
    required this.page,
    required this.pageSize,
  });

  final int page;
  final int pageSize;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedTablePaginationValue &&
        other.page == page &&
        other.pageSize == pageSize;
  }

  @override
  int get hashCode => Object.hash(page, pageSize);

  @override
  String toString() =>
      'SeedTablePaginationValue(page: $page, pageSize: $pageSize)';
}

SeedTablePaginationValue _clampTablePaginationValue(
  SeedTablePaginationValue value,
  int? totalItems,
) {
  final int pageSize = value.pageSize;
  if (totalItems == null) {
    final int page = value.page < 1 ? 1 : value.page;
    return SeedTablePaginationValue(page: page, pageSize: pageSize);
  }
  final int totalPages = (totalItems + pageSize - 1) ~/ pageSize;
  final int page =
      totalPages == 0 ? 1 : value.page.clamp(1, totalPages).toInt();
  return SeedTablePaginationValue(page: page, pageSize: pageSize);
}

class SeedTablePagination extends StatefulWidget {
  const SeedTablePagination({
    super.key,
    this.value,
    this.defaultValue =
        const SeedTablePaginationValue(page: 1, pageSize: _defaultPageSize),
    this.onValueChange,
    this.pageSizeOptions = _defaultPageSizeOptions,
    this.disabled = false,
    this.totalItems,
    this.pageOptions,
    this.hasPreviousPage,
    this.hasNextPage,
    this.currentPageItemCount,
    this.semanticLabel,
    this.pageRangeSemanticLabel = _defaultPageRangeSemanticLabel,
    this.pageSizeSemanticLabel = _defaultPageSizeSemanticLabel,
    this.previousPageSemanticLabel = _defaultPreviousSemanticLabel,
    this.nextPageSemanticLabel = _defaultNextSemanticLabel,
    this.pageSizeSuffix = '씩 보기',
    this.numberFormatter,
    this.pageSizeLabelBuilder,
    this.pageRangeLabelBuilder,
    this.totalLabelBuilder,
  })  : assert(
          totalItems != null ||
              (hasPreviousPage != null && hasNextPage != null),
        ),
        assert(
          totalItems == null ||
              (hasPreviousPage == null &&
                  hasNextPage == null &&
                  currentPageItemCount == null),
        ),
        assert(totalItems == null || totalItems >= 0),
        assert(totalItems != null || pageOptions == null),
        assert(
          currentPageItemCount == null || currentPageItemCount >= 0,
        );

  final SeedTablePaginationValue? value;
  final SeedTablePaginationValue defaultValue;
  final ValueChanged<SeedTablePaginationValue>? onValueChange;
  final List<int> pageSizeOptions;
  final bool disabled;
  final int? totalItems;
  final List<int>? pageOptions;
  final bool? hasPreviousPage;
  final bool? hasNextPage;
  final int? currentPageItemCount;
  final String? semanticLabel;
  final String pageRangeSemanticLabel;
  final String pageSizeSemanticLabel;
  final String previousPageSemanticLabel;
  final String nextPageSemanticLabel;
  final String pageSizeSuffix;
  final String Function(int value)? numberFormatter;
  final String Function(int pageSize)? pageSizeLabelBuilder;
  final String Function(int start, int end)? pageRangeLabelBuilder;
  final String Function(int totalItems)? totalLabelBuilder;

  @override
  State<SeedTablePagination> createState() => _SeedTablePaginationState();
}

class _SeedTablePaginationState extends State<SeedTablePagination> {
  late SeedTablePaginationValue _internalValue;
  String? _constraintKey;

  bool get _controlled => widget.value != null;

  SeedTablePaginationValue get _rawValue => widget.value ?? _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.defaultValue;
    _scheduleConstraintCheck();
  }

  @override
  void didUpdateWidget(covariant SeedTablePagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_controlled) {
      final SeedTablePaginationValue clamped = _clampTablePaginationValue(
        _internalValue,
        widget.totalItems,
      );
      if (clamped != _internalValue) {
        _internalValue = clamped;
      }
    }
    _scheduleConstraintCheck();
  }

  void _scheduleConstraintCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final SeedTablePaginationValue? rawValue = widget.value;
      if (rawValue == null || rawValue.pageSize <= 0) {
        _constraintKey = null;
        return;
      }
      final SeedTablePaginationValue clamped = _clampTablePaginationValue(
        rawValue,
        widget.totalItems,
      );
      if (clamped == rawValue) {
        _constraintKey = null;
        return;
      }
      final String key =
          '${rawValue.page}:${rawValue.pageSize}:${widget.totalItems}:${clamped.page}';
      if (_constraintKey == key) {
        return;
      }
      _constraintKey = key;
      widget.onValueChange?.call(clamped);
    });
  }

  _ResolvedTablePagination _resolve() {
    return _resolveTablePagination(widget, _rawValue);
  }

  void _emit(SeedTablePaginationValue next) {
    if (widget.disabled) {
      return;
    }
    if (!_controlled) {
      setState(() {
        _internalValue = next;
      });
    }
    widget.onValueChange?.call(next);
  }

  void _goToPage(int nextPage) {
    if (widget.disabled) {
      return;
    }
    final _ResolvedTablePagination data = _resolve();
    final SeedTablePaginationValue constrained = _clampTablePaginationValue(
      SeedTablePaginationValue(page: nextPage, pageSize: data.pageSize),
      widget.totalItems,
    );
    if (constrained == data.value) {
      return;
    }
    _emit(constrained);
  }

  void _setPageSize(int nextPageSize) {
    if (widget.disabled || nextPageSize <= 0) {
      return;
    }
    final _ResolvedTablePagination data = _resolve();
    if (nextPageSize == data.pageSize) {
      return;
    }
    _emit(SeedTablePaginationValue(page: 1, pageSize: nextPageSize));
  }

  void _goToPreviousPage() {
    final _ResolvedTablePagination data = _resolve();
    if (widget.disabled || !data.hasPreviousPage) {
      return;
    }
    _goToPage(data.page - 1);
  }

  void _goToNextPage() {
    final _ResolvedTablePagination data = _resolve();
    if (widget.disabled || !data.hasNextPage) {
      return;
    }
    _goToPage(data.page + 1);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final _ResolvedTablePagination data = _resolve();
    final TextStyle bodyTextStyle =
        SeedTypography.fromScale(4).copyWith(color: colors.fgNeutral);
    final String Function(int value) formatNumber =
        widget.numberFormatter ?? _formatNumber;
    String formatPageSize(int pageSize) {
      return widget.pageSizeLabelBuilder?.call(pageSize) ??
          '${formatNumber(pageSize)}개';
    }

    String formatPageRange(int start, int end) {
      return widget.pageRangeLabelBuilder?.call(start, end) ??
          '${formatNumber(start)}-${formatNumber(end)}';
    }

    String formatTotal(int totalItems) {
      return widget.totalLabelBuilder?.call(totalItems) ??
          '/ 총 ${formatNumber(totalItems)}개';
    }

    final Widget pageSizeSelect = _SeedTableSelect(
      value: data.pageSize,
      valueLabel: formatPageSize(data.pageSize),
      options: data.pageSizeOptions
          .map(
            (int option) => _SeedSelectOption(
              value: option,
              label: formatPageSize(option),
            ),
          )
          .toList(growable: false),
      onChanged: _setPageSize,
      enabled: !widget.disabled,
      minWidth: _controlMinWidth,
      maxHeight: _selectDefaultMaxHeight,
      semanticLabel: widget.pageSizeSemanticLabel,
    );

    final Widget leftGroup = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        pageSizeSelect,
        const SizedBox(width: _tablePaginationGroupGap),
        Text(
          widget.pageSizeSuffix,
          style: bodyTextStyle,
          maxLines: 1,
          softWrap: false,
        ),
      ],
    );

    final List<Widget> rangeChildren = <Widget>[];
    if (data.totalKnown && widget.totalItems != null) {
      final Widget pageRangeSelect = _SeedTableSelect(
        value: data.page,
        valueLabel: formatPageRange(data.rangeStart, data.rangeEnd),
        options: data.pageRangeOptions
            .map(
              (_PageRangeOption option) => _SeedSelectOption(
                value: option.page,
                label: formatPageRange(option.start, option.end),
              ),
            )
            .toList(growable: false),
        onChanged: _goToPage,
        enabled: !data.pageRangeSelectDisabled,
        minWidth: _controlMinWidth,
        maxHeight: _selectPageRangeMaxHeight,
        semanticLabel: widget.pageRangeSemanticLabel,
      );
      rangeChildren
        ..add(pageRangeSelect)
        ..add(const SizedBox(width: _tablePaginationGroupGap))
        ..add(
          Text(
            formatTotal(widget.totalItems!),
            style: bodyTextStyle,
            maxLines: 1,
            softWrap: false,
          ),
        );
    } else {
      rangeChildren.add(
        Text(
          formatPageRange(data.rangeStart, data.rangeEnd),
          style: bodyTextStyle,
          maxLines: 1,
          softWrap: false,
        ),
      );
    }
    rangeChildren
      ..add(const SizedBox(width: _tablePaginationRootGap))
      ..add(
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SeedPaginationButton(
              enabled: !widget.disabled && data.hasPreviousPage,
              onPressed: _goToPreviousPage,
              semanticLabel: widget.previousPageSemanticLabel,
              child: const Icon(Icons.chevron_left),
            ),
            SeedPaginationButton(
              enabled: !widget.disabled && data.hasNextPage,
              onPressed: _goToNextPage,
              semanticLabel: widget.nextPageSemanticLabel,
              child: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      );

    final Widget rightGroup = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: rangeChildren,
    );

    final Widget root = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (!constraints.hasBoundedWidth) {
          return SizedBox(
            height: _tablePaginationHeight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                leftGroup,
                const SizedBox(width: _tablePaginationRootGap),
                rightGroup,
              ],
            ),
          );
        }
        return SizedBox(
          height: _tablePaginationHeight,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              leftGroup,
              const SizedBox(width: _tablePaginationRootGap),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: rightGroup,
                ),
              ),
            ],
          ),
        );
      },
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel ?? _defaultRootSemanticLabel,
      enabled: widget.disabled ? false : null,
      child: root,
    );
  }
}

class _PageRange {
  const _PageRange(this.start, this.end);

  final int start;
  final int end;
}

class _PageRangeOption {
  const _PageRangeOption({
    required this.page,
    required this.start,
    required this.end,
  });

  final int page;
  final int start;
  final int end;
}

List<int> _createAutoPageOptions(int page, int totalPages) {
  if (totalPages <= _maxAutoPageOptions) {
    return List<int>.generate(totalPages, (int index) => index + 1);
  }
  final int windowSize = _maxAutoPageOptions - 2;
  final int centeredStart = page - (windowSize - 1) ~/ 2;
  final int windowStart =
      centeredStart.clamp(2, totalPages - windowSize).toInt();
  final List<int> options = <int>[1];
  for (int index = 0; index < windowSize; index++) {
    options.add(windowStart + index);
  }
  options.add(totalPages);
  return options;
}

_PageRange _createRange(int page, int pageSize, int itemCount) {
  if (itemCount == 0) {
    return const _PageRange(0, 0);
  }
  final int offset = (page - 1) * pageSize;
  return _PageRange(offset + 1, offset + itemCount);
}

_PageRange _createKnownRange(int page, int pageSize, int totalItems) {
  if (totalItems == 0) {
    return const _PageRange(0, 0);
  }
  final int offset = (page - 1) * pageSize;
  final int remaining = totalItems - offset;
  final int itemCount = remaining <= 0 ? 0 : math.min(pageSize, remaining);
  return _createRange(page, pageSize, itemCount);
}

class _ResolvedTablePagination {
  const _ResolvedTablePagination({
    required this.value,
    required this.page,
    required this.pageSize,
    required this.rangeStart,
    required this.rangeEnd,
    required this.pageSizeOptions,
    required this.hasPreviousPage,
    required this.hasNextPage,
    required this.totalKnown,
    required this.totalPages,
    required this.pageRangeOptions,
    required this.pageRangeSelectDisabled,
  });

  final SeedTablePaginationValue value;
  final int page;
  final int pageSize;
  final int rangeStart;
  final int rangeEnd;
  final List<int> pageSizeOptions;
  final bool hasPreviousPage;
  final bool hasNextPage;
  final bool totalKnown;
  final int? totalPages;
  final List<_PageRangeOption> pageRangeOptions;
  final bool pageRangeSelectDisabled;
}

_ResolvedTablePagination _resolveTablePagination(
  SeedTablePagination widget,
  SeedTablePaginationValue rawValue,
) {
  final int pageSize = rawValue.pageSize;
  final int? totalItems = widget.totalItems;
  final bool totalKnown = totalItems != null;
  final int? totalPages =
      totalKnown ? (totalItems + pageSize - 1) ~/ pageSize : null;
  final int page;
  if (totalKnown) {
    page = totalPages == 0 ? 1 : rawValue.page.clamp(1, totalPages!).toInt();
  } else {
    page = rawValue.page < 1 ? 1 : rawValue.page;
  }
  final SeedTablePaginationValue value = SeedTablePaginationValue(
    page: page,
    pageSize: pageSize,
  );

  final _PageRange range;
  final bool hasPrevious;
  final bool hasNext;
  if (totalKnown) {
    range = _createKnownRange(page, pageSize, totalItems);
    hasPrevious = totalItems > 0 && page > 1;
    hasNext = totalItems > 0 && page < totalPages!;
  } else {
    final int requestedCount = widget.currentPageItemCount ?? pageSize;
    final int itemCount = math.min(requestedCount, pageSize);
    range = _createRange(page, pageSize, itemCount);
    hasPrevious = page > 1 && (widget.hasPreviousPage ?? false);
    hasNext = widget.hasNextPage ?? false;
  }

  final List<int> resolvedPageSizeOptions =
      <int>{...widget.pageSizeOptions, pageSize}.toList()..sort();

  List<_PageRangeOption> pageRangeOptions;
  if (totalKnown) {
    final List<int> basePages =
        widget.pageOptions ?? _createAutoPageOptions(page, totalPages!);
    final int resolvedTotalPages = totalPages!;
    final Set<int> pages = <int>{};
    for (final int optionPage in basePages) {
      if (optionPage >= 1 && optionPage <= resolvedTotalPages) {
        pages.add(optionPage);
      }
    }
    pages.add(page);
    final List<int> sortedPages = pages.toList()..sort();
    pageRangeOptions = sortedPages.map(
      (int optionPage) {
        final _PageRange optionRange =
            _createKnownRange(optionPage, pageSize, totalItems);
        return _PageRangeOption(
          page: optionPage,
          start: optionRange.start,
          end: optionRange.end,
        );
      },
    ).toList(growable: false);
  } else {
    pageRangeOptions = const <_PageRangeOption>[];
  }

  final bool pageRangeSelectDisabled =
      !totalKnown || widget.disabled || pageRangeOptions.length <= 1;

  return _ResolvedTablePagination(
    value: value,
    page: page,
    pageSize: pageSize,
    rangeStart: range.start,
    rangeEnd: range.end,
    pageSizeOptions: resolvedPageSizeOptions,
    hasPreviousPage: hasPrevious,
    hasNextPage: hasNext,
    totalKnown: totalKnown,
    totalPages: totalPages,
    pageRangeOptions: pageRangeOptions,
    pageRangeSelectDisabled: pageRangeSelectDisabled,
  );
}

class _SeedSelectOption {
  const _SeedSelectOption({
    required this.value,
    required this.label,
  });

  final int value;
  final String label;
}

class _SeedTableSelect extends StatefulWidget {
  const _SeedTableSelect({
    required this.value,
    required this.valueLabel,
    required this.options,
    required this.onChanged,
    required this.enabled,
    required this.semanticLabel,
    required this.minWidth,
    required this.maxHeight,
  });

  final int value;
  final String valueLabel;
  final List<_SeedSelectOption> options;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final String semanticLabel;
  final double minWidth;
  final double maxHeight;

  @override
  State<_SeedTableSelect> createState() => _SeedTableSelectState();
}

class _SeedTableSelectState extends State<_SeedTableSelect> {
  final GlobalKey _triggerKey = GlobalKey();
  final FocusNode _focusNode = FocusNode();
  bool _open = false;
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _openMenu() async {
    if (!widget.enabled || _open) {
      return;
    }
    final BuildContext? triggerContext = _triggerKey.currentContext;
    final RenderObject? triggerRenderObject =
        triggerContext?.findRenderObject();
    final OverlayState? overlay = Overlay.maybeOf(context);
    if (triggerRenderObject is! RenderBox || overlay == null) {
      return;
    }
    final RenderObject? overlayRenderObject =
        overlay.context.findRenderObject();
    if (overlayRenderObject is! RenderBox) {
      return;
    }
    final Offset globalTopLeft = triggerRenderObject.localToGlobal(Offset.zero);
    final Offset overlayTopLeft =
        overlayRenderObject.globalToLocal(globalTopLeft);
    final Rect anchor = overlayTopLeft & triggerRenderObject.size;
    final Size overlaySize = overlayRenderObject.size;
    final double intrinsicHeight =
        widget.options.length * _menuItemEstimatedHeight + _menuPaddingY * 2;
    final double desiredHeight = math.min(intrinsicHeight, widget.maxHeight);
    final double availableBelow = math.max(
      0,
      overlaySize.height - anchor.bottom - _menuGutter - _menuOverflowPadding,
    );
    final double availableAbove = math.max(
      0,
      anchor.top - _menuGutter - _menuOverflowPadding,
    );
    final bool openAbove =
        availableBelow < desiredHeight && availableAbove > availableBelow;
    final double availableHeight = openAbove ? availableAbove : availableBelow;
    final double menuHeight = math.min(desiredHeight, availableHeight);
    final double maxMenuWidth =
        math.max(0, overlaySize.width - _menuOverflowPadding * 2);
    final double menuWidth = math.min(anchor.width, maxMenuWidth);
    final double minLeft = _menuOverflowPadding;
    final double maxLeft = math.max(
      minLeft,
      overlaySize.width - _menuOverflowPadding - menuWidth,
    );
    final double left = anchor.left.clamp(minLeft, maxLeft).toDouble();
    final double top = openAbove
        ? anchor.top - _menuGutter - menuHeight
        : anchor.bottom + _menuGutter;
    final Rect menuRect = Rect.fromLTWH(left, top, menuWidth, menuHeight);
    final String barrierLabel =
        MaterialLocalizations.of(context).modalBarrierDismissLabel;
    setState(() {
      _open = true;
    });
    final int? selected = await Navigator.of(context).push<int>(
      _SeedSelectRoute(
        menuRect: menuRect,
        alignment: openAbove ? Alignment.bottomLeft : Alignment.topLeft,
        options: widget.options,
        selectedValue: widget.value,
        semanticLabel: widget.semanticLabel,
        barrierLabel: barrierLabel,
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _open = false;
    });
    if (selected != null) {
      widget.onChanged(selected);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool enabled = widget.enabled;
    final Color backgroundColor = !enabled
        ? colors.bgDisabled
        : (_hovered ? colors.bgTransparentPressed : colors.bgTransparent);
    final Color pressedBackgroundColor =
        enabled ? colors.bgTransparentPressed : colors.bgDisabled;
    final Color valueColor = enabled ? colors.fgNeutral : colors.fgDisabled;
    final Color iconColor = enabled ? colors.fgNeutralMuted : colors.fgDisabled;
    final TextStyle valueStyle =
        SeedTypography.fromScale(4).copyWith(color: valueColor);

    final Widget trigger = SeedPressSurface(
      key: _triggerKey,
      onTap: enabled ? _openMenu : null,
      enabled: enabled,
      backgroundColor: backgroundColor,
      pressedBackgroundColor: pressedBackgroundColor,
      borderRadius: BorderRadius.circular(radii.r2),
      border: Border.all(color: colors.strokeNeutralWeak, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: _selectPaddingX),
      minWidth: widget.minWidth,
      minHeight: _tablePaginationHeight,
      semanticLabel: widget.semanticLabel,
      isButton: true,
      focusNode: _focusNode,
      cursor: enabled ? null : SystemMouseCursors.forbidden,
      child: SizedBox(
        height: _tablePaginationHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _selectValueMinWidth,
              ),
              child: Text(
                widget.valueLabel,
                style: valueStyle,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: _selectGap),
            AnimatedRotation(
              turns: _open ? 0.5 : 0,
              duration: reduceMotion
                  ? Duration.zero
                  : (_open ? SeedMotion.d3 : SeedMotion.d2),
              curve: SeedMotion.easing,
              child: SizedBox(
                width: _selectIconSize,
                height: _selectIconSize,
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: _selectIconSize,
                  color: iconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      value: widget.valueLabel,
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: trigger,
      ),
    );
  }
}

class _SeedSelectRoute extends PopupRoute<int> {
  _SeedSelectRoute({
    required this.menuRect,
    required this.alignment,
    required this.options,
    required this.selectedValue,
    required this.semanticLabel,
    required this.barrierLabel,
  });

  final Rect menuRect;
  final Alignment alignment;
  final List<_SeedSelectOption> options;
  final int selectedValue;
  final String semanticLabel;
  final String barrierLabel;
  CurvedAnimation? _curvedAnimation;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => null;

  @override
  Duration get transitionDuration => SeedMotion.d3;

  @override
  Duration get reverseTransitionDuration => SeedMotion.d2;

  @override
  Animation<double> createAnimation() {
    final Animation<double> parent = super.createAnimation();
    _curvedAnimation = CurvedAnimation(
      parent: parent,
      curve: SeedMotion.enter,
      reverseCurve: SeedMotion.exit,
    );
    return _curvedAnimation!;
  }

  @override
  void dispose() {
    _curvedAnimation?.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Stack(
      children: <Widget>[
        Positioned(
          left: menuRect.left,
          top: menuRect.top,
          width: menuRect.width,
          height: menuRect.height,
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.escape): () {
                Navigator.of(context).maybePop();
              },
            },
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: _SeedSelectMenu(
                options: options,
                selectedValue: selectedValue,
                height: menuRect.height,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation.drive(Tween<double>(begin: 0.95, end: 1)),
        alignment: alignment,
        child: child,
      ),
    );
  }
}

class _SeedSelectMenu extends StatefulWidget {
  const _SeedSelectMenu({
    required this.options,
    required this.selectedValue,
    required this.height,
  });

  final List<_SeedSelectOption> options;
  final int selectedValue;
  final double height;

  @override
  State<_SeedSelectMenu> createState() => _SeedSelectMenuState();
}

class _SeedSelectMenuState extends State<_SeedSelectMenu> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    final int selectedIndex = widget.options.indexWhere(
      (_SeedSelectOption option) => option.value == widget.selectedValue,
    );
    if (selectedIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) {
          return;
        }
        final ScrollPosition position = _controller.position;
        final double target = selectedIndex * _menuItemEstimatedHeight -
            (position.viewportDimension - _menuItemEstimatedHeight) / 2;
        final double offset =
            target.clamp(0.0, position.maxScrollExtent).toDouble();
        if (offset != _controller.offset) {
          _controller.jumpTo(offset);
        }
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
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: colors.bgLayerFloating,
        borderRadius: BorderRadius.circular(radii.r5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: dark ? _menuShadowDark : _menuShadowLight,
            offset: _menuShadowOffset,
            blurRadius: _menuShadowBlurRadius,
            spreadRadius: 0,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: math.min(widget.height, _menuMaxHeightLimit),
        child: ListView.builder(
          controller: _controller,
          padding: const EdgeInsets.symmetric(vertical: _menuPaddingY),
          itemCount: widget.options.length,
          itemBuilder: (BuildContext context, int index) {
            final _SeedSelectOption option = widget.options[index];
            return _SeedSelectMenuItem(
              option: option,
              selected: option.value == widget.selectedValue,
              autofocus: option.value == widget.selectedValue,
              onSelected: (int value) {
                Navigator.of(context).pop(value);
              },
            );
          },
        ),
      ),
    );
  }
}

class _SeedSelectMenuItem extends StatefulWidget {
  const _SeedSelectMenuItem({
    required this.option,
    required this.selected,
    required this.autofocus,
    required this.onSelected,
  });

  final _SeedSelectOption option;
  final bool selected;
  final bool autofocus;
  final ValueChanged<int> onSelected;

  @override
  State<_SeedSelectMenuItem> createState() => _SeedSelectMenuItemState();
}

class _SeedSelectMenuItemState extends State<_SeedSelectMenuItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final TextStyle labelStyle =
        SeedTypography.fromScale(4).copyWith(color: colors.fgNeutral);
    final Widget item = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _menuItemOuterPaddingX),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) {
          if (!_hovered) {
            setState(() {
              _hovered = true;
            });
          }
        },
        onExit: (_) {
          if (_hovered) {
            setState(() {
              _hovered = false;
            });
          }
        },
        child: SeedPressSurface(
          onTap: () => widget.onSelected(widget.option.value),
          enabled: true,
          autofocus: widget.autofocus,
          backgroundColor:
              _hovered ? colors.bgTransparentPressed : colors.bgTransparent,
          pressedBackgroundColor: colors.bgTransparentPressed,
          borderRadius: BorderRadius.circular(radii.r3),
          padding: const EdgeInsets.symmetric(
            horizontal: _menuItemInnerPaddingX,
            vertical: _menuItemPaddingY,
          ),
          isButton: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.option.label,
                  style: labelStyle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: _menuItemGap),
              SizedBox(
                width: _menuIndicatorSize,
                height: _menuIndicatorSize,
                child: widget.selected
                    ? Icon(
                        Icons.check,
                        size: _menuIndicatorSize,
                        color: colors.fgNeutral,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      selected: widget.selected,
      child: item,
    );
  }
}
