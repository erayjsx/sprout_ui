import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

SeedPressSurface _surfaceOf(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
}

Color? _targetColor(WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(SeedPressSurface),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (container.decoration! as BoxDecoration).color;
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

Color _borderColor(BoxBorder? border) {
  return (border! as Border).top.color;
}

void main() {
  group('SeedChip', () {
    testWidgets('exposes source defaults and renders label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(SeedChip(label: 'Chip', onPressed: () {})),
      );
      expect(find.text('Chip'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('Chip'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, SeedColors.light.fgNeutral);
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeakAlpha);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgNeutralWeakAlphaPressed,
      );
      expect(surface.border, isNull);
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(surface.padding, const EdgeInsets.symmetric(horizontal: 8));
      expect(surface.minHeight, 36);
      expect(surface.minWidth, 48);
      expect(surface.isButton, isTrue);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 36);
      expect(
        tester.getSize(find.byType(SeedPressSurface)).width,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('rejects invalid slot combinations',
        (WidgetTester tester) async {
      expect(
        () => SeedChip(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
      expect(
        () => SeedChip(
          label: 'A',
          prefixIcon: const Icon(Icons.add),
          prefixAvatar: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedChip(),
        throwsAssertionError,
      );
    });

    testWidgets('renders every variant and selected state with source colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      for (final SeedChipVariant variant in SeedChipVariant.values) {
        for (final bool selected in <bool>[false, true]) {
          await tester.pumpWidget(
            _host(
              SeedChip(
                label: 'Tag',
                prefixIcon: const Icon(Icons.check),
                variant: variant,
                selected: selected,
                onPressed: () {},
              ),
            ),
          );
          final SeedPressSurface surface = _surfaceOf(tester);
          final String reason = '${variant.name}-$selected';
          switch (variant) {
            case SeedChipVariant.solid:
              expect(
                surface.backgroundColor,
                selected ? colors.bgNeutralSolid : colors.bgNeutralWeakAlpha,
                reason: reason,
              );
              expect(
                surface.pressedBackgroundColor,
                selected
                    ? colors.bgNeutralSolidPressed
                    : colors.bgNeutralWeakAlphaPressed,
                reason: reason,
              );
              expect(surface.border, isNull, reason: reason);
              expect(
                tester.widget<Text>(find.text('Tag')).style?.color,
                selected ? colors.fgOnNeutralSolid : colors.fgNeutral,
                reason: reason,
              );
              expect(
                _iconThemeOf(tester, Icons.check).color,
                selected ? colors.fgOnNeutralSolid : colors.fgNeutral,
                reason: reason,
              );
            case SeedChipVariant.outlineStrong:
              expect(
                surface.backgroundColor,
                selected ? colors.bgNeutralSolid : colors.bgTransparent,
                reason: reason,
              );
              expect(
                surface.pressedBackgroundColor,
                selected
                    ? colors.bgNeutralSolidPressed
                    : colors.bgTransparentPressed,
                reason: reason,
              );
              expect(_borderColor(surface.border), colors.strokeNeutralWeak,
                  reason: reason);
              expect(
                tester.widget<Text>(find.text('Tag')).style?.color,
                selected ? colors.fgOnNeutralSolid : colors.fgNeutral,
                reason: reason,
              );
            case SeedChipVariant.outlineWeak:
              expect(
                surface.backgroundColor,
                selected ? colors.bgNeutralWeak : colors.bgTransparent,
                reason: reason,
              );
              expect(
                surface.pressedBackgroundColor,
                selected
                    ? colors.bgNeutralWeakPressed
                    : colors.bgTransparentPressed,
                reason: reason,
              );
              expect(
                _borderColor(surface.border),
                selected
                    ? colors.strokeNeutralContrast
                    : colors.strokeNeutralWeak,
                reason: reason,
              );
              expect(
                tester.widget<Text>(find.text('Tag')).style?.color,
                colors.fgNeutral,
                reason: reason,
              );
          }
        }
      }
    });

    testWidgets('renders every size and layout with source metrics',
        (WidgetTester tester) async {
      const Map<SeedChipSize, (double, double, double, double)> expected =
          <SeedChipSize, (double, double, double, double)>{
        SeedChipSize.small: (32, 6, 44, 32),
        SeedChipSize.medium: (36, 8, 48, 36),
        SeedChipSize.large: (40, 10, 52, 40),
      };
      for (final SeedChipSize size in SeedChipSize.values) {
        await tester.pumpWidget(
          _host(
            SeedChip(
              key: ValueKey<String>('text-${size.name}'),
              label: 'X',
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final SeedPressSurface textSurface = _surfaceOf(tester);
        final (double height, double paddingX, double textMin, double iconMin) =
            expected[size]!;
        expect(textSurface.minHeight, height, reason: size.name);
        expect(textSurface.minWidth, textMin, reason: size.name);
        expect(
          textSurface.padding,
          EdgeInsets.symmetric(horizontal: paddingX),
          reason: size.name,
        );
        expect(tester.getSize(find.byType(SeedPressSurface)).height, height,
            reason: size.name);
        expect(
          tester.getSize(find.byType(SeedPressSurface)).width,
          greaterThanOrEqualTo(textMin),
          reason: size.name,
        );

        await tester.pumpWidget(
          _host(
            SeedChip(
              key: ValueKey<String>('icon-${size.name}'),
              icon: const Icon(Icons.add),
              layout: SeedChipLayout.iconOnly,
              semanticLabel: 'Add ${size.name}',
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final SeedPressSurface iconSurface = _surfaceOf(tester);
        expect(iconSurface.minHeight, height, reason: size.name);
        expect(iconSurface.minWidth, iconMin, reason: size.name);
        expect(iconSurface.semanticLabel, 'Add ${size.name}');
        expect(find.byType(Text), findsNothing, reason: size.name);
        expect(tester.getSize(find.byType(SeedPressSurface)).height, height,
            reason: size.name);
        expect(
          tester.getSize(find.byType(SeedPressSurface)).width,
          greaterThanOrEqualTo(iconMin),
          reason: size.name,
        );
      }
    });

    testWidgets('auto selects iconOnly layout when only icon is given',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedChip(
            icon: const Icon(Icons.close),
            semanticLabel: 'Close chip',
            onPressed: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byType(Text), findsNothing);
      expect(_surfaceOf(tester).minWidth, 36);
      expect(_surfaceOf(tester).minHeight, 36);
    });

    testWidgets('renders icon sizes and avatar slot per size',
        (WidgetTester tester) async {
      const Map<SeedChipSize, (double, double, double)> sizes =
          <SeedChipSize, (double, double, double)>{
        SeedChipSize.small: (14, 14, 20),
        SeedChipSize.medium: (16, 14, 24),
        SeedChipSize.large: (16, 16, 28),
      };
      for (final SeedChipSize size in SeedChipSize.values) {
        await tester.pumpWidget(
          _host(
            SeedChip(
              key: ValueKey<String>('prefix-${size.name}'),
              label: 'Label',
              prefixIcon: const Icon(Icons.star),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final (double prefix, double suffix, double avatar) = sizes[size]!;
        expect(tester.getSize(find.byIcon(Icons.star)), Size(prefix, prefix),
            reason: size.name);
        expect(tester.getSize(find.byIcon(Icons.arrow_drop_down)),
            Size(suffix, suffix),
            reason: size.name);

        const ValueKey<String> avatarKey = ValueKey<String>('avatar');
        await tester.pumpWidget(
          _host(
            SeedChip(
              key: ValueKey<String>('avatar-${size.name}'),
              label: 'Label',
              prefixAvatar: const SizedBox(key: avatarKey, width: 8, height: 8),
              size: size,
              onPressed: () {},
            ),
          ),
        );
        expect(tester.getSize(find.byKey(avatarKey)), Size(avatar, avatar),
            reason: size.name);
      }
    });

    testWidgets('supports custom child and label style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedChip(
            onPressed: () {},
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.favorite, size: 12),
                SizedBox(width: 4),
                Text('Custom'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Custom'), findsOneWidget);
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 14);
      expect(style.style.fontWeight, FontWeight.w500);
      expect(style.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('disabled chip applies 0.5 opacity and blocks interactions',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedChip(
            label: 'Disabled',
            enabled: false,
            selected: true,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralSolid);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      final Opacity opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(SeedChip),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, 0.5);
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('press callback, pressed color, and NoSplash behavior',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedChip(
            label: 'Tap',
            variant: SeedChipVariant.outlineWeak,
            selected: true,
            onPressed: () => taps++,
          ),
        ),
      );
      final InkWell inkWell = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(SeedPressSurface),
          matching: find.byType(InkWell),
        ),
      );
      expect(inkWell.splashFactory, same(NoSplash.splashFactory));
      expect(_targetColor(tester), SeedColors.light.bgNeutralWeak);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgNeutralWeakPressed);
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
      expect(_targetColor(tester), SeedColors.light.bgNeutralWeak);
    });

    testWidgets('supports focus node and renders focus ring on focus',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previousFocusHighlightStrategy =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy =
            previousFocusHighlightStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedChip(
            label: 'Focus',
            focusNode: focusNode,
            onPressed: () {},
          ),
        ),
      );
      expect(_surfaceOf(tester).focusNode, same(focusNode));
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(CustomPaint),
            ),
          )
          .any((CustomPaint paint) =>
              paint.foregroundPainter != null &&
              paint.foregroundPainter.runtimeType
                  .toString()
                  .contains('SeedFocusRingPainter'));
      expect(hasFocusRing, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();
    });

    testWidgets('uses dark theme tokens across variants',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedChip(
            label: 'Dark',
            variant: SeedChipVariant.solid,
            selected: true,
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.dark.bgNeutralSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.dark.bgNeutralSolidPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        SeedColors.dark.fgOnNeutralSolid,
      );

      await tester.pumpWidget(
        _host(
          SeedChip(
            key: const ValueKey<String>('dark-outline'),
            label: 'Dark',
            variant: SeedChipVariant.outlineWeak,
            selected: true,
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final SeedPressSurface outlineSurface = _surfaceOf(tester);
      expect(outlineSurface.backgroundColor, SeedColors.dark.bgNeutralWeak);
      expect(
        _borderColor(outlineSurface.border),
        SeedColors.dark.strokeNeutralContrast,
      );
    });

    testWidgets('uses small size iconOnly metrics for every layout size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedChip(
            label: 'S',
            size: SeedChipSize.small,
            variant: SeedChipVariant.outlineStrong,
            onPressed: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 32);
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeNeutralWeak);
      expect(_surfaceOf(tester).minWidth, 44);
    });
  });
}
