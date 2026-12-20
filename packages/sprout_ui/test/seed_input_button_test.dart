import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _surfaceKey =
    ValueKey<String>('seed_input_button_surface');
const ValueKey<String> _clearKey =
    ValueKey<String>('seed_input_button_clear_button');
const ValueKey<String> _strokeKey =
    ValueKey<String>('seed_input_button_invalid_stroke');

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 320, child: child),
      ),
    ),
  );
}

SeedPressSurface _rootSurface(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(find.byKey(_surfaceKey));
}

Color _rootTargetColor(WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byKey(_surfaceKey),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).color!;
}

Border _borderOf(BoxBorder? border) {
  return border! as Border;
}

void main() {
  group('SeedInputButton', () {
    testWidgets('renders source-backed large defaults and content styles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            value: 'Selected value',
            prefixIcon: Icon(Icons.search),
            prefix: 'Prefix',
            suffix: 'Suffix',
            suffixIcon: Icon(Icons.expand_more),
            semanticLabel: 'Choose value',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.text('Selected value'), findsOneWidget);
      expect(find.text('Prefix'), findsOneWidget);
      expect(find.text('Suffix'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      expect(find.byType(SeedPressSurface), findsOneWidget);

      final SeedPressSurface surface = _rootSurface(tester);
      expect(surface.backgroundColor, colors.bgTransparent);
      expect(surface.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(surface.borderRadius, BorderRadius.circular(12));
      expect(surface.minHeight, isNull);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.isButton, isTrue);
      expect(surface.semanticLabel, 'Choose value');
      expect(surface.enabled, isTrue);
      final Border border = _borderOf(surface.border);
      expect(border.top.color, colors.strokeNeutralWeak);
      expect(border.top.width, 1);
      expect(tester.getSize(find.byKey(_surfaceKey)), const Size(320, 52));

      final Text value = tester.widget<Text>(find.text('Selected value'));
      expect(value.style?.fontSize, 16);
      expect(value.style?.height, closeTo(22 / 16, 0.000001));
      expect(value.style?.fontWeight, SeedTypography.regular);
      expect(value.style?.color, colors.fgNeutral);
      expect(value.maxLines, 1);
      expect(value.overflow, TextOverflow.ellipsis);

      final Text prefix = tester.widget<Text>(find.text('Prefix'));
      expect(prefix.style?.fontSize, 16);
      expect(prefix.style?.color, colors.fgNeutralSubtle);
      final Text suffix = tester.widget<Text>(find.text('Suffix'));
      expect(suffix.style?.fontSize, 16);
      expect(suffix.style?.color, colors.fgNeutralSubtle);

      final Icon prefixIcon = tester.widget<Icon>(find.byIcon(Icons.search));
      expect(prefixIcon.color, isNull);
      final IconThemeData prefixTheme = tester
          .widget<IconTheme>(
            find
                .ancestor(
                  of: find.byIcon(Icons.search),
                  matching: find.byType(IconTheme),
                )
                .first,
          )
          .data;
      expect(prefixTheme.color, colors.fgNeutralMuted);
      expect(prefixTheme.size, 20);
      expect(tester.getSize(find.byIcon(Icons.search)), const Size(20, 20));

      final Rect rootRect = tester.getRect(find.byKey(_surfaceKey));
      expect(
        tester.getTopLeft(find.text('Prefix')).dx - rootRect.left,
        closeTo(16 + 20 + 10, 0.01),
      );
      expect(
        tester.getTopLeft(find.text('Selected value')).dx -
            tester.getTopRight(find.text('Prefix')).dx,
        closeTo(10, 0.01),
      );
    });

    testWidgets('renders placeholder color when value is absent',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            placeholder: 'Select value',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Text placeholder = tester.widget<Text>(find.text('Select value'));
      expect(placeholder.style?.fontSize, 16);
      expect(placeholder.style?.height, closeTo(22 / 16, 0.000001));
      expect(placeholder.style?.color, colors.fgPlaceholder);
      expect(_rootSurface(tester).semanticLabel, 'Select value');
    });

    testWidgets('renders medium size metrics and responsive breakpoint',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            value: 'Medium',
            placeholder: 'Placeholder',
            prefixIcon: Icon(Icons.search),
            size: SeedInputButtonSize.medium,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_surfaceKey)), const Size(320, 40));
      final SeedPressSurface mediumSurface = _rootSurface(tester);
      expect(mediumSurface.borderRadius, BorderRadius.circular(8));
      final Text value = tester.widget<Text>(find.text('Medium'));
      expect(value.style?.fontSize, 14);
      expect(value.style?.height, closeTo(19 / 14, 0.000001));
      expect(tester.getSize(find.byIcon(Icons.search)), const Size(16, 16));
      final Rect rootRect = tester.getRect(find.byKey(_surfaceKey));
      expect(
        tester.getTopLeft(find.byIcon(Icons.search)).dx - rootRect.left,
        closeTo(14, 0.01),
      );
      expect(
        tester.getTopLeft(find.text('Medium')).dx -
            tester.getTopRight(find.byIcon(Icons.search)).dx,
        closeTo(8, 0.01),
      );

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            value: 'Responsive',
            size: SeedInputButtonSize.responsive,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_surfaceKey)).height, 52);
      tester.view.physicalSize = const Size(1300, 800);
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            key: ValueKey<String>('responsive-wide'),
            value: 'Responsive',
            size: SeedInputButtonSize.responsive,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_surfaceKey)).height, 40);
      expect(
        tester.widget<Text>(find.text('Responsive')).style?.fontSize,
        14,
      );
      expect(_rootSurface(tester).borderRadius, BorderRadius.circular(8));
    });

    testWidgets('renders clear button and calls onClear without onPressed',
        (WidgetTester tester) async {
      int clearCount = 0;
      int pressCount = 0;
      await tester.pumpWidget(
        _host(
          SeedInputButton(
            value: 'Clear me',
            showClearButton: true,
            onClear: () => clearCount++,
            onPressed: () => pressCount++,
          ),
        ),
      );
      expect(find.byKey(_clearKey), findsOneWidget);
      final SeedPressSurface clearSurface =
          tester.widget<SeedPressSurface>(find.byKey(_clearKey));
      expect(clearSurface.semanticLabel, '\uC9C0\uC6B0\uAE30');
      expect(clearSurface.isButton, isTrue);
      expect(clearSurface.borderRadius, BorderRadius.circular(9999));
      expect(clearSurface.padding, EdgeInsets.zero);
      final Icon clearIcon = tester.widget<Icon>(find.byIcon(Icons.cancel));
      expect(clearIcon.size, 22);
      expect(clearIcon.color, SeedColors.light.fgNeutralSubtle);
      expect(tester.getSize(find.byIcon(Icons.cancel)), const Size(22, 22));

      await tester.tap(find.byKey(_clearKey));
      await tester.pump();
      expect(clearCount, 1);
      expect(pressCount, 0);

      await tester.tap(find.byKey(_surfaceKey));
      await tester.pump();
      expect(pressCount, 1);
      expect(clearCount, 1);

      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            key: ValueKey<String>('no-clear'),
            value: 'No clear',
            size: SeedInputButtonSize.medium,
            showClearButton: true,
          ),
        ),
      );
      expect(find.byKey(_clearKey), findsOneWidget);
      expect(
        tester.getSize(find.byIcon(Icons.cancel)),
        const Size(18, 18),
      );
      expect(
        tester.widget<SeedPressSurface>(find.byKey(_clearKey)).semanticLabel,
        '\uC9C0\uC6B0\uAE30',
      );
    });

    testWidgets(
        'hides clear button and blocks presses when disabled or readOnly',
        (WidgetTester tester) async {
      int presses = 0;
      int clearCount = 0;
      await tester.pumpWidget(
        _host(
          SeedInputButton(
            value: 'Disabled value',
            placeholder: 'Disabled placeholder',
            prefix: 'Pre',
            suffix: 'Suf',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: const Icon(Icons.expand_more),
            showClearButton: true,
            enabled: false,
            onPressed: () => presses++,
            onClear: () => clearCount++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface surface = _rootSurface(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, colors.bgDisabled);
      expect(surface.pressedBackgroundColor, colors.bgDisabled);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      expect(find.byKey(_clearKey), findsNothing);
      expect(
        tester.widget<Text>(find.text('Disabled value')).style?.color,
        colors.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Pre')).style?.color,
        colors.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Suf')).style?.color,
        colors.fgDisabled,
      );
      final IconThemeData iconTheme = tester
          .widget<IconTheme>(
            find
                .ancestor(
                  of: find.byIcon(Icons.search),
                  matching: find.byType(IconTheme),
                )
                .first,
          )
          .data;
      expect(iconTheme.color, colors.fgDisabled);
      await tester.tap(find.byKey(_surfaceKey), warnIfMissed: false);
      await tester.pump();
      expect(presses, 0);
      expect(clearCount, 0);

      await tester.pumpWidget(
        _host(
          SeedInputButton(
            key: const ValueKey<String>('readonly'),
            value: 'Read only value',
            placeholder: 'Read only placeholder',
            showClearButton: true,
            readOnly: true,
            onPressed: () => presses++,
            onClear: () => clearCount++,
          ),
        ),
      );
      final SeedPressSurface readOnlySurface = _rootSurface(tester);
      expect(readOnlySurface.enabled, isFalse);
      expect(readOnlySurface.onTap, isNull);
      expect(readOnlySurface.backgroundColor, colors.bgDisabled);
      expect(readOnlySurface.pressedBackgroundColor, colors.bgDisabled);
      expect(readOnlySurface.cursor, SystemMouseCursors.basic);
      expect(find.byKey(_clearKey), findsNothing);
      expect(
        tester.widget<Text>(find.text('Read only value')).style?.color,
        colors.fgNeutral,
      );
      await tester.tap(find.byKey(_surfaceKey), warnIfMissed: false);
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('applies readOnly placeholder and default affix colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            placeholder: 'Read only placeholder',
            prefix: 'Pre',
            prefixIcon: Icon(Icons.search),
            readOnly: true,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(
        tester.widget<Text>(find.text('Read only placeholder')).style?.color,
        colors.fgPlaceholder,
      );
      expect(
        tester.widget<Text>(find.text('Pre')).style?.color,
        colors.fgNeutralSubtle,
      );
      final IconThemeData iconTheme = tester
          .widget<IconTheme>(
            find
                .ancestor(
                  of: find.byIcon(Icons.search),
                  matching: find.byType(IconTheme),
                )
                .first,
          )
          .data;
      expect(iconTheme.color, colors.fgNeutralMuted);
    });

    testWidgets('animates critical invalid stroke over base border',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            value: 'Value',
            invalid: true,
          ),
        ),
      );
      final AnimatedContainer stroke =
          tester.widget<AnimatedContainer>(find.byKey(_strokeKey));
      expect(stroke.duration, SeedMotion.d2);
      expect(stroke.curve, SeedMotion.easing);
      BoxDecoration decoration = stroke.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(12));
      Border border = decoration.border! as Border;
      expect(border.top.color, SeedColors.light.strokeCriticalSolid);
      expect(border.top.width, 2);

      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            key: ValueKey<String>('valid'),
            value: 'Value',
          ),
        ),
      );
      decoration = tester
          .widget<AnimatedContainer>(find.byKey(_strokeKey))
          .decoration! as BoxDecoration;
      border = decoration.border! as Border;
      expect(border.top.color, Colors.transparent);
      expect(border.top.width, 2);
      expect(
        _borderOf(_rootSurface(tester).border).top.color,
        SeedColors.light.strokeNeutralWeak,
      );
    });

    testWidgets('updates pressed color and scale through SeedPressSurface',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedInputButton(
            value: 'Pressed',
            onPressed: () {},
          ),
        ),
      );
      expect(_rootTargetColor(tester), SeedColors.light.bgTransparent);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_surfaceKey)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_rootTargetColor(tester), SeedColors.light.bgTransparentPressed);
      final Transform transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byKey(_surfaceKey),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(transform.transform.storage[0], lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_rootTargetColor(tester), SeedColors.light.bgTransparent);
    });

    testWidgets('supports focus node, autofocus, custom radius, and child',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedInputButton(
            focusNode: focusNode,
            autofocus: true,
            borderRadius: 20,
            semanticLabel: 'Custom child button',
            onPressed: () {},
            child: const Text('Custom value'),
          ),
        ),
      );
      expect(_rootSurface(tester).focusNode, same(focusNode));
      expect(_rootSurface(tester).autofocus, isTrue);
      expect(_rootSurface(tester).borderRadius, BorderRadius.circular(20));
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom value'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 16);
      expect(style.style.color, SeedColors.light.fgNeutral);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      expect(
        () => SeedInputButton(value: 'A', child: const Text('B')),
        throwsAssertionError,
      );
    });

    testWidgets('uses dark theme tokens and exposes button semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedInputButton(
            value: 'Dark value',
            showClearButton: true,
            invalid: true,
            semanticLabel: 'Dark button',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(
        tester.widget<Text>(find.text('Dark value')).style?.color,
        colors.fgNeutral,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.cancel)).color,
        colors.fgNeutralSubtle,
      );
      final BoxDecoration strokeDecoration = tester
          .widget<AnimatedContainer>(find.byKey(_strokeKey))
          .decoration! as BoxDecoration;
      expect(
        (strokeDecoration.border! as Border).top.color,
        colors.strokeCriticalSolid,
      );
      final SeedPressSurface surface = _rootSurface(tester);
      expect(surface.semanticLabel, 'Dark button');
      expect(surface.isButton, isTrue);
      final Semantics buttonSemantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere((Semantics semantics) =>
              semantics.properties.label == 'Dark button');
      expect(buttonSemantics.properties.button, isTrue);
      final Semantics clearSemantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere((Semantics semantics) =>
              semantics.properties.label == '\uC9C0\uC6B0\uAE30');
      expect(clearSemantics.properties.button, isTrue);
    });
  });
}
