import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedTagGroupSize { t2, t3, t4 }

enum SeedTagGroupWeight { regular, bold }

enum SeedTagGroupTone { neutralSubtle, neutral, brand }

class SeedTagGroup extends StatelessWidget {
  const SeedTagGroup({
    super.key,
    required this.children,
    this.size = SeedTagGroupSize.t2,
    this.weight = SeedTagGroupWeight.regular,
    this.tone = SeedTagGroupTone.neutralSubtle,
    this.separator = ' · ',
    this.truncate = false,
    this.semanticLabel,
  });

  final List<Widget> children;
  final SeedTagGroupSize size;
  final SeedTagGroupWeight weight;
  final SeedTagGroupTone tone;
  final String separator;
  final bool truncate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final _SeedTagGroupMetrics metrics = _SeedTagGroupMetrics.resolve(size);
    final TextStyle separatorStyle = SeedTypography.fromScale(
      metrics.scale,
      weight: SeedTypography.regular,
    ).copyWith(color: colors.palette.gray600);

    Widget buildSeparator() {
      return ExcludeSemantics(
        child: Text(
          separator,
          style: separatorStyle,
          softWrap: false,
        ),
      );
    }

    Widget buildTruncateRow(bool bounded) {
      final List<Widget> rowChildren = <Widget>[];
      for (int index = 0; index < children.length; index++) {
        if (index > 0) {
          rowChildren.add(buildSeparator());
        }
        final Widget child = children[index];
        final double? flexShrink =
            child is SeedTagGroupItem ? child.flexShrink : null;
        if (bounded && (flexShrink == null || flexShrink > 0)) {
          final double shrink = flexShrink ?? 1;
          rowChildren.add(
            Flexible(
              flex: (shrink * 100).round().clamp(1, 1000000),
              fit: FlexFit.loose,
              child: child,
            ),
          );
        } else {
          rowChildren.add(child);
        }
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowChildren,
      );
    }

    Widget buildWrap() {
      final List<Widget> wrapChildren = <Widget>[];
      for (int index = 0; index < children.length; index++) {
        if (index > 0) {
          wrapChildren.add(buildSeparator());
        }
        wrapChildren.add(children[index]);
      }
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: wrapChildren,
      );
    }

    final Widget layout = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (truncate) {
          return buildTruncateRow(constraints.hasBoundedWidth);
        }
        if (!constraints.hasBoundedWidth) {
          final List<Widget> rowChildren = <Widget>[];
          for (int index = 0; index < children.length; index++) {
            if (index > 0) {
              rowChildren.add(buildSeparator());
            }
            rowChildren.add(children[index]);
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: rowChildren,
          );
        }
        return buildWrap();
      },
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _SeedTagGroupScope(
        size: size,
        weight: weight,
        tone: tone,
        truncate: truncate,
        child: layout,
      ),
    );
  }
}

class _SeedTagGroupScope extends InheritedWidget {
  const _SeedTagGroupScope({
    required this.size,
    required this.weight,
    required this.tone,
    required this.truncate,
    required super.child,
  });

  final SeedTagGroupSize size;
  final SeedTagGroupWeight weight;
  final SeedTagGroupTone tone;
  final bool truncate;

  static _SeedTagGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedTagGroupScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedTagGroupScope oldWidget) {
    return size != oldWidget.size ||
        weight != oldWidget.weight ||
        tone != oldWidget.tone ||
        truncate != oldWidget.truncate;
  }
}

class _SeedTagGroupMetrics {
  const _SeedTagGroupMetrics({
    required this.scale,
    required this.iconSize,
  });

  final int scale;
  final double iconSize;

  static _SeedTagGroupMetrics resolve(SeedTagGroupSize size) {
    switch (size) {
      case SeedTagGroupSize.t2:
        return const _SeedTagGroupMetrics(scale: 2, iconSize: 12);
      case SeedTagGroupSize.t3:
        return const _SeedTagGroupMetrics(scale: 3, iconSize: 13);
      case SeedTagGroupSize.t4:
        return const _SeedTagGroupMetrics(scale: 4, iconSize: 14);
    }
  }
}

