import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

const double _paginationSlotSize = 40;
const double _paginationIconSize = 16;
const double _narrowBreakpoint = 480;
const int _compactVisibleItemCount = 7;
const int _expandedVisibleItemCount = 9;
const String _defaultRootSemanticLabel = '페이지 탐색';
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

enum _EllipsisSide { start, end }

class _PaginationEntry {
  const _PaginationEntry.page(this.page)
      : isEllipsis = false,
        side = null;

  const _PaginationEntry.ellipsis(this.side)
      : isEllipsis = true,
        page = 0;

  final bool isEllipsis;
  final int page;
  final _EllipsisSide? side;
}

List<_PaginationEntry> _pageEntries(int start, int end) {
  return List<_PaginationEntry>.generate(
    end - start + 1,
    (int index) => _PaginationEntry.page(start + index),
  );
}

List<_PaginationEntry> _compactEntries(int page, int totalPages) {
  if (page <= 3) {
    return <_PaginationEntry>[
      ..._pageEntries(1, 4),
      const _PaginationEntry.ellipsis(_EllipsisSide.end),
    ];
  }
  if (page >= totalPages - 2) {
    return <_PaginationEntry>[
      const _PaginationEntry.ellipsis(_EllipsisSide.start),
      ..._pageEntries(totalPages - 3, totalPages),
    ];
  }
  return <_PaginationEntry>[
    const _PaginationEntry.ellipsis(_EllipsisSide.start),
    ..._pageEntries(page - 1, page + 1),
    const _PaginationEntry.ellipsis(_EllipsisSide.end),
  ];
}

List<_PaginationEntry> _createEntries(
  int page,
  int totalPages,
  int visibleItemCount,
) {
  final int navigationItemCount = totalPages > 1 ? 2 : 0;
  final int availableItemCount = visibleItemCount - navigationItemCount;
  if (totalPages <= availableItemCount) {
    return _pageEntries(1, totalPages);
  }
  if (availableItemCount == 5) {
    return _compactEntries(page, totalPages);
  }
  final int siblingCount = (availableItemCount - 5) ~/ 2;
  final int edgePageCount = availableItemCount - 2;
  final int edgeThreshold = edgePageCount - siblingCount;
  if (page <= edgeThreshold) {
    return <_PaginationEntry>[
      ..._pageEntries(1, edgePageCount),
      const _PaginationEntry.ellipsis(_EllipsisSide.end),
      _PaginationEntry.page(totalPages),
    ];
  }
  if (page >= totalPages - edgeThreshold + 1) {
    return <_PaginationEntry>[
      const _PaginationEntry.page(1),
      const _PaginationEntry.ellipsis(_EllipsisSide.start),
      ..._pageEntries(totalPages - edgePageCount + 1, totalPages),
    ];
  }
  return <_PaginationEntry>[
    const _PaginationEntry.page(1),
    const _PaginationEntry.ellipsis(_EllipsisSide.start),
    ..._pageEntries(page - siblingCount, page + siblingCount),
    const _PaginationEntry.ellipsis(_EllipsisSide.end),
    _PaginationEntry.page(totalPages),
  ];
}

int _clampPage(int page, int totalPages) {
  if (totalPages <= 0) {
    return 1;
  }
  if (page < 1) {
    return 1;
  }
  if (page > totalPages) {
    return totalPages;
  }
  return page;
}

class SeedPagination extends StatefulWidget {
  const SeedPagination({
    super.key,
    required this.totalPages,
    this.page,
    this.defaultPage = 1,
    this.onPageChange,
    this.visibleItemCount,
    this.disabled = false,
    this.semanticLabel,
    this.previousPageSemanticLabel = _defaultPreviousSemanticLabel,
    this.nextPageSemanticLabel = _defaultNextSemanticLabel,
    this.pageSemanticLabelBuilder,
    this.numberFormatter,
  })  : assert(totalPages >= 0),
        assert(
          visibleItemCount == null ||
              visibleItemCount == _compactVisibleItemCount ||
              visibleItemCount == _expandedVisibleItemCount,
        );

