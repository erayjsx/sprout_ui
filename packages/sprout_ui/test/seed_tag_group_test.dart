import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  double? width,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        return Scaffold(
          body: Center(
            child: width == null ? child : SizedBox(width: width, child: child),
          ),
        );
      },
    ),
  );
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder finder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(finder).data;
}

void main() {
  group('SeedTagGroup source layout and variants', () {
    testWidgets('defaults use t2 regular neutralSubtle and separator style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(label: '500m'),
              SeedTagGroupItem(label: '서초4동'),
              SeedTagGroupItem(label: '3분 전'),
            ],
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.byType(SeedPressSurface), findsNothing);
      final Text label = tester.widget<Text>(find.text('500m'));
      expect(label.style?.fontSize, 12);
      expect(label.style?.height, closeTo(16 / 12, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w400);
      expect(label.style?.color, colors.fgNeutralSubtle);
      expect(label.maxLines, isNull);
      expect(label.softWrap, isTrue);
      expect(label.overflow, TextOverflow.visible);
      expect(find.text(' · '), findsNWidgets(2));
      final Text separator = tester.widget<Text>(find.text(' · ').first);
      expect(separator.style?.fontSize, 12);
      expect(separator.style?.height, closeTo(16 / 12, 0.000001));
      expect(separator.style?.fontWeight, FontWeight.w400);
      expect(separator.style?.color, colors.palette.gray600);
      expect(separator.softWrap, isFalse);
      final ExcludeSemantics excluded = tester.widget<ExcludeSemantics>(
        find
            .ancestor(
              of: find.text(' · ').first,
              matching: find.byType(ExcludeSemantics),
            )
            .first,
      );
      expect(excluded.excluding, isTrue);
      expect(find.byType(Wrap), findsOneWidget);
    });

    testWidgets('renders every size with source typography and icon sizes',
        (WidgetTester tester) async {
      const Map<SeedTagGroupSize, (double, double, double)> expected =
          <SeedTagGroupSize, (double, double, double)>{
        SeedTagGroupSize.t2: (12, 16, 12),
        SeedTagGroupSize.t3: (13, 18, 13),
        SeedTagGroupSize.t4: (14, 19, 14),
      };
      for (final SeedTagGroupSize size in SeedTagGroupSize.values) {
        await tester.pumpWidget(
          _host(
            SeedTagGroup(
              key: ValueKey<String>(size.name),
              size: size,
              children: const <Widget>[
                SeedTagGroupItem(
                  label: 'Label',
                  prefixIcon: Icon(Icons.place),
                  suffixIcon: Icon(Icons.star),
                ),
                SeedTagGroupItem(label: 'Other'),
              ],
            ),
          ),
        );
        final (double fontSize, double lineHeight, double iconSize) =
            expected[size]!;
        final Text label = tester.widget<Text>(find.text('Label'));
        expect(label.style?.fontSize, fontSize, reason: size.name);
        expect(label.style?.height, closeTo(lineHeight / fontSize, 0.000001),
            reason: size.name);
        final Text separator = tester.widget<Text>(find.text(' · '));
        expect(separator.style?.fontSize, fontSize, reason: size.name);
        expect(
            separator.style?.height, closeTo(lineHeight / fontSize, 0.000001),
            reason: size.name);
        expect(
            tester.getSize(find.byIcon(Icons.place)), Size(iconSize, iconSize),
            reason: size.name);
        expect(
            tester.getSize(find.byIcon(Icons.star)), Size(iconSize, iconSize),
            reason: size.name);
      }
    });

    testWidgets('renders every tone and weight with source colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      for (final SeedTagGroupTone tone in SeedTagGroupTone.values) {
        for (final SeedTagGroupWeight weight in SeedTagGroupWeight.values) {
          await tester.pumpWidget(
            _host(
              SeedTagGroup(
                key: ValueKey<String>('${tone.name}-${weight.name}'),
                tone: tone,
                weight: weight,
                children: const <Widget>[
                  SeedTagGroupItem(
                    label: 'Tag',
                    prefixIcon: Icon(Icons.check),
                    suffixIcon: Icon(Icons.close),
                  ),
                ],
              ),
            ),
          );
          final Color expectedColor;
          switch (tone) {
            case SeedTagGroupTone.neutralSubtle:
              expectedColor = colors.fgNeutralSubtle;
            case SeedTagGroupTone.neutral:
              expectedColor = colors.fgNeutral;
            case SeedTagGroupTone.brand:
              expectedColor = colors.fgBrand;
          }
          final Text label = tester.widget<Text>(find.text('Tag'));
          expect(label.style?.color, expectedColor,
              reason: '${tone.name}-${weight.name}');
          expect(
            label.style?.fontWeight,
            weight == SeedTagGroupWeight.bold
                ? FontWeight.w700
                : FontWeight.w400,
            reason: '${tone.name}-${weight.name}',
          );
          expect(_iconThemeOf(tester, Icons.check).color, expectedColor);
          expect(_iconThemeOf(tester, Icons.close).color, expectedColor);
        }
      }
    });

    testWidgets('root defaults propagate and item props override them',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            size: SeedTagGroupSize.t3,
            weight: SeedTagGroupWeight.bold,
            tone: SeedTagGroupTone.neutral,
            children: <Widget>[
              SeedTagGroupItem(label: 'Root'),
              SeedTagGroupItem(
                label: 'Override',
                size: SeedTagGroupSize.t4,
                weight: SeedTagGroupWeight.regular,
                tone: SeedTagGroupTone.brand,
              ),
            ],
          ),
        ),
      );
      final Text rootLabel = tester.widget<Text>(find.text('Root'));
      expect(rootLabel.style?.fontSize, 13);
      expect(rootLabel.style?.fontWeight, FontWeight.w700);
      expect(rootLabel.style?.color, SeedColors.light.fgNeutral);
      final Text overrideLabel = tester.widget<Text>(find.text('Override'));
      expect(overrideLabel.style?.fontSize, 14);
      expect(overrideLabel.style?.height, closeTo(19 / 14, 0.000001));
      expect(overrideLabel.style?.fontWeight, FontWeight.w400);
      expect(overrideLabel.style?.color, SeedColors.light.fgBrand);
      final Text separator = tester.widget<Text>(find.text(' · '));
      expect(separator.style?.fontSize, 13);
    });

    testWidgets('clips oversized explicit icons to source slot sizes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Label',
                prefixIcon: Icon(Icons.place, size: 24),
                suffixIcon: Icon(Icons.star, size: 24),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byIcon(Icons.place)), const Size(12, 12));
      expect(tester.getSize(find.byIcon(Icons.star)), const Size(12, 12));
      for (final IconData icon in <IconData>[Icons.place, Icons.star]) {
        final Finder clip = find
            .ancestor(of: find.byIcon(icon), matching: find.byType(ClipRect))
            .first;
        expect(tester.getSize(clip), const Size(12, 12));
      }
      expect(
        tester.getTopLeft(find.text('Label')).dx -
            tester.getTopRight(find.byIcon(Icons.place)).dx,
        closeTo(2, 0.001),
      );
      expect(
        tester.getTopLeft(find.byIcon(Icons.star)).dx -
            tester.getTopRight(find.text('Label')).dx,
        closeTo(2, 0.001),
      );
    });

    testWidgets('icons apply tone color and x0_5 spacing around label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            tone: SeedTagGroupTone.brand,
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Location',
                prefixIcon: Icon(Icons.place),
                suffixIcon: Icon(Icons.campaign),
              ),
              SeedTagGroupItem(label: 'Plain'),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byIcon(Icons.place)), const Size(12, 12));
      expect(tester.getSize(find.byIcon(Icons.campaign)), const Size(12, 12));
      expect(_iconThemeOf(tester, Icons.place).color, SeedColors.light.fgBrand);
      expect(
          _iconThemeOf(tester, Icons.campaign).color, SeedColors.light.fgBrand);
      final Offset labelLeft = tester.getTopLeft(find.text('Location'));
      final Offset prefixRight = tester.getTopRight(find.byIcon(Icons.place));
      final Offset labelRight = tester.getTopRight(find.text('Location'));
      final Offset suffixLeft = tester.getTopLeft(find.byIcon(Icons.campaign));
      expect(labelLeft.dx - prefixRight.dx, closeTo(2, 0.001));
      expect(suffixLeft.dx - labelRight.dx, closeTo(2, 0.001));
      expect(
        find.ancestor(
          of: find.text('Plain'),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });

    testWidgets('supports custom separators and hides them from semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            separator: ' | ',
            size: SeedTagGroupSize.t4,
            children: <Widget>[
              SeedTagGroupItem(label: '가'),
              SeedTagGroupItem(label: '나'),
              SeedTagGroupItem(label: '다'),
            ],
          ),
        ),
      );
      expect(find.text(' | '), findsNWidgets(2));
      final Text separator = tester.widget<Text>(find.text(' | ').first);
      expect(separator.style?.fontSize, 14);
      expect(separator.style?.height, closeTo(19 / 14, 0.000001));
      expect(separator.style?.color, SeedColors.light.palette.gray600);
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            separator: '',
            children: <Widget>[
              SeedTagGroupItem(label: 'A'),
              SeedTagGroupItem(label: 'B'),
            ],
          ),
        ),
      );
      expect(find.text(''), findsOneWidget);
    });

    testWidgets('wrap mode keeps labels wrapping at character boundaries',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(label: '부산광역시 해운대구'),
              SeedTagGroupItem(label: '3분 전'),
            ],
          ),
          width: 90,
        ),
      );
      final Text longLabel = tester.widget<Text>(find.text('부산광역시 해운대구'));
      expect(longLabel.maxLines, isNull);
      expect(longLabel.softWrap, isTrue);
      expect(tester.getSize(find.text('부산광역시 해운대구')).height, greaterThan(16));
      expect(tester.takeException(), isNull);
    });

    testWidgets('truncate mode uses single line ellipsis and flexShrink ratios',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            truncate: true,
            children: <Widget>[
              SeedTagGroupItem(label: 'First long location name'),
              SeedTagGroupItem(label: 'Fixed', flexShrink: 0),
              SeedTagGroupItem(
                label: 'Second long location name',
                flexShrink: 100,
              ),
            ],
          ),
          width: 180,
        ),
      );
      expect(find.byType(Wrap), findsNothing);
      final Text firstLabel =
          tester.widget<Text>(find.text('First long location name'));
      expect(firstLabel.maxLines, 1);
      expect(firstLabel.softWrap, isFalse);
      expect(firstLabel.overflow, TextOverflow.ellipsis);
      final Finder firstItem = find.byType(SeedTagGroupItem).at(0);
      final Finder fixedItem = find.byType(SeedTagGroupItem).at(1);
      final Finder bigItem = find.byType(SeedTagGroupItem).at(2);
      final Flexible firstFlexible = tester.widget<Flexible>(
        find.ancestor(of: firstItem, matching: find.byType(Flexible)).first,
      );
      expect(firstFlexible.flex, 100);
      expect(
        find.ancestor(of: fixedItem, matching: find.byType(Flexible)),
        findsNothing,
      );
      final Flexible bigFlexible = tester.widget<Flexible>(
        find.ancestor(of: bigItem, matching: find.byType(Flexible)).first,
      );
      expect(bigFlexible.flex, 10000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('truncate mode falls back to non-flex children when unbounded',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SeedTagGroup(
              truncate: true,
              children: <Widget>[
                SeedTagGroupItem(label: 'A'),
                SeedTagGroupItem(label: 'B'),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(Row), findsWidgets);
      expect(
        find.ancestor(
          of: find.byType(SeedTagGroupItem).first,
          matching: find.byType(Flexible),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark theme uses dark tokens for tags and separators',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            tone: SeedTagGroupTone.brand,
            children: <Widget>[
              SeedTagGroupItem(label: 'Dark tag'),
              SeedTagGroupItem(
                label: 'Subtle',
                tone: SeedTagGroupTone.neutralSubtle,
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(tester.widget<Text>(find.text('Dark tag')).style?.color,
          SeedColors.dark.fgBrand);
      expect(tester.widget<Text>(find.text('Subtle')).style?.color,
          SeedColors.dark.fgNeutralSubtle);
      expect(tester.widget<Text>(find.text(' · ')).style?.color,
          SeedColors.dark.palette.gray600);
    });
  });

  group('SeedTagGroup interaction, semantics and validation', () {
    testWidgets('rejects invalid item slot and flex combinations',
        (WidgetTester tester) async {
      expect(
        () => SeedTagGroupItem(),
        throwsAssertionError,
      );
      expect(
        () => SeedTagGroupItem(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
      expect(
        () => SeedTagGroupItem(label: 'A', flexShrink: -1),
        throwsAssertionError,
      );
    });

    testWidgets('supports custom child and default text style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            tone: SeedTagGroupTone.neutral,
            weight: SeedTagGroupWeight.bold,
            children: <Widget>[
              SeedTagGroupItem(child: Text('Custom')),
            ],
          ),
        ),
      );
      expect(find.text('Custom'), findsOneWidget);
      final DefaultTextStyle defaultStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(defaultStyle.style.fontSize, 12);
      expect(defaultStyle.style.fontWeight, FontWeight.w700);
      expect(defaultStyle.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('onTap uses SeedPressSurface with source pressed colors',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Tap me',
                onTap: () => taps++,
              ),
              const SeedTagGroupItem(label: 'Static', selected: true),
            ],
          ),
        ),
      );
      final SeedPressSurface surface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(surface.onTap, isNotNull);
      expect(surface.enabled, isTrue);
      expect(surface.backgroundColor, SeedColors.light.bgTransparent);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgTransparentPressed);
      expect(surface.borderRadius, BorderRadius.circular(2));
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.isButton, isTrue);
      expect(surface.semanticLabel, isNull);
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(find.text('Tap me')));
      await tester.pump(const Duration(milliseconds: 110));
      final AnimatedContainer container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(SeedPressSurface),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (container.decoration! as BoxDecoration).color,
        SeedColors.light.bgTransparentPressed,
      );
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
      final Semantics selectedSemantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere(
              (Semantics semantics) => semantics.properties.selected == true);
      expect(selectedSemantics.properties.selected, isTrue);
    });

    testWidgets('selected interactive item uses selected background tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Selected',
                selected: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      final SeedPressSurface surface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(surface.backgroundColor, SeedColors.light.bgTransparentSelected);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgTransparentSelectedPressed);
      final Semantics semantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere(
              (Semantics semantics) => semantics.properties.selected == true);
      expect(semantics.properties.button, isNull);
      expect(semantics.container, isTrue);
    });

    testWidgets('disabled item blocks onTap and uses disabled colors',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedTagGroup(
            tone: SeedTagGroupTone.neutral,
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Disabled',
                enabled: false,
                prefixIcon: const Icon(Icons.place),
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      final SeedPressSurface surface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(tester.widget<Text>(find.text('Disabled')).style?.color,
          SeedColors.light.fgDisabled);
      expect(
          _iconThemeOf(tester, Icons.place).color, SeedColors.light.fgDisabled);
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      final Semantics semantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere(
              (Semantics semantics) => semantics.properties.enabled == false);
      expect(semantics.properties.enabled, isFalse);
    });

    testWidgets('onRemove renders accessible remove action with press feedback',
        (WidgetTester tester) async {
      int taps = 0;
      int removes = 0;
      await tester.pumpWidget(
        _host(
          SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Tag',
                onTap: () => taps++,
                onRemove: () => removes++,
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byType(SeedPressSurface), findsNWidgets(2));
      final SeedPressSurface removeSurface = tester
          .widgetList<SeedPressSurface>(find.byType(SeedPressSurface))
          .last;
      expect(removeSurface.semanticLabel, '제거');
      expect(removeSurface.isButton, isTrue);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(removes, 1);
      expect(taps, 0);
      await tester.tap(find.text('Tag'));
      await tester.pump();
      expect(taps, 1);
      expect(removes, 1);
      expect(
        tester.getTopLeft(find.byIcon(Icons.close)).dx -
            tester.getTopRight(find.text('Tag')).dx,
        closeTo(2, 0.001),
      );
      await tester.pumpWidget(
        _host(
          SeedTagGroup(
            children: <Widget>[
              SeedTagGroupItem(
                label: 'Disabled remove',
                enabled: false,
                onTap: () => taps++,
                onRemove: () => removes++,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.close), warnIfMissed: false);
      await tester.pump();
      expect(removes, 1);
      expect(find.byType(ExcludeFocus), findsWidgets);
    });

    testWidgets('exposes semantic labels on root and items',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTagGroup(
            semanticLabel: 'Metadata',
            children: <Widget>[
              SeedTagGroupItem(label: 'One', semanticLabel: 'First tag'),
              SeedTagGroupItem(label: 'Two', selected: true),
            ],
          ),
        ),
      );
      final List<Semantics> semantics =
          tester.widgetList<Semantics>(find.byType(Semantics)).toList();
      expect(
        semantics.any((Semantics node) =>
            node.properties.label == 'Metadata' &&
            node.container == true &&
            node.explicitChildNodes == true),
        isTrue,
      );
      expect(
        semantics.any((Semantics node) =>
            node.properties.label == 'First tag' && node.container == true),
        isTrue,
      );
      expect(
        semantics.any((Semantics node) =>
            node.properties.selected == true && node.container == true),
        isTrue,
      );
    });
  });
}
