import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedAlertDialogActionsLayout { auto, horizontal, vertical }

const double _alertDialogMaxWidth = 272;
const double _alertDialogMarginX = 32;
const double _alertDialogMarginY = 64;
const double _alertDialogEnterScale = 1.3;
const double _alertDialogHeaderPaddingX = 20;
const double _alertDialogHeaderPaddingTop = 20;
const double _alertDialogHeaderGap = 6;
const double _alertDialogFooterPaddingX = 20;
const double _alertDialogFooterPaddingTop = 16;
const double _alertDialogFooterPaddingBottom = 20;
const double _alertDialogFooterGap = 8;

class SeedAlertDialog extends StatelessWidget {
  const SeedAlertDialog({
    super.key,
    this.title,
    this.description,
    this.content,
    this.child,
    this.actions,
    this.footer,
    this.actionsLayout = SeedAlertDialogActionsLayout.auto,
    this.semanticLabel,
    this.maxWidth = _alertDialogMaxWidth,
  })  : assert(content == null || child == null,
            'Provide either content or child, not both.'),
        assert(footer == null || actions == null,
            'Provide either footer or actions, not both.'),
        assert(maxWidth > 0, 'maxWidth must be greater than zero.');

  final String? title;
  final String? description;
  final Widget? content;
  final Widget? child;
  final List<Widget>? actions;
  final Widget? footer;
  final SeedAlertDialogActionsLayout actionsLayout;
  final String? semanticLabel;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final double verticalInset =
        math.max(media.padding.top, media.padding.bottom) + _alertDialogMarginY;
    final double availableWidth = math.max(
      0,
      media.size.width -
          media.padding.left -
          media.padding.right -
          _alertDialogMarginX * 2,
    );
    final double availableHeight = math.max(
      0,
      media.size.height - verticalInset * 2,
    );
    final double resolvedWidth = math.min(maxWidth, availableWidth);
    final Widget? bodyContent = content ?? child;
    final Widget? resolvedFooter = footer ??
        (actions != null && actions!.isNotEmpty
            ? _SeedAlertDialogActionLayout(
                layout: actionsLayout,
                gap: _alertDialogFooterGap,
                children: actions!,
              )
            : null);
    final bool hasHeader =
        title != null || description != null || bodyContent != null;

    final List<Widget> headerChildren = <Widget>[];
    if (title != null) {
      headerChildren.add(
        Semantics(
          header: true,
          child: Text(
            title!,
            style: typography.sectionTitle.copyWith(color: colors.fgNeutral),
          ),
        ),
      );
    }
    if (title != null && (description != null || bodyContent != null)) {
      headerChildren.add(const SizedBox(height: _alertDialogHeaderGap));
    }
    if (description != null) {
      headerChildren.add(
        Text(
          description!,
          style: typography.body.copyWith(color: colors.fgNeutral),
        ),
      );
    }
    if (description != null && bodyContent != null) {
      headerChildren.add(const SizedBox(height: _alertDialogHeaderGap));
    }
    if (bodyContent != null) {
      headerChildren.add(bodyContent);
    }

    final Widget? header = hasHeader
        ? Padding(
            padding: const EdgeInsets.fromLTRB(
              _alertDialogHeaderPaddingX,
              _alertDialogHeaderPaddingTop,
              _alertDialogHeaderPaddingX,
              0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: headerChildren,
            ),
          )
        : null;