  final int totalPages;
  final int? page;
  final int defaultPage;
  final ValueChanged<int>? onPageChange;
  final int? visibleItemCount;
  final bool disabled;
  final String? semanticLabel;
  final String previousPageSemanticLabel;
  final String nextPageSemanticLabel;
  final String Function(int page)? pageSemanticLabelBuilder;
  final String Function(int value)? numberFormatter;

  @override
  State<SeedPagination> createState() => _SeedPaginationState();
}

class _SeedPaginationState extends State<SeedPagination> {
  late int _internalPage;
  String? _constraintKey;

  bool get _controlled => widget.page != null;

  int get _rawPage => widget.page ?? _internalPage;

  int get _currentPage => _clampPage(_rawPage, widget.totalPages);

  @override
  void initState() {
    super.initState();
    _internalPage = widget.defaultPage;
    _scheduleConstraintCheck();
  }

  @override
  void didUpdateWidget(covariant SeedPagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_controlled) {
      final int clamped = _clampPage(_internalPage, widget.totalPages);
      if (clamped != _internalPage) {
        _internalPage = clamped;
      }
    }
    _scheduleConstraintCheck();
  }

  void _scheduleConstraintCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final int? rawPage = widget.page;
      if (rawPage == null) {
        _constraintKey = null;
        return;
      }
      final int clamped = _clampPage(rawPage, widget.totalPages);
      if (clamped == rawPage) {
        _constraintKey = null;
        return;
      }
      final String key = '$rawPage:${widget.totalPages}:$clamped';
      if (_constraintKey == key) {
        return;
      }
      _constraintKey = key;
      widget.onPageChange?.call(clamped);
    });
  }

  void _goToPage(int nextPage) {
    if (widget.disabled) {
      return;
    }
    final int constrained = _clampPage(nextPage, widget.totalPages);
    if (constrained == _currentPage) {
      return;
    }
    if (!_controlled) {
      setState(() {
        _internalPage = constrained;
      });
    }
    widget.onPageChange?.call(constrained);
  }

  void _goToPreviousPage() {
    if (!widget.disabled && _currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

  void _goToNextPage() {
    if (!widget.disabled && _currentPage < widget.totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = widget.totalPages;
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }
    final SeedColors colors = SeedColors.of(context);
    final int currentPage = _currentPage;
    final int resolvedVisibleItemCount = widget.visibleItemCount ??
        (MediaQuery.sizeOf(context).width < _narrowBreakpoint
            ? _compactVisibleItemCount
            : _expandedVisibleItemCount);
    final List<_PaginationEntry> entries = _createEntries(
      currentPage,
      totalPages,
      resolvedVisibleItemCount,
    );
    final bool hasPreviousPage = currentPage > 1;
    final bool hasNextPage = currentPage < totalPages;
    final bool disabled = widget.disabled;
    final String Function(int value) formatNumber =
        widget.numberFormatter ?? _formatNumber;

    final List<Widget> children = <Widget>[];
    if (hasPreviousPage) {
      children.add(
        SeedPaginationButton(
          enabled: !disabled,
          onPressed: _goToPreviousPage,
          semanticLabel: widget.previousPageSemanticLabel,
          child: const Icon(Icons.chevron_left),
        ),
      );
    } else {
      children.add(const _SeedPaginationPlaceholder());
    }
    for (final _PaginationEntry entry in entries) {
      if (entry.isEllipsis) {
        children.add(
          _SeedPaginationEllipsis(
            key: ValueKey<String>('ellipsis-${entry.side?.name}'),
            color: colors.fgNeutral,
          ),
        );
      } else {
        final String formatted = formatNumber(entry.page);
        final String pageLabel =
            widget.pageSemanticLabelBuilder?.call(entry.page) ??
                '$formatted페이지';
        final int entryPage = entry.page;
        children.add(
          SeedPaginationPageItem(
            key: ValueKey<int>(entryPage),
            label: formatted,
            selected: entryPage == currentPage,
            enabled: !disabled,
            onPressed: () => _goToPage(entryPage),
            semanticLabel: pageLabel,
          ),
        );
      }
    }
    if (hasNextPage) {
      children.add(
        SeedPaginationButton(
          enabled: !disabled,
          onPressed: _goToNextPage,
          semanticLabel: widget.nextPageSemanticLabel,
          child: const Icon(Icons.chevron_right),
        ),
      );
    } else {
      children.add(const _SeedPaginationPlaceholder());
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: widget.semanticLabel ?? _defaultRootSemanticLabel,
      enabled: disabled ? false : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class SeedPaginationButton extends StatefulWidget {
  const SeedPaginationButton({
    super.key,
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedPaginationButton> createState() => _SeedPaginationButtonState();
}

class _SeedPaginationButtonState extends State<SeedPaginationButton> {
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
    final bool interactive = widget.enabled && widget.onPressed != null;
    final Color iconColor = interactive ? colors.fgNeutral : colors.fgDisabled;
    final Color backgroundColor = interactive && _hovered
        ? colors.bgTransparentPressed
        : colors.bgTransparent;

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: interactive ? widget.onPressed : null,
        enabled: interactive,
        backgroundColor: backgroundColor,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r2),
        padding: EdgeInsets.zero,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: interactive ? null : SystemMouseCursors.forbidden,
        child: SizedBox(
          width: _paginationSlotSize,
          height: _paginationSlotSize,
          child: Center(
            child: SizedBox(
              width: _paginationIconSize,
              height: _paginationIconSize,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    color: iconColor,
                    size: _paginationIconSize,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SeedPaginationPageItem extends StatefulWidget {
  const SeedPaginationPageItem({
    super.key,
    required this.label,
    this.selected = false,
    this.enabled = true,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SeedPaginationPageItem> createState() => _SeedPaginationPageItemState();
}

class _SeedPaginationPageItemState extends State<SeedPaginationPageItem> {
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
    final bool selected = widget.selected;
    final bool resolvedEnabled =
        widget.enabled && (selected || widget.onPressed != null);
    final Color baseBackground = !resolvedEnabled
        ? (selected ? colors.bgDisabled : colors.bgTransparent)
        : (selected ? colors.bgNeutralSolid : colors.bgTransparent);
    final Color hoverBackgroundColor = !resolvedEnabled
        ? baseBackground
        : (selected
            ? colors.bgNeutralSolidPressed
            : colors.bgTransparentPressed);
    final Color backgroundColor =
        resolvedEnabled && _hovered ? hoverBackgroundColor : baseBackground;
    final Color pressedBackgroundColor = !resolvedEnabled
        ? baseBackground
        : (selected
            ? colors.bgNeutralSolidPressed
            : colors.bgTransparentPressed);
    final Color labelColor = !resolvedEnabled
        ? colors.fgDisabled
        : (selected ? colors.fgOnNeutralSolid : colors.fgNeutral);
    final TextStyle labelStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.bold,
    ).copyWith(color: labelColor);

    final Widget surface = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SeedPressSurface(
        onTap: resolvedEnabled
            ? () {
                if (selected) {
                  return;
                }
                widget.onPressed?.call();
              }
            : null,
        enabled: resolvedEnabled,
        backgroundColor: backgroundColor,
        pressedBackgroundColor: pressedBackgroundColor,
        borderRadius: BorderRadius.circular(radii.r2),
        padding: EdgeInsets.zero,
        semanticLabel: widget.semanticLabel,
        isButton: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: resolvedEnabled ? null : SystemMouseCursors.forbidden,
        child: SizedBox(
          width: _paginationSlotSize,
          height: _paginationSlotSize,
          child: Center(
            child: Text(
              widget.label,
              style: labelStyle,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );

    return Semantics(
      selected: selected,
      child: surface,
    );
  }
}

class _SeedPaginationPlaceholder extends StatelessWidget {
  const _SeedPaginationPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: _paginationSlotSize,
        height: _paginationSlotSize,
      ),
    );
  }
}

class _SeedPaginationEllipsis extends StatelessWidget {
  const _SeedPaginationEllipsis({
    super.key,
    required this.color,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: _paginationSlotSize,
        height: _paginationSlotSize,
        child: Center(
          child: SizedBox(
            width: _paginationIconSize,
            height: _paginationIconSize,
            child: Icon(
              Icons.more_horiz,
              size: _paginationIconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
