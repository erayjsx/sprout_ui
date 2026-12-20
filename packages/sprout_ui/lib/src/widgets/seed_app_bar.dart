import 'dart:math' as math;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_press_surface.dart';

enum SeedAppBarTheme { cupertino, android }

enum SeedAppBarTone { layer, transparent }

const double _rootHeight = 56;
const double _rootPaddingX = 6;
const double _titleMinGap = 8;
const double _mainPaddingLeft = 6;
const double _iconButtonSize = 44;
const double _iconSize = 24;
const double _textButtonHeight = 44;
const double _textButtonPaddingX = 10;
const double _textButtonCupertinoMaxWidth = 96;
const double _gradientBleedBottom = 20;
const double _textScaleMax = 1.2;
const double _textScaleMin = 1;
const Color _gradientTopColor = Color(0x59000000);
const Color _gradientBottomColor = Color(0x00000000);
const String _defaultBackSemanticLabel = '뒤로';
const String _defaultCloseSemanticLabel = '닫기';

enum _SeedAppBarSlot { left, title, right }

class SeedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SeedAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.theme,
    this.tone = SeedAppBarTone.layer,
    this.gradient = false,
    this.height = _rootHeight,
    this.backgroundColor,
    this.semanticLabel,
    this.systemOverlayStyle,
  })  : assert(title != null || subtitle == null,
            'SeedAppBar requires a title when subtitle is provided.'),
        assert(height > 0, 'SeedAppBar height must be greater than zero.');

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final SeedAppBarTheme? theme;
  final SeedAppBarTone tone;
  final bool gradient;
  final double height;
  final Color? backgroundColor;
  final String? semanticLabel;
  final SystemUiOverlayStyle? systemOverlayStyle;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final ThemeData themeData = Theme.of(context);
    final SeedColors colors = SeedColors.of(context);
    final SeedAppBarTheme resolvedTheme = theme ??
        (themeData.platform == TargetPlatform.android
            ? SeedAppBarTheme.android
            : SeedAppBarTheme.cupertino);
    final bool centered = resolvedTheme == SeedAppBarTheme.cupertino;
    final bool transparent = tone == SeedAppBarTone.transparent;
    final bool showGradient = transparent && gradient;
    final Color resolvedBackground = backgroundColor ??
        (transparent ? colors.bgTransparent : colors.bgLayerFloating);
    final Color titleColor =
        transparent ? colors.palette.staticWhite : colors.fgNeutral;
    final Color subtitleColor =
        transparent ? colors.palette.staticWhite : colors.fgNeutralMuted;
    final double topInset = media.padding.top;
    final double totalHeight = height + topInset;

    final Widget? titleContent = _buildTitle(
      context,
      centered: centered,
      titleColor: titleColor,
      subtitleColor: subtitleColor,
    );
    final Widget? leftWidget = leading == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(fit: FlexFit.loose, child: leading!),
            ],
          );
    final Widget? rightWidget = actions.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final Widget action in actions)
                Flexible(fit: FlexFit.loose, child: action),
            ],
          );

    final Widget content = SizedBox(
      height: height,
      child: CustomMultiChildLayout(
        delegate: _SeedAppBarLayoutDelegate(
          centered: centered,
          titleMinGap: _titleMinGap,
          mainPaddingLeft: _mainPaddingLeft,
        ),
        children: <Widget>[
          if (leftWidget != null)
            LayoutId(
              id: _SeedAppBarSlot.left,
              child: leftWidget,
            ),
          if (titleContent != null)
            LayoutId(
              id: _SeedAppBarSlot.title,
              child: titleContent,
            ),
          if (rightWidget != null)
            LayoutId(
              id: _SeedAppBarSlot.right,
              child: rightWidget,
            ),
        ],
      ),
    );

    final List<Widget> stackChildren = <Widget>[
      if (showGradient)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: totalHeight + _gradientBleedBottom,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    _gradientTopColor,
                    _gradientBottomColor,
                  ],
                ),
              ),
            ),
          ),
        )
      else if (!transparent || backgroundColor != null)
        Positioned.fill(
          child: ColoredBox(color: resolvedBackground),
        ),
      Padding(
        padding: EdgeInsets.only(
          top: topInset,
          left: media.padding.left + _rootPaddingX,
          right: media.padding.right + _rootPaddingX,
        ),
        child: _SeedAppBarScope(
          theme: resolvedTheme,
          tone: tone,
          child: content,
        ),
      ),
    ];

    final SystemUiOverlayStyle resolvedOverlayStyle = systemOverlayStyle ??
        (transparent
            ? SystemUiOverlayStyle.light
            : ThemeData.estimateBrightnessForColor(resolvedBackground) ==
                    Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: resolvedOverlayStyle,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: semanticLabel,
          child: SizedBox(
            height: totalHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: stackChildren,
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildTitle(
    BuildContext context, {
    required bool centered,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    if (title == null && subtitle == null) {
      return null;
    }
    final bool hasSubtitle = subtitle != null;
    final TextStyle titleStyle = SeedTypography.fromScale(
      hasSubtitle ? 5 : 6,
      weight: SeedTypography.bold,
    ).copyWith(color: titleColor);
    final TextStyle subtitleStyle =
        SeedTypography.fromScale(2).copyWith(color: subtitleColor);
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.start;
    final List<Widget> children = <Widget>[];
    if (title != null) {
      children.add(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: _textScaleMin,
          maxScaleFactor: _textScaleMax,
          child: Text(
            title!,
            style: titleStyle,
            textAlign: textAlign,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }
    if (subtitle != null) {
      children.add(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: _textScaleMin,
          maxScaleFactor: _textScaleMax,
          child: Text(
            subtitle!,
            style: subtitleStyle,
            textAlign: textAlign,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }
    return Semantics(
      header: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class SeedAppBarIconButton extends StatelessWidget {
  const SeedAppBarIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedAppBarScope? scope = _SeedAppBarScope.maybeOf(context);
    final SeedAppBarTone tone = scope?.tone ?? SeedAppBarTone.layer;
    final bool interactive = enabled && onPressed != null;
    final Color enabledColor = tone == SeedAppBarTone.transparent
        ? colors.palette.staticWhite
        : colors.fgNeutral;
    final Color iconColor = interactive ? enabledColor : colors.fgDisabled;

    return SeedPressSurface(
      onTap: interactive ? onPressed : null,
      enabled: interactive,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: BorderRadius.circular(radii.r2),
      padding: EdgeInsets.zero,
      semanticLabel: semanticLabel,
      isButton: true,
      focusRingInside: true,
      focusNode: focusNode,
      autofocus: autofocus,
      child: SizedBox(
        width: _iconButtonSize,
        height: _iconButtonSize,
        child: Center(
          child: SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(color: iconColor, size: _iconSize),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SeedAppBarTextButton extends StatelessWidget {
  const SeedAppBarTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final _SeedAppBarScope? scope = _SeedAppBarScope.maybeOf(context);
    final SeedAppBarTheme resolvedTheme =
        scope?.theme ?? SeedAppBarTheme.cupertino;
    final SeedAppBarTone tone = scope?.tone ?? SeedAppBarTone.layer;
    final bool interactive = enabled && onPressed != null;
    final Color enabledColor = tone == SeedAppBarTone.transparent
        ? colors.palette.staticWhite
        : colors.fgNeutral;
    final Color labelColor = interactive ? enabledColor : colors.fgDisabled;
    final TextStyle labelStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.medium,
    ).copyWith(color: labelColor);

    final Widget surface = SeedPressSurface(
      onTap: interactive ? onPressed : null,
      enabled: interactive,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparentPressed,
      borderRadius: BorderRadius.circular(radii.r2),
      padding: const EdgeInsets.symmetric(horizontal: _textButtonPaddingX),
      minHeight: _textButtonHeight,
      semanticLabel: semanticLabel,
      isButton: true,
      focusRingInside: true,
      focusNode: focusNode,
      autofocus: autofocus,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: _textScaleMin,
          maxScaleFactor: _textScaleMax,
          child: Text(
            label,
            style: labelStyle,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
    if (resolvedTheme == SeedAppBarTheme.cupertino) {
      return ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: _textButtonCupertinoMaxWidth),
        child: surface,
      );
    }
    return surface;
  }
}

class SeedAppBarBackButton extends StatelessWidget {
  const SeedAppBarBackButton({
    super.key,
    this.onPressed,
    this.enabled = true,
    this.icon = const Icon(Icons.chevron_left),
    this.semanticLabel = _defaultBackSemanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final Widget icon;
  final String semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return SeedAppBarIconButton(
      icon: icon,
      enabled: enabled,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: () {
        if (onPressed != null) {
          onPressed!();
        } else {
          Navigator.maybePop(context);
        }
      },
    );
  }
}

class SeedAppBarCloseButton extends StatelessWidget {
  const SeedAppBarCloseButton({
    super.key,
    this.onPressed,
    this.enabled = true,
    this.icon = const Icon(Icons.close),
    this.semanticLabel = _defaultCloseSemanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final Widget icon;
  final String semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return SeedAppBarIconButton(
      icon: icon,
      enabled: enabled,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: () {
        if (onPressed != null) {
          onPressed!();
        } else {
          Navigator.maybePop(context);
        }
      },
    );
  }
}

class _SeedAppBarScope extends InheritedWidget {
  const _SeedAppBarScope({
    required this.theme,
    required this.tone,
    required super.child,
  });

  final SeedAppBarTheme theme;
  final SeedAppBarTone tone;

  static _SeedAppBarScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SeedAppBarScope>();
  }

  @override
  bool updateShouldNotify(covariant _SeedAppBarScope oldWidget) {
    return oldWidget.theme != theme || oldWidget.tone != tone;
  }
}

class _SeedAppBarLayoutDelegate extends MultiChildLayoutDelegate {
  _SeedAppBarLayoutDelegate({
    required this.centered,
    required this.titleMinGap,
    required this.mainPaddingLeft,
  });

  final bool centered;
  final double titleMinGap;
  final double mainPaddingLeft;

  @override
  void performLayout(Size size) {
    Size leftSize = Size.zero;
    Size rightSize = Size.zero;
    if (hasChild(_SeedAppBarSlot.left)) {
      leftSize = layoutChild(
        _SeedAppBarSlot.left,
        BoxConstraints.loose(Size(size.width, size.height)),
      );
      positionChild(
        _SeedAppBarSlot.left,
        Offset(0, (size.height - leftSize.height) / 2),
      );
    }
    if (hasChild(_SeedAppBarSlot.right)) {
      final double maxRightWidth = math.max(0, size.width - leftSize.width);
      rightSize = layoutChild(
        _SeedAppBarSlot.right,
        BoxConstraints.loose(Size(maxRightWidth, size.height)),
      );
      positionChild(
        _SeedAppBarSlot.right,
        Offset(
          size.width - rightSize.width,
          (size.height - rightSize.height) / 2,
        ),
      );
    }
    if (!hasChild(_SeedAppBarSlot.title)) {
      return;
    }
    if (centered) {
      final double maxInset = math.max(leftSize.width, rightSize.width);
      final double maxTitleWidth =
          math.max(0, size.width - 2 * (maxInset + titleMinGap));
      final Size titleSize = layoutChild(
        _SeedAppBarSlot.title,
        BoxConstraints(
          maxWidth: maxTitleWidth,
          maxHeight: size.height,
        ),
      );
      positionChild(
        _SeedAppBarSlot.title,
        Offset(
          (size.width - titleSize.width) / 2,
          (size.height - titleSize.height) / 2,
        ),
      );
    } else {
      final double availableWidth = math.max(
        0,
        size.width - leftSize.width - rightSize.width - mainPaddingLeft,
      );
      final Size titleSize = layoutChild(
        _SeedAppBarSlot.title,
        BoxConstraints(
          maxWidth: availableWidth,
          maxHeight: size.height,
        ),
      );
      positionChild(
        _SeedAppBarSlot.title,
        Offset(
          leftSize.width + mainPaddingLeft,
          (size.height - titleSize.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(covariant _SeedAppBarLayoutDelegate oldDelegate) {
    return oldDelegate.centered != centered ||
        oldDelegate.titleMinGap != titleMinGap ||
        oldDelegate.mainPaddingLeft != mainPaddingLeft;
  }
}
