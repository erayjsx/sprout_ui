import 'dart:math' as math;

import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_badge.dart';
import 'seed_press_surface.dart';

enum SeedProgressBoardPlatform { figma, react, lynx, ios, android }

extension SeedProgressBoardPlatformLabel on SeedProgressBoardPlatform {
  String get label {
    switch (this) {
      case SeedProgressBoardPlatform.figma:
        return 'Figma';
      case SeedProgressBoardPlatform.react:
        return 'React';
      case SeedProgressBoardPlatform.lynx:
        return 'Lynx';
      case SeedProgressBoardPlatform.ios:
        return 'iOS';
      case SeedProgressBoardPlatform.android:
        return 'Android';
    }
  }
}

enum SeedProgressBoardStatus {
  ready,
  inProgress,
  notReady,
  deprecated,
  notPlanned,
}

extension SeedProgressBoardStatusStyle on SeedProgressBoardStatus {
  String get label {
    switch (this) {
      case SeedProgressBoardStatus.ready:
        return 'Done';
      case SeedProgressBoardStatus.inProgress:
        return 'In Progress';
      case SeedProgressBoardStatus.notReady:
        return 'Not Ready';
      case SeedProgressBoardStatus.deprecated:
        return 'Deprecated';
      case SeedProgressBoardStatus.notPlanned:
        return 'Not Planned';
    }
  }

  SeedBadgeTone get tone {
    switch (this) {
      case SeedProgressBoardStatus.ready:
        return SeedBadgeTone.positive;
      case SeedProgressBoardStatus.inProgress:
        return SeedBadgeTone.warning;
      case SeedProgressBoardStatus.notReady:
      case SeedProgressBoardStatus.deprecated:
      case SeedProgressBoardStatus.notPlanned:
        return SeedBadgeTone.neutral;
    }
  }
}

class SeedProgressBoardPlatformState {
  const SeedProgressBoardPlatformState({
    required this.status,
    this.url,
    this.note,
  });

  final SeedProgressBoardStatus status;
  final String? url;
  final String? note;
}

class SeedProgressBoardComponent {
  const SeedProgressBoardComponent({
    required this.id,
    required this.name,
    this.url,
    this.platforms =
        const <SeedProgressBoardPlatform, SeedProgressBoardPlatformState>{},
  });

  final String id;
  final String name;
  final String? url;
  final Map<SeedProgressBoardPlatform, SeedProgressBoardPlatformState>
      platforms;
}

typedef SeedProgressBoardUrlCallback = void Function(String url);

const double _dimensionX1_5 = 6;
const double _dimensionX4 = 16;
const double _headerHeight = 39;
const double _rowHeight = 48;
const double _maxFirstColumnWidth = 160;
const double _minPlatformColumnWidth = 128;

class SeedProgressBoard extends StatefulWidget {
  const SeedProgressBoard({
    super.key,
    required this.components,
    this.platforms = SeedProgressBoardPlatform.values,
    this.emptyMessage = '컴포넌트 데이터가 없습니다.',
    this.onUrlTap,
    this.semanticLabel,
  });

  final List<SeedProgressBoardComponent> components;
  final List<SeedProgressBoardPlatform> platforms;
  final String emptyMessage;
  final SeedProgressBoardUrlCallback? onUrlTap;
  final String? semanticLabel;

  @override
  State<SeedProgressBoard> createState() => _SeedProgressBoardState();
}

class _SeedProgressBoardState extends State<SeedProgressBoard> {
  int? _hoveredRowIndex;

