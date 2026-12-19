import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';

enum SeedDividerOrientation { horizontal, vertical }

enum SeedDividerTone { neutralMuted, neutralSubtle }

class SeedDivider extends StatelessWidget {
  const SeedDivider({
    super.key,
    this.orientation = SeedDividerOrientation.horizontal,
    this.tone = SeedDividerTone.neutralMuted,
    this.color,
    this.thickness = 1,
    this.inset = false,
    this.decorative = false,
    this.semanticLabel,
  }) : assert(thickness >= 0);

  final SeedDividerOrientation orientation;
  final SeedDividerTone tone;
  final Color? color;
  final double thickness;
  final bool inset;
  final bool decorative;
  final String? semanticLabel;

  static const double insetSpacing = 16;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final Color resolvedColor = color ??
        (tone == SeedDividerTone.neutralMuted
            ? colors.strokeNeutralMuted
            : colors.strokeNeutralSubtle);
    final bool horizontal = orientation == SeedDividerOrientation.horizontal;
    final EdgeInsetsGeometry? margin = inset
        ? (horizontal
            ? const EdgeInsets.symmetric(horizontal: insetSpacing)
            : const EdgeInsets.symmetric(vertical: insetSpacing))
        : null;

    Widget divider = Container(
      width: horizontal ? null : thickness,
      height: horizontal ? thickness : null,
      margin: margin,
      decoration: BoxDecoration(color: resolvedColor),
    );

    if (decorative) {
      return ExcludeSemantics(child: divider);
    }

    divider = Semantics(
      container: true,
      label: semanticLabel,
      child: divider,
    );
    return divider;
  }
}
