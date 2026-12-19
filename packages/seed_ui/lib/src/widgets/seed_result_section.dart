import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_typography.dart';
import 'seed_button.dart';

enum SeedResultSectionSize { large, medium }

const double _dimensionX2 = 8;
const double _dimensionX3 = 12;
const double _dimensionX4 = 16;
const double _dimensionX5 = 20;
const double _dimensionX6 = 24;
const double _dimensionX7 = 28;
const double _dimensionX12 = 48;

void _resultSectionNoop() {}

class SeedResultSection extends StatelessWidget {
  const SeedResultSection({
    super.key,
    this.size = SeedResultSectionSize.large,
    this.asset,
    this.title,
    this.description,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.primaryActionEnabled = true,
    this.primaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.secondaryActionEnabled = true,
    this.secondaryAction,
    this.semanticLabel,
  })  : assert(
          primaryAction == null || primaryActionLabel == null,
          'Provide either primaryAction or primaryActionLabel, not both.',
        ),
        assert(
          secondaryAction == null || secondaryActionLabel == null,
          'Provide either secondaryAction or secondaryActionLabel, not both.',
        ),
        assert(
          primaryActionLabel != null || onPrimaryAction == null,
          'onPrimaryAction requires primaryActionLabel.',
        ),
        assert(
          secondaryActionLabel != null || onSecondaryAction == null,
          'onSecondaryAction requires secondaryActionLabel.',
        );

  final SeedResultSectionSize size;
  final Widget? asset;
  final String? title;
  final String? description;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final bool primaryActionEnabled;
  final Widget? primaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool secondaryActionEnabled;
  final Widget? secondaryAction;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final bool large = size == SeedResultSectionSize.large;
    final TextStyle titleStyle = SeedTypography.fromScale(
      large ? 8 : 5,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgNeutral);
    final TextStyle descriptionStyle = SeedTypography.fromScale(
      large ? 5 : 4,
      weight: SeedTypography.regular,
    ).copyWith(color: colors.fgNeutralMuted);
    final double textGap = large ? _dimensionX3 : _dimensionX2;
    final double textBottomPadding = large ? _dimensionX7 : _dimensionX6;

    final Widget? resolvedPrimary = primaryAction ??
        (primaryActionLabel == null
            ? null
            : SeedButton(
                label: primaryActionLabel,
                onPressed: primaryActionEnabled
                    ? (onPrimaryAction ?? _resultSectionNoop)
                    : null,
                variant: SeedButtonVariant.neutralWeak,
                size: SeedButtonSize.medium,
              ));
    final Widget? resolvedSecondary = secondaryAction ??
        (secondaryActionLabel == null
            ? null
            : SeedButton(
                label: secondaryActionLabel,
                onPressed: secondaryActionEnabled
                    ? (onSecondaryAction ?? _resultSectionNoop)
                    : null,
                variant: SeedButtonVariant.ghost,
                size: SeedButtonSize.small,
                fontWeight: SeedTypography.bold,
              ));

    final bool hasText = title != null || description != null;
    final Widget? textSection = hasText
        ? Padding(
            padding: EdgeInsets.only(bottom: textBottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (title != null)
                  Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                  ),
                if (title != null && description != null)
                  SizedBox(height: textGap),
                if (description != null)
                  Text(
                    description!,
                    textAlign: TextAlign.center,
                    style: descriptionStyle,
                  ),
              ],
            ),
          )
        : null;

    final bool hasActions =
        resolvedPrimary != null || resolvedSecondary != null;
    final Widget? actions = hasActions
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (resolvedPrimary != null) resolvedPrimary,
              if (resolvedPrimary != null && resolvedSecondary != null)
                const SizedBox(height: _dimensionX5),
              if (resolvedSecondary != null) resolvedSecondary,
            ],
          )
        : null;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (asset != null) asset!,
            if (textSection != null) textSection,
            if (actions != null) actions,
          ],
        );
        Widget root = Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _dimensionX12,
            vertical: _dimensionX4,
          ),
          child: content,
        );
        if (constraints.hasBoundedWidth) {
          root = SizedBox(width: constraints.maxWidth, child: root);
        }
        if (constraints.hasBoundedHeight) {
          root = SizedBox(height: constraints.maxHeight, child: root);
        }
        if (semanticLabel != null) {
          root = Semantics(
            container: true,
            explicitChildNodes: true,
            label: semanticLabel,
            child: root,
          );
        }
        return root;
      },
    );
  }
}