  void _setHoveredRow(int? index) {
    if (_hoveredRowIndex != index) {
      setState(() {
        _hoveredRowIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    if (widget.components.isEmpty) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              widget.emptyMessage,
              style: typography.bodySmall.copyWith(color: colors.fgNeutral),
            ),
          ),
        ),
      );
    }
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final TextStyle headerStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.fgNeutral);
    final TextStyle nameStyle = SeedTypography.fromScale(
      4,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.fgNeutral);
    final BorderSide bottomBorder = BorderSide(
      color: colors.strokeNeutralMuted,
      width: 1,
    );

    Widget buildCell({
      required Widget child,
      required double width,
      required double height,
      required bool firstColumn,
      required bool header,
      required int? rowIndex,
    }) {
      final bool hovered = rowIndex != null && rowIndex == _hoveredRowIndex;
      final Color background = header && firstColumn
          ? colors.bgLayer
          : hovered
              ? colors.bgNeutralWeak
              : header
                  ? Colors.transparent
                  : firstColumn
                      ? colors.bgLayer
                      : Colors.transparent;
      return AnimatedContainer(
        duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
        curve: SeedMotion.easing,
        width: width,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: _dimensionX4),
        alignment: firstColumn ? Alignment.centerLeft : Alignment.center,
        decoration: BoxDecoration(
          color: background,
          border: Border(bottom: bottomBorder),
        ),
        child: header ? Semantics(header: true, child: child) : child,
      );
    }

    Widget buildLink({
      required Widget Function(bool hovered) builder,
      required VoidCallback? onTap,
      required String? semanticLabel,
    }) {
      return _SeedProgressBoardLink(
        onTap: onTap,
        semanticLabel: semanticLabel,
        builder: builder,
      );
    }

    Widget buildComponentName(SeedProgressBoardComponent component) {
      final String? url = component.url;
      if (url == null) {
        return Text(
          component.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: nameStyle,
        );
      }
      final VoidCallback? onTap =
          widget.onUrlTap == null ? null : () => widget.onUrlTap!(url);
      return buildLink(
        onTap: onTap,
        semanticLabel: component.name,
        builder: (bool hovered) {
          return Text(
            component.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: nameStyle.copyWith(
              color: colors.fgBrand,
              decoration: hovered && onTap != null
                  ? TextDecoration.underline
                  : TextDecoration.none,
              decorationColor: colors.fgBrand,
            ),
          );
        },
      );
    }

    Widget buildStatusCell(
      SeedProgressBoardComponent component,
      SeedProgressBoardPlatform platform,
      bool rowHovered,
    ) {
      final SeedProgressBoardPlatformState? state =
          component.platforms[platform];
      if (state == null) {
        return const SizedBox.shrink();
      }
      final SeedBadge badge = SeedBadge(
        label: state.status.label,
        variant: SeedBadgeVariant.weak,
        tone: state.status.tone,
        size: SeedBadgeSize.large,
      );
      final String? url = state.url;
      final VoidCallback? onUrlTap = url == null || widget.onUrlTap == null
          ? null
          : () => widget.onUrlTap!(url);
      final Widget badgeWidget = url == null
          ? badge
          : buildLink(
              onTap: onUrlTap,
              semanticLabel: state.status.label,
              builder: (bool hovered) {
                return DefaultTextStyle.merge(
                  style: TextStyle(
                    decoration: hovered && onUrlTap != null
                        ? TextDecoration.underline
                        : TextDecoration.none,
                  ),
                  child: badge,
                );
              },
            );
      final List<Widget> children = <Widget>[
        Flexible(fit: FlexFit.loose, child: badgeWidget),
      ];
      if (state.note != null) {
        children.add(const SizedBox(width: _dimensionX1_5));
        children.add(
          _SeedProgressBoardNoteButton(
            message: state.note!,
            color: colors.fgNeutralMuted,
            activeColor: colors.fgNeutral,
          ),
        );
      }
      if (url != null) {
        children.add(const SizedBox(width: _dimensionX1_5));
        children.add(
          AnimatedOpacity(
            duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
            curve: SeedMotion.easing,
            opacity: rowHovered ? 1 : 0,
            child: Icon(
              Icons.arrow_forward,
              size: 12,
              color: colors.fgNeutral,
            ),
          ),
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double viewportWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : _maxFirstColumnWidth +
                  widget.platforms.length * _minPlatformColumnWidth;
          final double firstColumnWidth =
              math.min(_maxFirstColumnWidth, viewportWidth * 0.45);
          final double availablePlatformWidth =
              math.max(0, viewportWidth - firstColumnWidth);
          final int columnCount = widget.platforms.length;
          final double platformColumnWidth = columnCount == 0
              ? 0
              : math.max(
                  _minPlatformColumnWidth,
                  availablePlatformWidth / columnCount,
                );
          final double platformContentWidth = platformColumnWidth * columnCount;
          final double platformViewportWidth =
              math.min(availablePlatformWidth, platformContentWidth);

          final Widget leftHeader = buildCell(
            child: Text(
              'Component',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: headerStyle,
            ),
            width: firstColumnWidth,
            height: _headerHeight,
            firstColumn: true,
            header: true,
            rowIndex: null,
          );
          final List<Widget> leftRows = <Widget>[];
          for (int index = 0; index < widget.components.length; index++) {
            final SeedProgressBoardComponent component =
                widget.components[index];
            final Widget cell = buildCell(
              child: buildComponentName(component),
              width: firstColumnWidth,
              height: _rowHeight,
              firstColumn: true,
              header: false,
              rowIndex: index,
            );
            leftRows.add(
              MouseRegion(
                onEnter: (_) => _setHoveredRow(index),
                onExit: (_) {
                  if (_hoveredRowIndex == index) {
                    _setHoveredRow(null);
                  }
                },
                child: cell,
              ),
            );
          }
          final Widget leftColumn = SizedBox(
            width: firstColumnWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[leftHeader, ...leftRows],
            ),
          );

          final Widget platformHeaderRow = Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final SeedProgressBoardPlatform platform in widget.platforms)
                buildCell(
                  child: Text(
                    platform.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: headerStyle,
                  ),
                  width: platformColumnWidth,
                  height: _headerHeight,
                  firstColumn: false,
                  header: true,
                  rowIndex: null,
                ),
            ],
          );
          final List<Widget> platformRows = <Widget>[];
          for (int index = 0; index < widget.components.length; index++) {
            final SeedProgressBoardComponent component =
                widget.components[index];
            final bool rowHovered = _hoveredRowIndex == index;
            final Widget row = AnimatedContainer(
              duration:
                  reduceMotion ? Duration.zero : SeedMotion.colorTransition,
              curve: SeedMotion.easing,
              width: platformContentWidth,
              height: _rowHeight,
              decoration: BoxDecoration(
                color: rowHovered ? colors.bgNeutralWeak : Colors.transparent,
                border: Border(bottom: bottomBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final SeedProgressBoardPlatform platform
                      in widget.platforms)
                    SizedBox(
                      width: platformColumnWidth,
                      height: _rowHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _dimensionX4,
                        ),
                        child: Center(
                          child: buildStatusCell(
                            component,
                            platform,
                            rowHovered,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
            platformRows.add(
              MouseRegion(
                onEnter: (_) => _setHoveredRow(index),
                onExit: (_) {
                  if (_hoveredRowIndex == index) {
                    _setHoveredRow(null);
                  }
                },
                child: row,
              ),
            );
          }
          final Widget platformColumn = SizedBox(
            width: platformContentWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[platformHeaderRow, ...platformRows],
            ),
          );
          final Widget platformArea = SizedBox(
            width: platformViewportWidth,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: platformColumn,
            ),
          );
          return SizedBox(
            width: viewportWidth,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[leftColumn, platformArea],
            ),
          );
        },
      ),
    );
  }
}

