import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _trackKey = ValueKey<String>('seed_switch_track');
const ValueKey<String> _thumbKey = ValueKey<String>('seed_switch_thumb');
const ValueKey<String> _thumbScaleKey =
    ValueKey<String>('seed_switch_thumb_scale');
const ValueKey<String> _thumbTranslateKey =
    ValueKey<String>('seed_switch_thumb_translate');
const ValueKey<String> _pressScaleKey =
    ValueKey<String>('seed_switch_press_scale');
const ValueKey<String> _labelKey = ValueKey<String>('seed_switch_label');

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double textScale = 1,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

Color _trackColor(WidgetTester tester) {
  final Container container = tester.widget<Container>(find.byKey(_trackKey));
  return (container.decoration! as BoxDecoration).color!;
}

Color _thumbColor(WidgetTester tester) {
  final Container container = tester.widget<Container>(find.byKey(_thumbKey));
  return (container.decoration! as BoxDecoration).color!;
}

double _thumbScale(WidgetTester tester) {
  final Transform transform =
      tester.widget<Transform>(find.byKey(_thumbScaleKey));
  return transform.transform.storage[0];
}

double _thumbTranslate(WidgetTester tester) {
  final Transform transform =
      tester.widget<Transform>(find.byKey(_thumbTranslateKey));
  return transform.transform.storage[12];
}

double _pressScale(WidgetTester tester) {
  final Transform transform =
      tester.widget<Transform>(find.byKey(_pressScaleKey));
  return transform.transform.storage[0];
}

double _markOpacity(WidgetTester tester) {
  final Opacity opacity = tester.widget<Opacity>(
    find
        .descendant(
          of: find.byType(SeedSwitchMark),
          matching: find.byType(Opacity),
        )
        .first,
  );
  return opacity.opacity;
}

double _labelOpacity(WidgetTester tester) {
  final Opacity opacity = tester.widget<Opacity>(
    find
        .ancestor(of: find.byKey(_labelKey), matching: find.byType(Opacity))
        .first,
  );
  return opacity.opacity;
}

Semantics _switchSemantics(WidgetTester tester) {
  return tester
      .widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedSwitch),
          matching: find.byType(Semantics),
        ),
      )
      .firstWhere(
          (Semantics semantics) => semantics.properties.toggled != null);
}

