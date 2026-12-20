import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 280,
  Alignment alignment = Alignment.topCenter,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Align(
              alignment: alignment,
              child: SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

SeedPressSurface _triggerSurface(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(
    find
        .descendant(
          of: find.byType(SeedSelectTrigger),
          matching: find.byType(SeedPressSurface),
        )
        .first,
  );
}

Finder _menuFinder() => find.byKey(const ValueKey<String>('seed_select_menu'));

SeedPressSurface _itemSurface(WidgetTester tester, String label) {
  final Finder menu = _menuFinder();
  final Finder finder = find
      .ancestor(
        of: find.descendant(of: menu, matching: find.text(label)),
        matching: find.byType(SeedPressSurface),
      )
      .first;
  return tester.widget<SeedPressSurface>(finder);
}

BoxDecoration _menuDecoration(WidgetTester tester) {
  final Container container = tester.widget<Container>(_menuFinder());
  return container.decoration! as BoxDecoration;
}

Border _triggerBorder(WidgetTester tester) {
  return _triggerSurface(tester).border! as Border;
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

IconThemeData _menuIconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(
        of: find.descendant(
          of: _menuFinder(),
          matching: find.byIcon(icon),
        ),
        matching: find.byType(IconTheme),
      )
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

class _ValueHost extends StatefulWidget {
  const _ValueHost({
    required this.initialValue,
    this.onValueChangeLog,
    this.initialOpen = false,
  });

  final String? initialValue;
  final ValueChanged<String>? onValueChangeLog;
  final bool initialOpen;

  @override
  State<_ValueHost> createState() => _ValueHostState();
}

class _ValueHostState extends State<_ValueHost> {
  String? value;
  bool open = false;

  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
    open = widget.initialOpen;
  }

  @override
  Widget build(BuildContext context) {
    return SeedSelect(
      value: value,
      open: open,
      onOpenChange: (bool next) => setState(() => open = next),
      onValueChange: (String next) {
        setState(() => value = next);
        widget.onValueChangeLog?.call(next);
      },
      placeholder: 'Choose fruit',
      items: const <SeedSelectItem>[
        SeedSelectItem(value: 'apple', label: 'Apple'),
        SeedSelectItem(value: 'banana', label: 'Banana'),
        SeedSelectItem(value: 'cherry', label: 'Cherry'),
      ],
    );
  }
}

void main() {
  group('SeedSelect trigger presentation', () {
    testWidgets('renders large source metrics and placeholder styles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );

      final SeedColors colors = SeedColors.light;
      expect(find.text('Select fruit'), findsOneWidget);
      final Text placeholder = tester.widget<Text>(find.text('Select fruit'));
      expect(placeholder.style?.fontSize, 16);
      expect(placeholder.style?.height, closeTo(22 / 16, 0.000001));
      expect(placeholder.style?.fontWeight, SeedTypography.regular);
      expect(placeholder.style?.color, colors.fgPlaceholder);
      expect(placeholder.maxLines, 1);
      expect(placeholder.overflow, TextOverflow.ellipsis);

      final SeedPressSurface surface = _triggerSurface(tester);
      expect(surface.backgroundColor, colors.bgTransparent);
      expect(surface.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(surface.borderRadius, BorderRadius.circular(12));
      expect(surface.padding, const EdgeInsets.symmetric(horizontal: 16));
      expect(surface.minHeight, 52);
      expect(surface.isButton, isTrue);
      expect(surface.onTap, isNotNull);
      expect(_triggerBorder(tester).top.color, colors.strokeNeutralWeak);
      expect(_triggerBorder(tester).top.width, 1);
      expect(
        tester.getSize(find.byType(SeedSelectTrigger)).height,
        52,
      );
      expect(tester.getSize(find.byType(SeedSelectTrigger)).width, 280);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      expect(
        _iconThemeOf(tester, Icons.expand_more).color,
        colors.fgNeutralMuted,
      );
      expect(_iconThemeOf(tester, Icons.expand_more).size, 20);
    });

    testWidgets('renders medium source metrics and styles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            size: SeedSelectSize.medium,
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );

      final SeedColors colors = SeedColors.light;
      final Text placeholder = tester.widget<Text>(find.text('Select fruit'));
      expect(placeholder.style?.fontSize, 14);
      expect(placeholder.style?.height, closeTo(19 / 14, 0.000001));
      expect(placeholder.style?.color, colors.fgPlaceholder);
      final SeedPressSurface surface = _triggerSurface(tester);
      expect(surface.borderRadius, BorderRadius.circular(8));
      expect(surface.padding, const EdgeInsets.symmetric(horizontal: 14));
      expect(surface.minHeight, 40);
      expect(
        tester.getSize(find.byType(SeedSelectTrigger)).height,
        40,
      );
      expect(
        _iconThemeOf(tester, Icons.expand_more).size,
        16,
      );
    });

    testWidgets('renders label, description, error and invalid border',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            label: 'Fruit',
            description: 'Pick a fruit',
            invalid: true,
            errorMessage: 'Fruit is required',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );

      final SeedColors colors = SeedColors.light;
      final Text label = tester.widget<Text>(find.text('Fruit'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.fontWeight, SeedTypography.medium);
      expect(label.style?.color, colors.fgNeutral);
      final Text error = tester.widget<Text>(find.text('Fruit is required'));
      expect(error.style?.fontSize, 14);
      expect(error.style?.height, closeTo(19 / 14, 0.000001));
      expect(error.style?.color, colors.fgCritical);
      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(_triggerBorder(tester).top.color, colors.strokeCriticalSolid);
      expect(_triggerBorder(tester).top.width, 2);
      final Column column = tester.widget<Column>(
        find
            .descendant(
              of: find.byType(SeedSelect),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.spacing, 8);
      expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
      expect(column.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('renders description helper text when not invalid',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            description: 'Pick a fruit',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );

      final Text description = tester.widget<Text>(find.text('Pick a fruit'));
      expect(description.style?.color, SeedColors.light.fgNeutralSubtle);
      expect(description.style?.fontSize, 14);
    });

    testWidgets('applies disabled and read only source colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('disabled-selected'),
            enabled: false,
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      SeedPressSurface surface = _triggerSurface(tester);
      expect(surface.backgroundColor, colors.bgDisabled);
      expect(surface.pressedBackgroundColor, colors.bgDisabled);
      expect(surface.onTap, isNull);
      expect(surface.enabled, isFalse);
      expect(
        tester.widget<Text>(find.text('Apple')).style?.color,
        colors.fgDisabled,
      );
      expect(
        _iconThemeOf(tester, Icons.expand_more).color,
        colors.fgDisabled,
      );

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('disabled-placeholder'),
            enabled: false,
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Select fruit')).style?.color,
        colors.fgDisabled,
      );

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('readonly-selected'),
            readOnly: true,
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      surface = _triggerSurface(tester);
      expect(surface.backgroundColor, colors.bgDisabled);
      expect(surface.pressedBackgroundColor, colors.bgDisabled);
      expect(surface.onTap, isNull);
      expect(
        tester.widget<Text>(find.text('Apple')).style?.color,
        colors.fgNeutral,
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('readonly-placeholder'),
            readOnly: true,
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Select fruit')).style?.color,
        colors.fgPlaceholder,
      );
    });

    testWidgets('renders trigger prefix fallback and custom suffix icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            placeholder: 'Select fruit',
            prefixIcon: Icon(Icons.search),
            suffixIcon: Icon(Icons.keyboard_arrow_down),
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'apple',
                label: 'Apple',
                prefixIcon: Icon(Icons.circle),
              ),
            ],
          ),
        ),
      );

      expect(_iconThemeOf(tester, Icons.search).size, 20);
      expect(
        _iconThemeOf(tester, Icons.search).color,
        SeedColors.light.fgNeutralMuted,
      );
      expect(_iconThemeOf(tester, Icons.keyboard_arrow_down).size, 20);
      expect(find.byIcon(Icons.expand_more), findsNothing);
      final AnimatedRotation rotation =
          tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(rotation.turns, 0);
    });

    testWidgets('uses source dark colors and menu shadow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultOpen: true,
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.dark;
      expect(
        tester.widget<Text>(find.text('Select fruit')).style?.color,
        colors.fgPlaceholder,
      );
      final BoxDecoration decoration = _menuDecoration(tester);
      expect(decoration.color, colors.bgLayerFloating);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      final BoxShadow shadow = decoration.boxShadow!.single;
      expect(shadow.color, const Color(0xCC000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
    });
  });

  group('SeedSelect value and overlay behavior', () {
    testWidgets('opens, selects item, closes and updates uncontrolled value',
        (WidgetTester tester) async {
      final List<bool> openLog = <bool>[];
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            placeholder: 'Choose fruit',
            onOpenChange: openLog.add,
            onValueChange: valueLog.add,
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );

      expect(_menuFinder(), findsNothing);
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);
      expect(openLog, <bool>[true]);
      final SeedSelectTrigger trigger =
          tester.widget<SeedSelectTrigger>(find.byType(SeedSelectTrigger));
      expect(trigger.open, isTrue);
      final AnimatedRotation rotation =
          tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(rotation.turns, 0.5);

      final BoxDecoration decoration = _menuDecoration(tester);
      expect(decoration.color, SeedColors.light.bgLayerFloating);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      final BoxShadow shadow = decoration.boxShadow!.single;
      expect(shadow.color, const Color(0x1F000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);

      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Banana')),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(openLog, <bool>[true, false]);
      expect(valueLog, <String>['banana']);
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Choose fruit'), findsNothing);
      final Text valueText = tester.widget<Text>(find.text('Banana'));
      expect(valueText.style?.fontSize, 16);
      expect(valueText.style?.color, SeedColors.light.fgNeutral);
    });

    testWidgets('selecting the same single item closes without callback',
        (WidgetTester tester) async {
      int changes = 0;
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'apple',
            onValueChange: (_) => changes++,
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Apple')),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(changes, 0);
      expect(find.text('Apple'), findsOneWidget);
    });

    testWidgets('supports controlled value and controlled open state',
        (WidgetTester tester) async {
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          _ValueHost(
            initialValue: 'apple',
            onValueChangeLog: valueLog.add,
          ),
        ),
      );
      expect(find.text('Apple'), findsOneWidget);
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Cherry')),
      );
      await tester.pumpAndSettle();
      expect(valueLog, <String>['cherry']);
      expect(_menuFinder(), findsNothing);
      expect(find.text('Cherry'), findsOneWidget);
    });

    testWidgets('closes on outside tap, escape, and trigger re-tap',
        (WidgetTester tester) async {
      final List<bool> openLog = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'apple',
            onOpenChange: openLog.add,
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      await tester.tapAt(const Offset(780, 590));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(openLog, <bool>[true, false]);

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(openLog, <bool>[true, false, true, false]);

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.byType(SeedSelectTrigger)));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
    });

    testWidgets('supports defaultOpen and controlled open updates',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultOpen: true,
            defaultValue: 'apple',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      await tester.tapAt(const Offset(780, 590));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);

      await tester.pumpWidget(
        _host(
          const _ValueHost(initialValue: 'apple', initialOpen: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
    });

    testWidgets('supports multiple selection with joined display and values',
        (WidgetTester tester) async {
      Set<String> values = <String>{'apple'};
      final List<Set<String>> valueLog = <Set<String>>[];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SeedSelect(
                multiple: true,
                values: values,
                onValuesChange: (Set<String> next) {
                  valueLog.add(next);
                  setState(() => values = next);
                },
                placeholder: 'Choose fruits',
                items: const <SeedSelectItem>[
                  SeedSelectItem(value: 'apple', label: 'Apple'),
                  SeedSelectItem(value: 'banana', label: 'Banana'),
                  SeedSelectItem(value: 'cherry', label: 'Cherry'),
                ],
              );
            },
          ),
        ),
      );
      expect(find.text('Apple'), findsOneWidget);
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.descendant(
                      of: _menuFinder(),
                      matching: find.text('Apple'),
                    ),
                    matching: find.byType(Semantics),
                  )
                  .last,
            )
            .properties
            .selected,
        isNot(false),
      );
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Banana')),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(valueLog.last, <String>{'apple', 'banana'});
      expect(find.text('Apple, Banana'), findsOneWidget);
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Apple')),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(valueLog.last, <String>{'banana'});
      expect(
        find.descendant(
          of: find.byType(SeedSelectTrigger),
          matching: find.text('Banana'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('supports uncontrolled multiple values and defaultValues',
        (WidgetTester tester) async {
      final List<Set<String>> valueLog = <Set<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            multiple: true,
            defaultValues: <String>{'apple', 'cherry'},
            onValuesChange: valueLog.add,
            formatValue: (List<SeedSelectItem> items) =>
                '${items.length} selected',
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
              SeedSelectItem(value: 'cherry', label: 'Cherry'),
            ],
          ),
        ),
      );
      expect(find.text('2 selected'), findsOneWidget);
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Banana')),
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(valueLog.last, <String>{'apple', 'cherry', 'banana'});
      expect(find.text('3 selected'), findsOneWidget);
    });
  });

  group('SeedSelect groups and items', () {
    testWidgets('renders group headings, dividers, descriptions and icons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultValue: 'seoul',
            placeholder: 'Select region',
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'seoul',
                label: 'Seoul',
                description: 'Capital of Korea',
                prefixIcon: Icon(Icons.location_city),
                groupLabel: 'Asia',
              ),
              SeedSelectItem(
                value: 'tokyo',
                label: 'Tokyo',
                groupLabel: 'Asia',
              ),
              SeedSelectItem(
                value: 'paris',
                label: 'Paris',
                description: 'Capital of France',
                prefixIcon: Icon(Icons.location_on),
                groupLabel: 'Europe',
              ),
            ],
          ),
        ),
      );

      expect(
        _iconThemeOf(tester, Icons.location_city).color,
        SeedColors.light.fgNeutralMuted,
      );
      expect(
        find.ancestor(
          of: find.byIcon(Icons.location_city),
          matching: find.byType(SeedSelectTrigger),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();

      final SeedColors colors = SeedColors.light;
      expect(find.text('Asia'), findsOneWidget);
      expect(find.text('Europe'), findsOneWidget);
      final Text groupLabel = tester.widget<Text>(find.text('Asia'));
      expect(groupLabel.style?.fontSize, 14);
      expect(groupLabel.style?.height, closeTo(19 / 14, 0.000001));
      expect(groupLabel.style?.fontWeight, SeedTypography.medium);
      expect(groupLabel.style?.color, colors.fgNeutralSubtle);

      final Text description =
          tester.widget<Text>(find.text('Capital of Korea'));
      expect(description.style?.fontSize, 13);
      expect(description.style?.height, closeTo(18 / 13, 0.000001));
      expect(description.style?.color, colors.fgNeutralSubtle);

      final Text label = tester.widget<Text>(
        find.descendant(
          of: _menuFinder(),
          matching: find.text('Seoul'),
        ),
      );
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, SeedTypography.regular);
      expect(label.style?.color, colors.fgNeutral);

      expect(_menuIconThemeOf(tester, Icons.location_city).size, 22);
      expect(
        _menuIconThemeOf(tester, Icons.location_city).color,
        colors.fgNeutral,
      );
      final SeedPressSurface selectedSurface = _itemSurface(tester, 'Seoul');
      expect(selectedSurface.padding,
          const EdgeInsets.symmetric(horizontal: 8, vertical: 12));
      expect(selectedSurface.borderRadius, BorderRadius.circular(12));
      expect(selectedSurface.backgroundColor, colors.bgTransparent);
      expect(
          selectedSurface.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(_iconThemeOf(tester, Icons.check).size, 14);
      expect(_iconThemeOf(tester, Icons.check).color, colors.fgNeutral);

      final Finder dividers = find.byWidgetPredicate(
        (Widget widget) =>
            widget is ColoredBox && widget.color == colors.strokeNeutralMuted,
      );
      expect(dividers, findsOneWidget);
      final Padding dividerPadding = tester.widget<Padding>(
        find.ancestor(of: dividers, matching: find.byType(Padding)).first,
      );
      expect(
          dividerPadding.padding, const EdgeInsets.symmetric(horizontal: 16));
    });

    testWidgets('renders SeedSelectGroup widgets and medium item metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            size: SeedSelectSize.medium,
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            children: <Widget>[
              SeedSelectGroup(
                label: 'Domestic',
                children: <SeedSelectItem>[
                  SeedSelectItem(
                    value: 'apple',
                    label: 'Apple',
                    description: 'Fresh',
                    prefixIcon: Icon(Icons.apple),
                  ),
                ],
              ),
              SeedSelectGroup(
                label: 'Imported',
                children: <SeedSelectItem>[
                  SeedSelectItem(value: 'banana', label: 'Banana'),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();

      final SeedColors colors = SeedColors.light;
      final Text groupLabel = tester.widget<Text>(find.text('Domestic'));
      expect(groupLabel.style?.fontSize, 13);
      expect(groupLabel.style?.height, closeTo(18 / 13, 0.000001));
      expect(groupLabel.style?.fontWeight, SeedTypography.regular);
      expect(groupLabel.style?.color, colors.fgNeutralSubtle);
      final Text label = tester.widget<Text>(
        find.descendant(
          of: _menuFinder(),
          matching: find.text('Apple'),
        ),
      );
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      final Text description = tester.widget<Text>(find.text('Fresh'));
      expect(description.style?.fontSize, 12);
      expect(description.style?.height, closeTo(16 / 12, 0.000001));
      final SeedPressSurface surface = _itemSurface(tester, 'Apple');
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 8, vertical: 10));
      expect(_menuIconThemeOf(tester, Icons.apple).size, 18);
      expect(_iconThemeOf(tester, Icons.check).size, 12);
    });

    testWidgets('disables items and ignores disabled taps',
        (WidgetTester tester) async {
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'apple',
            onValueChange: valueLog.add,
            placeholder: 'Select fruit',
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(
                value: 'banana',
                label: 'Banana',
                description: 'Unavailable',
                prefixIcon: Icon(Icons.block),
                enabled: false,
              ),
              SeedSelectItem(value: 'cherry', label: 'Cherry'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();

      final SeedColors colors = SeedColors.light;
      final SeedPressSurface surface = _itemSurface(tester, 'Banana');
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(
        tester.widget<Text>(find.text('Banana')).style?.color,
        colors.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Unavailable')).style?.color,
        colors.fgDisabled,
      );
      expect(_iconThemeOf(tester, Icons.block).color, colors.fgDisabled);
      expect(surface.backgroundColor, colors.bgTransparent);

      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Banana')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(valueLog, isEmpty);
    });

    testWidgets('mirrors prefix icon only for a single selected item',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('prefix-fallback'),
            defaultValue: 'banana',
            prefixIcon: Icon(Icons.search),
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'apple',
                label: 'Apple',
                prefixIcon: Icon(Icons.circle),
              ),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.circle), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('prefix-selected'),
            defaultValue: 'apple',
            prefixIcon: Icon(Icons.search),
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'apple',
                label: 'Apple',
                prefixIcon: Icon(Icons.circle),
              ),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.search), findsNothing);
      expect(find.byIcon(Icons.circle), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('prefix-unresolved-multi'),
            multiple: true,
            defaultValues: <String>{'apple', 'missing'},
            prefixIcon: Icon(Icons.search),
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'apple',
                label: 'Apple',
                prefixIcon: Icon(Icons.circle),
              ),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.circle), findsNothing);
    });

    testWidgets('renders standalone trigger, item and group widgets',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SeedSelectTrigger(
                value: 'Apple',
                placeholder: 'Pick',
                open: true,
                size: SeedSelectSize.medium,
                prefixIcon: const Icon(Icons.apple),
                onTap: () => taps++,
              ),
              SeedSelectGroup(
                label: 'Fruit',
                children: <SeedSelectItem>[
                  SeedSelectItem(
                    value: 'apple',
                    label: 'Apple',
                    description: 'Red',
                    prefixIcon: const Icon(Icons.circle),
                    selected: true,
                    indicator: const Icon(Icons.done),
                    onTap: () => taps++,
                  ),
                  const SeedSelectItem(
                    value: 'banana',
                    label: 'Banana',
                    enabled: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(SeedSelectTrigger),
          matching: find.text('Apple'),
        ),
        findsOneWidget,
      );
      expect(find.text('Fruit'), findsOneWidget);
      expect(find.byIcon(Icons.done), findsOneWidget);
      final Finder groupItemApple = find.descendant(
        of: find.byType(SeedSelectGroup),
        matching: find.text('Apple'),
      );
      final Semantics selectedSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Apple' &&
                  widget.properties.selected == true,
            )
            .first,
      );
      expect(selectedSemantics.properties.selected, isTrue);
      final Finder groupItemBanana = find.descendant(
        of: find.byType(SeedSelectGroup),
        matching: find.text('Banana'),
      );
      final Semantics disabledSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Banana' &&
                  widget.properties.enabled == false,
            )
            .first,
      );
      expect(disabledSemantics.properties.enabled, isFalse);

      await tester.tap(groupItemApple);
      await tester.pump();
      expect(taps, 1);
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pump();
      expect(taps, 2);
      await tester.tap(groupItemBanana, warnIfMissed: false);
      await tester.pump();
      expect(taps, 2);

      final SeedSelectTrigger triggerWidget =
          tester.widget<SeedSelectTrigger>(find.byType(SeedSelectTrigger));
      expect(triggerWidget.open, isTrue);
      expect(triggerWidget.size, SeedSelectSize.medium);
    });
  });

  group('SeedSelect keyboard, focus and semantics', () {
    testWidgets(
        'keyboard opens with seeded highlight and navigates skipping disabled',
        (WidgetTester tester) async {
      String value = 'banana';
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SeedSelect(
                value: value,
                onValueChange: (String next) {
                  setState(() => value = next);
                  valueLog.add(next);
                },
                placeholder: 'Select fruit',
                items: const <SeedSelectItem>[
                  SeedSelectItem(value: 'apple', label: 'Apple'),
                  SeedSelectItem(value: 'banana', label: 'Banana'),
                  SeedSelectItem(
                    value: 'cherry',
                    label: 'Cherry',
                    enabled: false,
                  ),
                  SeedSelectItem(value: 'date', label: 'Date'),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(
        _itemSurface(tester, 'Banana').backgroundColor,
        SeedColors.light.bgTransparent,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, 'Banana').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, 'Date').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, 'Apple').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, 'Date').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(
        _itemSurface(tester, 'Date').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(valueLog, <String>['date']);
      expect(find.text('Date'), findsOneWidget);
    });

    testWidgets(
        'keyboard open from closed seeds highlight and enter with no highlight closes',
        (WidgetTester tester) async {
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'banana',
            onValueChange: valueLog.add,
            placeholder: 'Select fruit',
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(
        _itemSurface(tester, 'Banana').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(valueLog, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(
        _itemSurface(tester, 'Banana').backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
    });

    testWidgets(
        'pointer open leaves no highlight and enter closes without selection',
        (WidgetTester tester) async {
      int changes = 0;
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'apple',
            onValueChange: (_) => changes++,
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);
      expect(changes, 0);
    });

    testWidgets(
        'supports typeahead selection when closed and highlight when open',
        (WidgetTester tester) async {
      final List<String> valueLog = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: 'apple',
            onValueChange: valueLog.add,
            placeholder: 'Select fruit',
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
              SeedSelectItem(value: 'cherry', label: 'Cherry'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.pump();
      expect(valueLog, <String>['banana']);
      expect(find.text('Banana'), findsOneWidget);
    });

    testWidgets('exposes trigger expanded, value, label and item semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            label: 'Fruit',
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(
                value: 'banana',
                label: 'Banana',
                description: 'Yellow',
              ),
            ],
          ),
        ),
      );
      Semantics triggerSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics && widget.properties.expanded == false,
            )
            .first,
      );
      expect(triggerSemantics.properties.expanded, isFalse);
      expect(triggerSemantics.properties.value, 'Apple');
      expect(
        _triggerSurface(tester).semanticLabel,
        'Fruit',
      );

      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      triggerSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics && widget.properties.expanded == true,
            )
            .first,
      );
      expect(triggerSemantics.properties.expanded, isTrue);

      final Semantics selectedSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Apple' &&
                  widget.properties.selected == true,
            )
            .first,
      );
      expect(selectedSemantics.properties.button, isTrue);
      expect(selectedSemantics.properties.enabled, isTrue);

      final Semantics bananaSemantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Banana' &&
                  widget.properties.hint == 'Yellow',
            )
            .first,
      );
      expect(bananaSemantics.properties.selected, isFalse);
    });

    testWidgets('focuses trigger on tap without showing a pointer focus ring',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsOneWidget);
      expect(
        tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(SeedSelectTrigger),
                matching: find.byType(CustomPaint),
              ),
            )
            .any((CustomPaint paint) =>
                paint.foregroundPainter != null &&
                paint.foregroundPainter!.runtimeType
                    .toString()
                    .contains('SeedSelectFocusRingPainter')),
        isFalse,
      );
    });

    testWidgets('renders trigger focus ring on keyboard focus',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedSelect(
            focusNode: focusNode,
            placeholder: 'Select fruit',
            items: const <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(
        tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(SeedSelectTrigger),
                matching: find.byType(CustomPaint),
              ),
            )
            .any((CustomPaint paint) =>
                paint.foregroundPainter != null &&
                paint.foregroundPainter!.runtimeType
                    .toString()
                    .contains('SeedSelectFocusRingPainter')),
        isTrue,
      );
    });
  });

  group('SeedSelect overlay motion', () {
    testWidgets('menu fades and scales into view after trigger tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(_menuFinder(), findsOneWidget);
      FadeTransition fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: _menuFinder(),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, greaterThan(0));
      expect(fade.opacity.value, lessThan(1));
      await tester.pumpAndSettle();
      fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: _menuFinder(),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, closeTo(1, 0.0001));
      expect(
        tester.getSize(_menuFinder()).width,
        greaterThan(0),
      );
    });
  });

  group('SeedSelect placement, scrolling and motion', () {
    testWidgets('caps height at 480 and scrolls selected item into view',
        (WidgetTester tester) async {
      final List<SeedSelectItem> items = <SeedSelectItem>[
        for (int index = 0; index < 48; index++)
          SeedSelectItem(
            value: '$index',
            label: index == 28 ? '14:00' : 'Item $index',
          ),
      ];
      await tester.pumpWidget(
        _host(
          SeedSelect(
            defaultValue: '28',
            placeholder: 'Select time',
            items: items,
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      final Size menuSize = tester.getSize(_menuFinder());
      expect(menuSize.height, lessThanOrEqualTo(480));
      expect(menuSize.height, closeTo(480, 0.01));
      final Rect menuRect = tester.getRect(_menuFinder());
      final Rect selectedRect = tester.getRect(
        find.descendant(
          of: _menuFinder(),
          matching: find.text('14:00'),
        ),
      );
      expect(selectedRect.top, greaterThanOrEqualTo(menuRect.top));
      expect(selectedRect.bottom, lessThanOrEqualTo(menuRect.bottom));
    });

    testWidgets('flips above the trigger when space below is insufficient',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
          alignment: Alignment.bottomCenter,
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      final Rect triggerRect = tester.getRect(find.byType(SeedSelectTrigger));
      final Rect menuRect = tester.getRect(_menuFinder());
      expect(menuRect.bottom, lessThanOrEqualTo(triggerRect.top - 8));
    });

    testWidgets('respects explicit top placement and max height',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            placement: SeedSelectPlacement.top,
            maxHeight: 120,
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
              SeedSelectItem(value: 'cherry', label: 'Cherry'),
              SeedSelectItem(value: 'date', label: 'Date'),
              SeedSelectItem(value: 'elderberry', label: 'Elderberry'),
            ],
          ),
          alignment: Alignment.bottomCenter,
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      final Rect triggerRect = tester.getRect(find.byType(SeedSelectTrigger));
      final Rect menuRect = tester.getRect(_menuFinder());
      expect(menuRect.bottom, lessThanOrEqualTo(triggerRect.top - 8));
      expect(tester.getSize(_menuFinder()).height, lessThanOrEqualTo(120));
    });

    testWidgets('applies reduced motion immediately on open and close',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultValue: 'apple',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
              SeedSelectItem(value: 'banana', label: 'Banana'),
            ],
          ),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pump();
      expect(_menuFinder(), findsOneWidget);
      await tester.tap(
        find.descendant(of: _menuFinder(), matching: find.text('Banana')),
      );
      await tester.pump();
      expect(_menuFinder(), findsNothing);
      expect(find.text('Banana'), findsOneWidget);
    });

    testWidgets('disables trigger interaction while disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('disabled-placeholder'),
            enabled: false,
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SeedSelectTrigger));
      await tester.pumpAndSettle();
      expect(_menuFinder(), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedSelect(
            key: ValueKey<String>('readonly-semantics'),
            readOnly: true,
            invalid: true,
            label: 'Fruit',
            placeholder: 'Select fruit',
            items: <SeedSelectItem>[
              SeedSelectItem(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      final Semantics readonlySemantics =
          tester.widgetList<Semantics>(find.byType(Semantics)).firstWhere(
                (Semantics semantics) => semantics.properties.readOnly == true,
              );
      expect(readonlySemantics.properties.expanded, isFalse);
      expect(
        readonlySemantics.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      expect(_triggerSurface(tester).semanticLabel, 'Fruit');
    });

    testWidgets('renders custom item label child and semantic label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelect(
            defaultOpen: true,
            placeholder: 'Select',
            items: <SeedSelectItem>[
              SeedSelectItem(
                value: 'metro',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('Metro'),
                    SizedBox(width: 4),
                    Text('Fast'),
                  ],
                ),
                textValue: 'Metro Fast',
                semanticLabel: 'Metro fast option',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Metro'), findsOneWidget);
      expect(find.text('Fast'), findsOneWidget);
      final Semantics semantics = tester.widget<Semantics>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Metro fast option',
            )
            .first,
      );
      expect(
        semantics.properties.selected,
        isFalse,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.selected == false,
        ),
        findsWidgets,
      );
    });
  });
}