class SeedTagGroupItem extends StatelessWidget {
  const SeedTagGroupItem({
    super.key,
    this.label,
    this.child,
    this.prefixIcon,
    this.suffixIcon,
    this.size,
    this.weight,
    this.tone,
    this.flexShrink = 1,
    this.enabled = true,
    this.selected = false,
    this.onTap,
    this.onRemove,
    this.semanticLabel,
    this.removeSemanticLabel = '제거',
  })  : assert(
          label != null || child != null,
          'SeedTagGroupItem requires a label or child.',
        ),
        assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        ),
        assert(
            flexShrink >= 0, 'flexShrink must be greater than or equal to 0.');

  final String? label;
  final Widget? child;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final SeedTagGroupSize? size;
  final SeedTagGroupWeight? weight;
  final SeedTagGroupTone? tone;
  final double flexShrink;
  final bool enabled;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final String? semanticLabel;
  final String removeSemanticLabel;

  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedTagGroupScope? scope = _SeedTagGroupScope.maybeOf(context);
    final SeedTagGroupSize resolvedSize =
        size ?? scope?.size ?? SeedTagGroupSize.t2;
    final SeedTagGroupWeight resolvedWeight =
        weight ?? scope?.weight ?? SeedTagGroupWeight.regular;
    final SeedTagGroupTone resolvedTone =
        tone ?? scope?.tone ?? SeedTagGroupTone.neutralSubtle;
    final bool truncate = scope?.truncate ?? false;
    final _SeedTagGroupMetrics metrics =
        _SeedTagGroupMetrics.resolve(resolvedSize);
    final Color toneColor = _toneColor(resolvedTone, colors);
    final Color contentColor = enabled ? toneColor : colors.fgDisabled;
    final TextStyle labelStyle = SeedTypography.fromScale(
      metrics.scale,
      weight: resolvedWeight == SeedTagGroupWeight.bold
          ? SeedTypography.bold
          : SeedTypography.regular,
    ).copyWith(color: contentColor);

    Widget buildIcon(Widget icon) {
      return SizedBox(
        width: metrics.iconSize,
        height: metrics.iconSize,
        child: IconTheme(
          data: IconThemeData(color: contentColor, size: metrics.iconSize),
          child: ClipRect(
            child: Center(child: ExcludeSemantics(child: icon)),
          ),
        ),
      );
    }

    Widget buildLabel() {
      if (label != null) {
        return Text(
          label!,
          style: labelStyle,
          maxLines: truncate ? 1 : null,
          softWrap: !truncate,
          overflow: truncate ? TextOverflow.ellipsis : TextOverflow.visible,
        );
      }
      return DefaultTextStyle(
        style: labelStyle,
        maxLines: truncate ? 1 : null,
        softWrap: !truncate,
        overflow: truncate ? TextOverflow.ellipsis : TextOverflow.visible,
        child: child!,
      );
    }

    Widget buildRemoveButton() {
      final Widget button = SeedPressSurface(
        onTap: enabled && onRemove != null ? onRemove : null,
        enabled: enabled && onRemove != null,
        backgroundColor: colors.bgTransparent,
        pressedBackgroundColor: colors.bgTransparentPressed,
        borderRadius: BorderRadius.circular(radii.r05),
        padding: EdgeInsets.zero,
        semanticLabel: removeSemanticLabel,
        isButton: true,
        child: SizedBox(
          width: metrics.iconSize,
          height: metrics.iconSize,
          child: IconTheme(
            data: IconThemeData(
              color: contentColor,
              size: metrics.iconSize,
            ),
            child: const Center(child: Icon(Icons.close)),
          ),
        ),
      );
      if (!enabled) {
        return ExcludeFocus(child: button);
      }
      return button;
    }

    final Widget body = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool bounded = constraints.hasBoundedWidth;
        final Widget labelWidget = buildLabel();
        final Widget labelContent = bounded
            ? Flexible(fit: FlexFit.loose, child: labelWidget)
            : labelWidget;
        final Radius radius = Radius.circular(radii.r05);
        final Widget content = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (prefixIcon != null) buildIcon(prefixIcon!),
            if (prefixIcon != null) const SizedBox(width: _gap),
            labelContent,
            if (suffixIcon != null) ...<Widget>[
              const SizedBox(width: _gap),
              buildIcon(suffixIcon!),
            ],
            if (onRemove != null) ...<Widget>[
              const SizedBox(width: _gap),
              buildRemoveButton(),
            ],
          ],
        );

        if (onTap != null) {
          final Widget pressable = SeedPressSurface(
            onTap: enabled ? onTap : null,
            enabled: enabled,
            backgroundColor:
                selected ? colors.bgTransparentSelected : colors.bgTransparent,
            pressedBackgroundColor: selected
                ? colors.bgTransparentSelectedPressed
                : colors.bgTransparentPressed,
            borderRadius: BorderRadius.circular(radii.r05),
            padding: EdgeInsets.zero,
            semanticLabel: semanticLabel,
            isButton: true,
            child: content,
          );
          return Semantics(
            container: true,
            selected: selected,
            enabled: enabled,
            child: enabled ? pressable : ExcludeFocus(child: pressable),
          );
        }

        Widget plain = content;
        if (selected) {
          plain = DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgTransparentSelected,
              borderRadius: BorderRadius.only(
                topLeft: radius,
                topRight: radius,
                bottomLeft: radius,
                bottomRight: radius,
              ),
            ),
            child: content,
          );
        }
        return Semantics(
          container: true,
          selected: selected,
          enabled: enabled,
          label: semanticLabel,
          child: plain,
        );
      },
    );

    return body;
  }

  static Color _toneColor(SeedTagGroupTone tone, SeedColors colors) {
    switch (tone) {
      case SeedTagGroupTone.neutralSubtle:
        return colors.fgNeutralSubtle;
      case SeedTagGroupTone.neutral:
        return colors.fgNeutral;
      case SeedTagGroupTone.brand:
        return colors.fgBrand;
    }
  }
}