void main() {
  group('SeedSwitch', () {
    testWidgets('matches source defaults for size 32 and brand tone',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedSwitch(label: 'Switch')));
      final SeedColors colors = SeedColors.light;
      expect(tester.getSize(find.byType(SeedSwitchMark)), const Size(52, 32));
      expect(tester.getSize(find.byKey(_trackKey)), const Size(52, 32));
      expect(tester.getSize(find.byKey(_thumbKey)), const Size(26, 26));
      expect(tester.getSize(find.byType(SeedSwitch)).height, 32);
      expect(_trackColor(tester), colors.palette.gray600);
      expect(_thumbColor(tester), colors.palette.staticWhite);
      expect(_thumbScale(tester), closeTo(0.8, 0.000001));
      expect(_thumbTranslate(tester), closeTo(0, 0.000001));
      final BoxDecoration trackDecoration = tester
          .widget<Container>(find.byKey(_trackKey))
          .decoration! as BoxDecoration;
      expect(trackDecoration.borderRadius, BorderRadius.circular(9999));
      final Text label = tester.widget<Text>(find.byKey(_labelKey));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, colors.fgNeutral);
      expect(find.byType(Opacity), findsWidgets);
      expect(_markOpacity(tester), 1);
      expect(_labelOpacity(tester), 1);
      final Semantics semantics = _switchSemantics(tester);
      expect(semantics.properties.toggled, isFalse);
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.onTap, isNotNull);
    });

    testWidgets('renders checked brand colors and semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedSwitch(label: 'Brand', defaultChecked: true)),
      );
      final SeedColors colors = SeedColors.light;
      expect(_trackColor(tester), colors.bgBrandSolid);
      expect(_thumbColor(tester), colors.fgOnBrandSolid);
      expect(_thumbScale(tester), closeTo(1, 0.000001));
      expect(_thumbTranslate(tester), closeTo(20, 0.000001));
      expect(_switchSemantics(tester).properties.toggled, isTrue);
    });

    testWidgets('toggles uncontrolled state and reports changes',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            label: 'Toggle',
            onCheckedChange: changes.add,
          ),
        ),
      );
      await tester.tap(find.byType(SeedSwitch));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      expect(_thumbColor(tester), SeedColors.light.fgOnBrandSolid);
      expect(_switchSemantics(tester).properties.toggled, isTrue);
      await tester.tap(find.byType(SeedSwitch));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false]);
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      expect(_switchSemantics(tester).properties.toggled, isFalse);
    });

    testWidgets('supports controlled checked updates',
        (WidgetTester tester) async {
      bool value = false;
      late StateSetter setHostState;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setHostState = setState;
              return SeedSwitch(
                label: 'Controlled',
                checked: value,
                onCheckedChange: (bool next) {
                  value = next;
                },
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(SeedSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      setHostState(() {});
      await tester.pumpAndSettle();
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      expect(_thumbScale(tester), closeTo(1, 0.000001));
      expect(_thumbTranslate(tester), closeTo(20, 0.000001));
    });

    testWidgets('disables interaction and applies source opacities',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            label: 'Disabled',
            disabled: true,
            onCheckedChange: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SeedSwitch), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      expect(_markOpacity(tester), closeTo(0.38, 0.000001));
      expect(_labelOpacity(tester), closeTo(0.58, 0.000001));
      final MouseRegion mouseRegion = tester.widget<MouseRegion>(
        find
            .descendant(
              of: find.byType(SeedSwitch),
              matching: find.byType(MouseRegion),
            )
            .first,
      );
      expect(mouseRegion.cursor, SystemMouseCursors.forbidden);
      final Semantics semantics = _switchSemantics(tester);
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.onTap, isNull);
    });

    testWidgets('renders disabled checked brand, neutral, and neutral colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedSwitch(
                  label: 'Brand disabled checked',
                  defaultChecked: true,
                  disabled: true),
              SeedSwitch(
                  label: 'Neutral disabled checked',
                  tone: SeedSwitchTone.neutral,
                  defaultChecked: true,
                  disabled: true),
              SeedSwitch(
                  label: 'Neutral checked',
                  tone: SeedSwitchTone.neutral,
                  defaultChecked: true),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final List<Container> tracks =
          tester.widgetList<Container>(find.byKey(_trackKey)).toList();
      final List<Container> thumbs =
          tester.widgetList<Container>(find.byKey(_thumbKey)).toList();
      expect(
        (tracks[0].decoration! as BoxDecoration).color,
        colors.bgBrandSolid,
      );
      expect(
        (thumbs[0].decoration! as BoxDecoration).color,
        colors.fgOnBrandSolid,
      );
      expect(
        (tracks[1].decoration! as BoxDecoration).color,
        colors.palette.gray600,
      );
      expect(
        (thumbs[1].decoration! as BoxDecoration).color,
        colors.palette.staticBlackAlpha700,
      );
      expect(
        (tracks[2].decoration! as BoxDecoration).color,
        colors.bgNeutralSolid,
      );
      expect(
        (thumbs[2].decoration! as BoxDecoration).color,
        colors.fgOnNeutralSolid,
      );
    });

    testWidgets('exposes size 16, 24, 32 metrics and label typography',
        (WidgetTester tester) async {
      final List<SeedSwitchSize> sizes = SeedSwitchSize.values;
      final List<double> trackWidths = <double>[26, 38, 52];
      final List<double> trackHeights = <double>[16, 24, 32];
      final List<double> thumbSizes = <double>[12, 20, 26];
      final List<double> translations = <double>[10, 14, 20];
      final List<double> rootHeights = <double>[24, 24, 32];
      final List<double> gaps = <double>[6, 8, 10];
      final List<double> fontSizes = <double>[13, 14, 16];
      final List<double> lineHeights = <double>[18, 19, 22];
      final List<double> labelMargins = <double>[3, 2.5, 5];
      final List<double> markMargins = <double>[4, 0, 0];

      for (int i = 0; i < sizes.length; i++) {
        final SeedSwitchSize size = sizes[i];
        await tester.pumpWidget(
          _host(
            SeedSwitch(
              key: ValueKey<int>(i),
              label: 'Size',
              size: size,
              defaultChecked: true,
            ),
          ),
        );
        final String reason = size.name;
        expect(
          tester.getSize(find.byKey(_trackKey)),
          Size(trackWidths[i], trackHeights[i]),
          reason: reason,
        );
        expect(
          tester.getSize(find.byKey(_thumbKey)),
          Size(thumbSizes[i], thumbSizes[i]),
          reason: reason,
        );
        expect(
          tester.getSize(find.byType(SeedSwitch)).height,
          rootHeights[i],
          reason: reason,
        );
        expect(_thumbScale(tester), closeTo(1, 0.000001), reason: reason);
        expect(
          _thumbTranslate(tester),
          closeTo(translations[i], 0.000001),
          reason: reason,
        );
        final Text label = tester.widget<Text>(find.byKey(_labelKey));
        expect(label.style?.fontSize, fontSizes[i], reason: reason);
        expect(
          label.style?.height,
          closeTo(lineHeights[i] / fontSizes[i], 0.000001),
          reason: reason,
        );
        expect(label.style?.fontWeight, FontWeight.w500, reason: reason);
        final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSwitch));
        final Offset markTopLeft =
            tester.getTopLeft(find.byType(SeedSwitchMark));
        final Offset labelTopLeft = tester.getTopLeft(find.byKey(_labelKey));
        expect(
          markTopLeft.dy - rootTopLeft.dy,
          closeTo(markMargins[i], 0.000001),
          reason: reason,
        );
        expect(
          labelTopLeft.dy - rootTopLeft.dy,
          closeTo(labelMargins[i], 0.000001),
          reason: reason,
        );
        final double markRight = markTopLeft.dx + trackWidths[i];
        expect(
          labelTopLeft.dx - markRight,
          closeTo(gaps[i], 0.000001),
          reason: reason,
        );
      }
    });

    testWidgets('applies size-specific pressed scale feedback',
        (WidgetTester tester) async {
      final List<SeedSwitchSize> sizes = SeedSwitchSize.values;
      final List<double> expectedScales = <double>[22 / 24, 22 / 24, 30 / 32];
      for (int i = 0; i < sizes.length; i++) {
        await tester.pumpWidget(
          _host(SeedSwitch(size: sizes[i], onCheckedChange: (bool value) {})),
        );
        final TestGesture gesture = await tester.startGesture(
          tester.getCenter(find.byType(SeedSwitch)),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(
          _pressScale(tester),
          closeTo(expectedScales[i], 0.000001),
          reason: sizes[i].name,
        );
        await gesture.up();
        await tester.pumpAndSettle();
        expect(_pressScale(tester), closeTo(1, 0.000001));
      }
    });

    testWidgets('disables pressed scale feedback with reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedSwitch(onCheckedChange: (bool value) {}),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedSwitch)),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_pressScale(tester), closeTo(1, 0.000001));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('honors color delay and transition duration',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(SeedSwitch(onCheckedChange: (bool value) {})),
      );
      await tester.tap(find.byType(SeedSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      expect(_thumbColor(tester), SeedColors.light.palette.staticWhite);
      expect(_thumbScale(tester), lessThan(0.85));
      await tester.pump(const Duration(milliseconds: 80));
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      expect(_thumbColor(tester), SeedColors.light.fgOnBrandSolid);
      await tester.pumpAndSettle();
      expect(_thumbScale(tester), closeTo(1, 0.000001));
    });

    testWidgets('wraps long labels while keeping mark top aligned',
        (WidgetTester tester) async {
      const String longLabel =
          'Consequat ut veniam aliqua deserunt occaecat enim occaecat veniam et et cillum nulla officia incididunt incididunt. Sint laboris labore occaecat fugiat culpa voluptate ullamco in elit dolore exercitation nulla.';
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 180,
            child: SeedSwitch(
              size: SeedSwitchSize.size16,
              label: longLabel,
            ),
          ),
        ),
      );
      final Size labelSize = tester.getSize(find.byKey(_labelKey));
      expect(labelSize.height, greaterThan(18));
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSwitch));
      final Offset markTopLeft = tester.getTopLeft(find.byType(SeedSwitchMark));
      expect(markTopLeft.dy - rootTopLeft.dy, closeTo(4, 0.000001));
      expect(
        tester.getSize(find.byKey(_trackKey)),
        const Size(26, 16),
      );
    });

    testWidgets('supports child label and rejects label plus child',
        (WidgetTester tester) async {
      expect(
        () => SeedSwitch(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            size: SeedSwitchSize.size24,
            child: Text('Custom'),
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
      expect(style.style.height, closeTo(19 / 14, 0.000001));
      expect(style.style.fontWeight, FontWeight.w500);
    });

    testWidgets('exposes label on the switch semantics and excludes child text',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedSwitch(label: 'Notifications')));
      Semantics semantics = _switchSemantics(tester);
      expect(semantics.properties.label, 'Notifications');
      expect(semantics.excludeSemantics, isTrue);
      expect(semantics.properties.focused, isFalse);

      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            label: 'Notifications',
            semanticLabel: 'Enable notifications',
          ),
        ),
      );
      semantics = _switchSemantics(tester);
      expect(semantics.properties.label, 'Enable notifications');
      expect(semantics.excludeSemantics, isTrue);

      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            child: Text('Custom label'),
            semanticLabel: 'Custom switch',
          ),
        ),
      );
      semantics = _switchSemantics(tester);
      expect(semantics.properties.label, 'Custom switch');
      expect(semantics.excludeSemantics, isTrue);
    });

    testWidgets('uses defaultChecked fallback when becoming uncontrolled',
        (WidgetTester tester) async {
      const ValueKey<String> switchKey = ValueKey<String>('fallback-switch');
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            checked: false,
            defaultChecked: false,
          ),
        ),
      );
      expect(_switchSemantics(tester).properties.toggled, isFalse);
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            checked: true,
            defaultChecked: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_switchSemantics(tester).properties.toggled, isTrue);
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            defaultChecked: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_switchSemantics(tester).properties.toggled, isFalse);
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            onCheckedChange: (bool value) {},
          ),
        ),
      );
      await tester.tap(find.byType(SeedSwitch));
      await tester.pumpAndSettle();
      expect(_switchSemantics(tester).properties.toggled, isTrue);
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            checked: false,
            onCheckedChange: (bool value) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            key: switchKey,
            label: 'Fallback',
            onCheckedChange: (bool value) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_switchSemantics(tester).properties.toggled, isTrue);
    });

    testWidgets('scales label top margin with the ambient text scaler',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            label: 'Scaled',
            size: SeedSwitchSize.size16,
          ),
          textScale: 1.5,
        ),
      );
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSwitch));
      final Offset labelTopLeft = tester.getTopLeft(find.byKey(_labelKey));
      final double scaledLineHeight =
          TextScaler.linear(1.5).scale(13) * 18 / 13;
      expect(
        labelTopLeft.dy - rootTopLeft.dy,
        closeTo((24 - scaledLineHeight) / 2, 0.001),
      );
    });

    testWidgets('ignores repeated keyboard activations',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            label: 'Repeat',
            focusNode: focusNode,
            onCheckedChange: changes.add,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, <bool>[true]);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, <bool>[true]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, <bool>[true, false]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    });

    testWidgets('applies reduced motion changes without animating',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedSwitch(
            label: 'Reduced',
            onCheckedChange: (bool value) {},
          ),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.byType(SeedSwitch));
      await tester.pump();
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      expect(_thumbColor(tester), SeedColors.light.fgOnBrandSolid);
      expect(_thumbTranslate(tester), closeTo(20, 0.000001));
      expect(_thumbScale(tester), closeTo(1, 0.000001));
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      await tester.tap(find.byType(SeedSwitch));
      await tester.pump();
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      expect(_thumbTranslate(tester), closeTo(0, 0.000001));
      expect(_thumbScale(tester), closeTo(0.8, 0.000001));
    });

    testWidgets('merges custom child label semantics into the switch node',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const SeedSwitch(child: Text('Custom child'))),
      );
      expect(find.bySemanticsLabel('Custom child'), findsOneWidget);
      final dynamic data =
          tester.getSemantics(find.byType(SeedSwitch)).getSemanticsData();
      expect(data.label, 'Custom child');
      handle.dispose();
    });

    testWidgets('disabled label starts at source opacity without flashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSwitch(
            label: 'Disabled',
            defaultChecked: true,
            disabled: true,
          ),
        ),
      );
      expect(_labelOpacity(tester), closeTo(0.58, 0.000001));
      expect(_markOpacity(tester), closeTo(0.38, 0.000001));
    });
  });

  group('SeedSwitchMark', () {
    testWidgets('renders standalone mark without extra touch area',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSwitchMark(
            checked: true,
            tone: SeedSwitchTone.neutral,
            size: SeedSwitchSize.size24,
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedSwitchMark)), const Size(38, 24));
      expect(tester.getSize(find.byKey(_trackKey)), const Size(38, 24));
      expect(_trackColor(tester), SeedColors.light.bgNeutralSolid);
      expect(_thumbColor(tester), SeedColors.light.fgOnNeutralSolid);
      expect(_thumbTranslate(tester), closeTo(14, 0.000001));
      expect(_thumbScale(tester), closeTo(1, 0.000001));
    });

    testWidgets('animates checked thumb translation and color',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedSwitchMark()));
      expect(_thumbTranslate(tester), closeTo(0, 0.000001));
      expect(_thumbScale(tester), closeTo(0.8, 0.000001));
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      await tester.pumpWidget(_host(const SeedSwitchMark(checked: true)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(_trackColor(tester), SeedColors.light.palette.gray600);
      await tester.pump(const Duration(milliseconds: 200));
      expect(_trackColor(tester), SeedColors.light.bgBrandSolid);
      expect(_thumbTranslate(tester), closeTo(20, 0.000001));
      expect(_thumbScale(tester), closeTo(1, 0.000001));
    });
  });
}