    final Widget? footerWidget = resolvedFooter == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              _alertDialogFooterPaddingX,
              _alertDialogFooterPaddingTop,
              _alertDialogFooterPaddingX,
              _alertDialogFooterPaddingBottom,
            ),
            child: _SeedAlertDialogStretch(child: resolvedFooter),
          );

    final Widget card = Material(
      color: colors.bgLayerFloating,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radii.r5),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (header != null) header,
            if (footerWidget != null) footerWidget,
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: verticalInset,
        bottom: verticalInset,
        left: media.padding.left + _alertDialogMarginX,
        right: media.padding.right + _alertDialogMarginX,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight),
          child: SizedBox(
            width: resolvedWidth,
            child: Semantics(
              role: SemanticsRole.alertDialog,
              container: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showSeedAlertDialog<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  String? title,
  String? description,
  Widget? content,
  Widget? child,
  List<Widget>? actions,
  Widget? footer,
  SeedAlertDialogActionsLayout actionsLayout =
      SeedAlertDialogActionsLayout.auto,
  double maxWidth = _alertDialogMaxWidth,
  String? semanticLabel,
  bool barrierDismissible = false,
  bool closeOnEscape = true,
  bool skipAnimation = false,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  assert(
    builder != null ||
        title != null ||
        description != null ||
        content != null ||
        child != null ||
        footer != null ||
        (actions != null && actions.isNotEmpty),
    'showSeedAlertDialog requires a builder or dialog content.',
  );
  assert(content == null || child == null,
      'Provide either content or child, not both.');
  assert(footer == null || actions == null,
      'Provide either footer or actions, not both.');
  assert(maxWidth > 0, 'maxWidth must be greater than zero.');
  final SeedColors colors = SeedColors.of(context);
  final String resolvedBarrierLabel = barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _SeedAlertDialogRoute<T>(
      settings: routeSettings,
      barrierColor: barrierColor ?? colors.bgOverlay,
      barrierDismissible: barrierDismissible,
      barrierLabel: resolvedBarrierLabel,
      skipAnimation: skipAnimation,
      pageBuilder: (
        BuildContext dialogContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        final Widget dialog = builder != null
            ? builder(dialogContext)
            : SeedAlertDialog(
                title: title,
                description: description,
                content: content ?? child,
                actions: actions,
                footer: footer,
                actionsLayout: actionsLayout,
                semanticLabel: semanticLabel,
                maxWidth: maxWidth,
              );
        return Shortcuts(
          shortcuts: <ShortcutActivator, Intent>{
            const SingleActivator(
              LogicalKeyboardKey.escape,
            ): closeOnEscape
                ? const _SeedAlertDialogCloseIntent()
                : const DoNothingAndStopPropagationIntent(),
          },
          child: Actions(
            actions: <Type, Action<Intent>>{
              _SeedAlertDialogCloseIntent:
                  CallbackAction<_SeedAlertDialogCloseIntent>(
                onInvoke: (_SeedAlertDialogCloseIntent intent) {
                  Navigator.of(dialogContext).maybePop();
                  return null;
                },
              ),
              if (closeOnEscape)
                DismissIntent: CallbackAction<DismissIntent>(
                  onInvoke: (DismissIntent intent) {
                    Navigator.of(dialogContext).maybePop();
                    return null;
                  },
                ),
            },
            child: Focus(
              autofocus: true,
              child: dialog,
            ),
          ),
        );
      },
      transitionBuilder: (
        BuildContext transitionContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        if (skipAnimation ||
            MediaQuery.disableAnimationsOf(transitionContext)) {
          return child;
        }
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: SeedMotion.enterExpressive,
          reverseCurve: SeedMotion.exit,
        );
        return AnimatedBuilder(
          animation: curved,
          child: child,
          builder: (BuildContext context, Widget? animatedChild) {
            final bool reversing = animation.status == AnimationStatus.reverse;
            final double progress = curved.value.clamp(0.0, 1.0);
            final double scale = reversing
                ? 1
                : _alertDialogEnterScale +
                    (1 - _alertDialogEnterScale) * progress;
            return Opacity(
              opacity: progress,
              child: Transform.scale(
                scale: scale,
                child: animatedChild,
              ),
            );
          },
        );
      },
    ),
  );
}

class _SeedAlertDialogRoute<T> extends PopupRoute<T> {
  _SeedAlertDialogRoute({
    required this.pageBuilder,
    required this.transitionBuilder,
    required Color barrierColor,
    required bool barrierDismissible,
    required String barrierLabel,
    required this.skipAnimation,
    super.settings,
  })  : _barrierColor = barrierColor,
        _barrierDismissible = barrierDismissible,
        _barrierLabel = barrierLabel;

  final RoutePageBuilder pageBuilder;
  final RouteTransitionsBuilder transitionBuilder;
  final bool skipAnimation;
  final Color _barrierColor;
  final bool _barrierDismissible;
  final String _barrierLabel;

  @override
  Color? get barrierColor => _barrierColor;

  @override
  bool get barrierDismissible => _barrierDismissible;

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Duration get transitionDuration =>
      skipAnimation ? Duration.zero : SeedMotion.d4;

  @override
  Duration get reverseTransitionDuration =>
      skipAnimation ? Duration.zero : SeedMotion.d2;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return pageBuilder(context, animation, secondaryAnimation);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return transitionBuilder(context, animation, secondaryAnimation, child);
  }
}

