import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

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

Finder _requiredIndicatorFinder() {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is CustomPaint &&
        widget.painter != null &&
        widget.painter.runtimeType
            .toString()
            .contains('SeedFieldRequiredIndicatorPainter'),
  );
}

Text _counterText(WidgetTester tester) {
  return tester.widget<Text>(
    find.byWidgetPredicate(
      (Widget widget) => widget is Text && widget.textSpan != null,
    ),
  );
}

List<TextSpan> _counterParts(WidgetTester tester) {
  final TextSpan root = _counterText(tester).textSpan! as TextSpan;
  return root.children!.cast<TextSpan>();
}

void main() {
  group('SeedField', () {
    testWidgets('renders source-backed header, input, and footer layout',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            label: 'Label',
            showRequiredIndicator: true,
            indicator: 'Optional',
            headerSuffix: Text('Action'),
            description: 'Description',
            maxCharacterCount: 20,
            child: SizedBox(height: 40, child: Text('Input slot')),
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.text('Label'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Input slot'), findsOneWidget);

      final Text label = tester.widget<Text>(find.text('Label'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, SeedTypography.medium);
      expect(label.style?.color, colors.fgNeutral);

      final Text indicator = tester.widget<Text>(find.text('Optional'));
      expect(indicator.style?.fontSize, 14);
      expect(indicator.style?.height, closeTo(22 / 14, 0.000001));
      expect(indicator.style?.fontWeight, SeedTypography.regular);
      expect(indicator.style?.color, colors.fgNeutralSubtle);

      final Finder mark = _requiredIndicatorFinder();
      expect(mark, findsOneWidget);
      expect(tester.getSize(mark), const Size.square(6));
      final dynamic markPainter = tester.widget<CustomPaint>(mark).painter;
      expect(markPainter.color, colors.fgCritical);

      final Text description = tester.widget<Text>(find.text('Description'));
      expect(description.style?.fontSize, 14);
      expect(description.style?.height, closeTo(19 / 14, 0.000001));
      expect(description.style?.color, colors.fgNeutralSubtle);

      final TextSpan current = _counterParts(tester)[0];
      final TextSpan max = _counterParts(tester)[1];
      expect(current.text, '0');
      expect(max.text, '/20');
      expect(current.style?.color, colors.fgNeutralSubtle);
      expect(max.style?.color, colors.fgNeutralSubtle);

      final Column column = tester.widget<Column>(
        find
            .descendant(
              of: find.byType(SeedField),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.spacing, 8);
      expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
      expect(column.mainAxisSize, MainAxisSize.min);

      final Rect fieldRect = tester.getRect(find.byType(SeedField));
      expect(
        tester.getTopLeft(find.text('Label')).dx - fieldRect.left,
        closeTo(2, 0.01),
      );
      expect(
        tester.getTopLeft(find.text('Description')).dx - fieldRect.left,
        closeTo(2, 0.01),
      );
      expect(
        tester.getTopRight(find.text('Action')).dx,
        closeTo(fieldRect.right - 2, 0.01),
      );
      expect(
        tester.getTopLeft(find.text('Action')).dx,
        greaterThan(tester.getTopRight(find.text('Label')).dx),
      );
    });

    testWidgets('supports bold labels, indicator only, and suffix only headers',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            label: 'Bold label',
            labelWeight: SeedTypography.bold,
            indicator: 'Optional',
          ),
        ),
      );
      final Text label = tester.widget<Text>(find.text('Bold label'));
      expect(label.style?.fontWeight, SeedTypography.bold);
      expect(_requiredIndicatorFinder(), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedField(
            headerSuffix: Text('Helper action'),
          ),
        ),
      );
      expect(find.text('Helper action'), findsOneWidget);
      final Rect fieldRect = tester.getRect(find.byType(SeedField));
      expect(
        tester.getTopRight(find.text('Helper action')).dx,
        closeTo(fieldRect.right - 2, 0.01),
      );

      await tester.pumpWidget(
        _host(
          const SeedField(
            showRequiredIndicator: true,
          ),
        ),
      );
      expect(_requiredIndicatorFinder(), findsOneWidget);
    });

    testWidgets('shows description normally and error only when invalid',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedField(
            description: 'Description',
            errorMessage: 'Error message',
          ),
        ),
      );
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Error message'), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedField(
            description: 'Description',
            errorMessage: 'Error message',
            invalid: true,
          ),
        ),
      );
      expect(find.text('Description'), findsNothing);
      expect(find.text('Error message'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
      final Text error = tester.widget<Text>(find.text('Error message'));
      expect(error.style?.fontSize, 14);
      expect(error.style?.height, closeTo(19 / 14, 0.000001));
      expect(error.style?.color, colors.fgCritical);
      final Icon errorIcon = tester.widget<Icon>(find.byIcon(Icons.error));
      expect(errorIcon.size, 16);
      expect(errorIcon.color, colors.fgCritical);
      final Semantics live = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere(
              (Semantics semantics) => semantics.properties.liveRegion == true);
      expect(live.properties.liveRegion, isTrue);
    });

    testWidgets('renders description icon slot with source color and size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            description: 'Description with icon',
            descriptionIcon: Icon(Icons.info_outline),
          ),
        ),
      );
      final IconThemeData iconTheme = tester
          .widget<IconTheme>(
            find
                .ancestor(
                  of: find.byIcon(Icons.info_outline),
                  matching: find.byType(IconTheme),
                )
                .first,
          )
          .data;
      expect(iconTheme.size, 16);
      expect(iconTheme.color, SeedColors.light.fgNeutralSubtle);
      expect(
        tester.getSize(find.byIcon(Icons.info_outline)),
        const Size(16, 16),
      );
    });

    testWidgets('updates character count colors for filled and invalid states',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedField(
            characterCount: 3,
            maxCharacterCount: 10,
          ),
        ),
      );
      TextSpan current = _counterParts(tester)[0];
      TextSpan max = _counterParts(tester)[1];
      expect(current.text, '3');
      expect(max.text, '/10');
      expect(current.style?.color, colors.fgNeutral);
      expect(max.style?.color, colors.fgNeutralSubtle);
      expect(current.style?.fontSize, 14);
      expect(current.style?.height, closeTo(19 / 14, 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedField(
            characterCount: 100,
            maxCharacterCount: 10,
            invalid: true,
          ),
        ),
      );
      current = _counterParts(tester)[0];
      max = _counterParts(tester)[1];
      expect(current.text, '100');
      expect(max.text, '/10');
      expect(current.style?.color, colors.fgCritical);
      expect(max.style?.color, colors.fgCritical);
    });

    testWidgets('aligns character count at the trailing footer edge',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            description: 'Description',
            characterCount: 3,
            maxCharacterCount: 10,
          ),
        ),
      );
      final Rect fieldRect = tester.getRect(find.byType(SeedField));
      final Finder counterFinder = find.byWidgetPredicate(
        (Widget widget) => widget is Text && widget.textSpan != null,
      );
      expect(
        tester.getTopRight(counterFinder).dx,
        closeTo(fieldRect.right - 2, 0.01),
      );
    });

    testWidgets('exposes disabled, readOnly, invalid, and semantic state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            label: 'Email',
            required: true,
            disabled: true,
            readOnly: true,
            invalid: true,
            semanticLabel: 'Email field',
            labelSemanticLabel: 'Email label',
            errorMessage: 'Required',
          ),
        ),
      );
      final Semantics fieldSemantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere((Semantics semantics) =>
              semantics.properties.label == 'Email field');
      expect(fieldSemantics.properties.enabled, isFalse);
      expect(fieldSemantics.properties.readOnly, isTrue);
      expect(fieldSemantics.properties.isRequired, isTrue);
      expect(
        fieldSemantics.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      expect(fieldSemantics.properties.label, 'Email field');
      final Semantics labelSemantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere((Semantics semantics) =>
              semantics.properties.label == 'Email label');
      expect(labelSemantics.properties.label, 'Email label');
    });

    testWidgets('uses dark theme tokens across field parts',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedField(
            label: 'Dark label',
            indicator: 'Optional',
            description: 'Dark description',
            characterCount: 2,
            maxCharacterCount: 8,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(
        tester.widget<Text>(find.text('Dark label')).style?.color,
        colors.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Optional')).style?.color,
        colors.fgNeutralSubtle,
      );
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        colors.fgNeutralSubtle,
      );
      expect(_counterParts(tester)[0].style?.color, colors.fgNeutral);
      expect(
        _counterParts(tester)[1].style?.color,
        colors.fgNeutralSubtle,
      );
    });

    testWidgets('rejects negative maxCharacterCount',
        (WidgetTester tester) async {
      expect(
        () => SeedField(maxCharacterCount: -1),
        throwsAssertionError,
      );
    });
  });

  group('SeedFieldLabel', () {
    testWidgets('renders required indicator and indicator text inline',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedFieldLabel(
            label: 'Label',
            showRequiredIndicator: true,
            indicator: 'Optional',
            semanticLabel: 'Field label',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Text label = tester.widget<Text>(find.text('Label'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.color, colors.fgNeutral);
      final Text indicator = tester.widget<Text>(find.text('Optional'));
      expect(indicator.style?.fontSize, 14);
      expect(indicator.style?.height, closeTo(22 / 14, 0.000001));
      expect(indicator.style?.color, colors.fgNeutralSubtle);
      expect(_requiredIndicatorFinder(), findsOneWidget);
      expect(tester.getSize(_requiredIndicatorFinder()), const Size.square(6));
      expect(
        tester.getTopLeft(find.text('Optional')).dx,
        greaterThan(tester.getTopRight(find.text('Label')).dx),
      );
      final Semantics semantics = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere((Semantics semantics) =>
              semantics.properties.label == 'Field label');
      expect(semantics.properties.label, 'Field label');
    });

    testWidgets('supports bold children and validates slot combinations',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedFieldLabel(
            labelWeight: SeedTypography.bold,
            child: Text('Custom label'),
          ),
        ),
      );
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom label'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 16);
      expect(style.style.fontWeight, SeedTypography.bold);
      expect(style.style.color, SeedColors.light.fgNeutral);
      expect(
        () => SeedFieldLabel(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
      expect(
        () => SeedFieldLabel(),
        throwsAssertionError,
      );
      expect(
        () => const SeedFieldLabel(indicator: 'Optional'),
        returnsNormally,
      );
    });
  });
}