class _SeedProgressBoardNoteButton extends StatefulWidget {
  const _SeedProgressBoardNoteButton({
    required this.message,
    required this.color,
    required this.activeColor,
  });

  final String message;
  final Color color;
  final Color activeColor;

  @override
  State<_SeedProgressBoardNoteButton> createState() =>
      _SeedProgressBoardNoteButtonState();
}

class _SeedProgressBoardNoteButtonState
    extends State<_SeedProgressBoardNoteButton> {
  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();
  bool _hovered = false;
  bool _focused = false;

  void _setHovered(bool value) {
    if (_hovered != value) {
      setState(() {
        _hovered = value;
      });
    }
  }

  void _setFocused(bool value) {
    if (_focused != value) {
      setState(() {
        _focused = value;
      });
    }
  }

  void _showTooltip() {
    _tooltipKey.currentState?.ensureTooltipVisible();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      _showTooltip();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final bool highlighted = _hovered || _focused;
    return Tooltip(
      key: _tooltipKey,
      message: widget.message,
      triggerMode: TooltipTriggerMode.tap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: Focus(
          onFocusChange: _setFocused,
          onKeyEvent: _handleKeyEvent,
          child: Semantics(
            button: true,
            label: '비고 보기',
            onTap: _showTooltip,
            child: Icon(
              Icons.info_outline,
              size: _dimensionX4,
              color: highlighted ? widget.activeColor : widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedProgressBoardLink extends StatefulWidget {
  const _SeedProgressBoardLink({
    required this.onTap,
    required this.builder,
    this.semanticLabel,
  });

  final VoidCallback? onTap;
  final Widget Function(bool hovered) builder;
  final String? semanticLabel;

  @override
  State<_SeedProgressBoardLink> createState() => _SeedProgressBoardLinkState();
}

class _SeedProgressBoardLinkState extends State<_SeedProgressBoardLink> {
  bool _hovered = false;

  void _setHovered(bool hovered) {
    if (_hovered != hovered) {
      setState(() {
        _hovered = hovered;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SeedRadii radii = SeedRadii.of(context);
    final Widget child = widget.builder(_hovered);
    if (widget.onTap == null) {
      return Semantics(
        link: true,
        label: widget.semanticLabel,
        excludeSemantics: widget.semanticLabel != null,
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: child,
        ),
      );
    }
    return Semantics(
      link: true,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: SeedPressSurface(
          onTap: widget.onTap,
          scaleOnPress: false,
          backgroundColor: Colors.transparent,
          pressedBackgroundColor: Colors.transparent,
          borderRadius: BorderRadius.circular(radii.r1),
          padding: EdgeInsets.zero,
          cursor: SystemMouseCursors.click,
          child: child,
        ),
      ),
    );
  }
}