class _SeedAlertDialogCloseIntent extends Intent {
  const _SeedAlertDialogCloseIntent();
}

class _SeedAlertDialogStretch extends StatelessWidget {
  const _SeedAlertDialogStretch({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[child],
    );
  }
}

class _SeedAlertDialogActionLayout extends MultiChildRenderObjectWidget {
  const _SeedAlertDialogActionLayout({
    required this.layout,
    required this.gap,
    required super.children,
  });

  final SeedAlertDialogActionsLayout layout;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderSeedAlertDialogActionLayout(layoutMode: layout, gap: gap);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSeedAlertDialogActionLayout renderObject,
  ) {
    renderObject
      ..layoutMode = layout
      ..gap = gap;
  }
}

class _SeedAlertDialogActionParentData
    extends ContainerBoxParentData<RenderBox> {}

class _RenderSeedAlertDialogActionLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SeedAlertDialogActionParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox,
            _SeedAlertDialogActionParentData> {
  _RenderSeedAlertDialogActionLayout({
    required SeedAlertDialogActionsLayout layoutMode,
    required double gap,
  })  : _layoutMode = layoutMode,
        _gap = gap;

  SeedAlertDialogActionsLayout _layoutMode;
  double _gap;

  set layoutMode(SeedAlertDialogActionsLayout value) {
    if (_layoutMode == value) {
      return;
    }
    _layoutMode = value;
    markNeedsLayout();
  }

  set gap(double value) {
    if (_gap == value) {
      return;
    }
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is _SeedAlertDialogActionParentData) {
      return;
    }
    child.parentData = _SeedAlertDialogActionParentData();
  }

  List<RenderBox> _children() {
    final List<RenderBox> children = <RenderBox>[];
    RenderBox? child = firstChild;
    while (child != null) {
      children.add(child);
      child = childAfter(child);
    }
    return children;
  }

  bool _shouldUseRow(List<RenderBox> children, double availableWidth) {
    if (children.length < 2) {
      return false;
    }
    if (_layoutMode == SeedAlertDialogActionsLayout.vertical) {
      return false;
    }
    if (_layoutMode == SeedAlertDialogActionsLayout.horizontal) {
      return true;
    }
    if (children.length != 2) {
      return false;
    }
    double total = 0;
    for (final RenderBox child in children) {
      total += child.getMaxIntrinsicWidth(double.infinity);
    }
    total += _gap * (children.length - 1);
    return total <= availableWidth * 1.25 + 0.01;
  }

  @override
  void performLayout() {
    final BoxConstraints constraints = this.constraints;
    final List<RenderBox> children = _children();
    if (children.isEmpty) {
      size = constraints.constrain(Size(constraints.maxWidth, 0));
      return;
    }
    final double availableWidth = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : children.fold<double>(
              0,
              (double sum, RenderBox child) =>
                  sum + child.getMaxIntrinsicWidth(double.infinity),
            ) +
            _gap * (children.length - 1);
    final bool useRow = _shouldUseRow(children, availableWidth);
    if (useRow) {
      final double totalGap = _gap * (children.length - 1);
      final double itemWidth =
          math.max(0, (availableWidth - totalGap) / children.length);
      double x = 0;
      double maxHeight = 0;
      for (final RenderBox child in children) {
        child.layout(
          BoxConstraints(
            minWidth: itemWidth,
            maxWidth: itemWidth,
          ),
          parentUsesSize: true,
        );
        final _SeedAlertDialogActionParentData parentData =
            child.parentData! as _SeedAlertDialogActionParentData;
        parentData.offset = Offset(x, 0);
        x += itemWidth + _gap;
        maxHeight = math.max(maxHeight, child.size.height);
      }
      size = constraints.constrain(Size(availableWidth, maxHeight));
      return;
    }
    double y = 0;
    double maxWidth = 0;
    for (int index = 0; index < children.length; index++) {
      final RenderBox child = children[index];
      child.layout(
        BoxConstraints(
          minWidth: availableWidth,
          maxWidth: availableWidth,
        ),
        parentUsesSize: true,
      );
      final _SeedAlertDialogActionParentData parentData =
          child.parentData! as _SeedAlertDialogActionParentData;
      parentData.offset = Offset(0, y);
      y += child.size.height;
      if (index < children.length - 1) {
        y += _gap;
      }
      maxWidth = math.max(maxWidth, child.size.width);
    }
    size = constraints.constrain(Size(maxWidth, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
