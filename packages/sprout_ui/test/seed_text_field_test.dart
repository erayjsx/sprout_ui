import 'package:flutter/services.dart'
    show AutofillHints, FilteringTextInputFormatter, TextInputFormatter;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _frameKey =
    ValueKey<String>('seed_text_field_input_frame');
const ValueKey<String> _overlayKey =
    ValueKey<String>('seed_text_field_border_overlay');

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

Container _frame(WidgetTester tester) {
  return tester.widget<Container>(find.byKey(_frameKey));
}

BoxDecoration _frameDecoration(WidgetTester tester) {
  return _frame(tester).decoration! as BoxDecoration;
}

BoxDecoration _frameBorderDecoration(WidgetTester tester) {
  return _frame(tester).foregroundDecoration! as BoxDecoration;
}

AnimatedContainer _overlay(WidgetTester tester) {
  return tester.widget<AnimatedContainer>(find.byKey(_overlayKey));
}

BoxDecoration _overlayDecoration(WidgetTester tester) {
  return _overlay(tester).decoration! as BoxDecoration;
}

Border _borderOf(BoxDecoration decoration) {
  return decoration.border! as Border;
}

EditableText _editable(WidgetTester tester) {
  return tester.widget<EditableText>(find.byType(EditableText));
}

TextField _textField(WidgetTester tester) {
  return tester.widget<TextField>(find.byType(TextField));
}

Text _counterText(WidgetTester tester) {
  return tester.widget<Text>(
    find.byWidgetPredicate(
      (Widget widget) => widget is Text && widget.textSpan != null,
    ),
  );
}

TextSpan _counterRoot(WidgetTester tester) {
  return _counterText(tester).textSpan! as TextSpan;
}

TextSpan _counterCurrent(WidgetTester tester) {
  return _counterRoot(tester).children![0] as TextSpan;
}

TextSpan _counterMax(WidgetTester tester) {
  return _counterRoot(tester).children![1] as TextSpan;
}

IconThemeData _slotIconTheme(
  WidgetTester tester,
  Finder iconFinder, {
  required double size,
  required Color color,
}) {
  final Iterable<IconTheme> themes = tester.widgetList<IconTheme>(
    find.ancestor(of: iconFinder, matching: find.byType(IconTheme)),
  );
  return themes
      .firstWhere(
        (IconTheme theme) =>
            theme.data.size == size && theme.data.color == color,
      )
      .data;
}

Semantics _clearButtonSemantics(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(
        find.ancestor(
          of: find.byIcon(Icons.cancel),
          matching: find.byType(Semantics),
        ),
      )
      .firstWhere((Semantics semantics) => semantics.properties.label == label);
}

void main() {
  testWidgets('renders label, placeholder, description and default styles',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          label: 'Label',
          placeholder: 'Placeholder',
          description: 'Description',
        ),
      ),
    );

    final SeedColors colors = SeedColors.light;
    expect(find.text('Label'), findsOneWidget);
    expect(find.text('Placeholder'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);

    final Text label = tester.widget<Text>(find.text('Label'));
    expect(label.style?.fontSize, 16);
    expect(label.style?.fontWeight, SeedTypography.medium);
    expect(label.style?.height, 22 / 16);
    expect(label.style?.color, colors.fgNeutral);

    final Text placeholder = tester.widget<Text>(find.text('Placeholder'));
    expect(placeholder.style?.fontSize, 16);
    expect(placeholder.style?.height, 22 / 16);
    expect(placeholder.style?.color, colors.fgPlaceholder);

    final Text description = tester.widget<Text>(find.text('Description'));
    expect(description.style?.fontSize, 14);
    expect(description.style?.height, 19 / 14);
    expect(description.style?.color, colors.fgNeutralSubtle);

    final Column column = tester.widget<Column>(
      find
          .descendant(
            of: find.byType(SeedTextField),
            matching: find.byType(Column),
          )
          .first,
    );
    expect(column.spacing, 8);
    expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
    expect(column.mainAxisSize, MainAxisSize.min);
  });

  testWidgets('renders label weight, indicator text and required indicator',
      (WidgetTester tester) async {
    final Finder indicatorFinder = find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint &&
          widget.painter != null &&
          widget.painter.runtimeType
              .toString()
              .contains('SeedRequiredIndicatorPainter'),
    );

    await tester.pumpWidget(_host(const SeedTextField(label: 'Label')));
    expect(indicatorFinder, findsNothing);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          label: 'Label',
          labelWeight: SeedTypography.bold,
          showRequiredIndicator: true,
          indicator: 'Optional',
        ),
      ),
    );

    final SeedColors colors = SeedColors.light;
    final Text label = tester.widget<Text>(find.text('Label'));
    expect(label.style?.fontWeight, SeedTypography.bold);

    final Text indicator = tester.widget<Text>(find.text('Optional'));
    expect(indicator.style?.fontSize, 14);
    expect(indicator.style?.height, 22 / 14);
    expect(indicator.style?.color, colors.fgNeutralSubtle);

    expect(indicatorFinder, findsOneWidget);
    expect(tester.getSize(indicatorFinder), const Size.square(6));
  });

  testWidgets('scales required indicator and disables overlay motion',
      (WidgetTester tester) async {
    final Finder indicatorFinder = find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint &&
          widget.painter != null &&
          widget.painter.runtimeType
              .toString()
              .contains('SeedRequiredIndicatorPainter'),
    );
    await tester.pumpWidget(
      _host(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const SeedTextField(
            label: 'Label',
            showRequiredIndicator: true,
          ),
        ),
      ),
    );
    expect(tester.getSize(indicatorFinder), const Size.square(9));
    await tester.pumpWidget(
      _host(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SeedTextField(label: 'Reduced'),
        ),
      ),
    );
    expect(_overlay(tester).duration, Duration.zero);
  });

  testWidgets('renders description and error footer states',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          description: 'Description',
          errorMessage: 'Error message',
        ),
      ),
    );
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Error message'), findsNothing);
    expect(find.byIcon(Icons.error), findsNothing);
    expect(
      tester.widget<Text>(find.text('Description')).style?.color,
      SeedColors.light.fgNeutralSubtle,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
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
    expect(error.style?.height, 19 / 14);
    expect(error.style?.color, SeedColors.light.fgCritical);
    final Icon errorIcon = tester.widget<Icon>(find.byIcon(Icons.error));
    expect(errorIcon.size, 16);
    expect(errorIcon.color, SeedColors.light.fgCritical);
  });

  testWidgets('applies focus overlay tokens and animation',
      (WidgetTester tester) async {
    final FocusNode focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_host(SeedTextField(focusNode: focusNode)));

    final AnimatedContainer overlay = _overlay(tester);
    expect(overlay.duration, SeedMotion.d2);
    expect(overlay.curve, SeedMotion.easing);
    expect(
        _borderOf(_overlayDecoration(tester)).bottom.color, Colors.transparent);
    expect(_borderOf(_overlayDecoration(tester)).bottom.width, 2);
    expect(_borderOf(_frameBorderDecoration(tester)).bottom.color,
        SeedColors.light.strokeNeutralWeak);
    expect(_borderOf(_frameBorderDecoration(tester)).bottom.width, 1);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      SeedColors.light.strokeNeutralContrast,
    );
    expect(_borderOf(_overlayDecoration(tester)).bottom.width, 2);

    focusNode.unfocus();
    await tester.pump();
    expect(
        _borderOf(_overlayDecoration(tester)).bottom.color, Colors.transparent);
  });

  testWidgets('invalid state uses critical overlay on outline and underline',
      (WidgetTester tester) async {
    final FocusNode focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          focusNode: focusNode,
          invalid: true,
          errorMessage: 'Required',
        ),
      ),
    );

    expect(
      _borderOf(_frameBorderDecoration(tester)).bottom.color,
      SeedColors.light.strokeNeutralWeak,
    );
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      SeedColors.light.strokeCriticalSolid,
    );
    expect(_borderOf(_overlayDecoration(tester)).bottom.width, 2);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      SeedColors.light.strokeCriticalSolid,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          variant: SeedTextFieldVariant.underline,
          invalid: true,
        ),
      ),
    );
    final Border overlayBorder = _borderOf(_overlayDecoration(tester));
    expect(overlayBorder.bottom.color, SeedColors.light.strokeCriticalSolid);
    expect(overlayBorder.bottom.width, 2);
    expect(overlayBorder.top.style, BorderStyle.none);
  });

  testWidgets('disabled state applies disabled colors across variants',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          enabled: false,
          label: 'Label',
          placeholder: 'Placeholder',
          prefix: 'Prefix',
          suffix: 'Suffix',
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('prefix_icon')),
          suffixIcon:
              Icon(Icons.more_horiz, key: ValueKey<String>('suffix_icon')),
        ),
      ),
    );

    final SeedColors colors = SeedColors.light;
    expect(_textField(tester).enabled, isFalse);
    expect(
      tester.widget<Text>(find.text('Placeholder')).style?.color,
      colors.fgDisabled,
    );
    expect(
      tester.widget<Text>(find.text('Prefix')).style?.color,
      colors.fgDisabled,
    );
    expect(
      tester.widget<Text>(find.text('Suffix')).style?.color,
      colors.fgDisabled,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('prefix_icon')),
        size: 20,
        color: colors.fgDisabled,
      ).color,
      colors.fgDisabled,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('suffix_icon')),
        size: 20,
        color: colors.fgDisabled,
      ).color,
      colors.fgDisabled,
    );
    expect(_frameDecoration(tester).color, colors.bgDisabled);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          enabled: false,
          initialValue: 'Initial',
          variant: SeedTextFieldVariant.underline,
        ),
      ),
    );
    expect(_editable(tester).style.color, colors.fgDisabled);
    expect(_frameDecoration(tester).color, Colors.transparent);
  });

  testWidgets('readOnly state applies variant-specific colors and no focus',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          readOnly: true,
          initialValue: 'Value',
          showClearButton: true,
        ),
      ),
    );
    final SeedColors colors = SeedColors.light;
    expect(_textField(tester).readOnly, isTrue);
    expect(_editable(tester).style.color, colors.fgNeutral);
    expect(_frameDecoration(tester).color, colors.bgDisabled);
    expect(find.byIcon(Icons.cancel), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      Colors.transparent,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          readOnly: true,
          variant: SeedTextFieldVariant.underline,
          initialValue: 'Value',
        ),
      ),
    );
    expect(_editable(tester).style.color, colors.fgNeutralMuted);
    expect(_frameDecoration(tester).color, Colors.transparent);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          readOnly: true,
          variant: SeedTextFieldVariant.underline,
          placeholder: 'Placeholder',
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Placeholder')).style?.color,
      colors.fgNeutralMuted,
    );
  });

  testWidgets('renders prefix and suffix text and icons with slot styles',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          prefix: 'Prefix',
          suffix: 'Suffix',
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('prefix_icon')),
          suffixIcon:
              Icon(Icons.more_horiz, key: ValueKey<String>('suffix_icon')),
        ),
      ),
    );

    final SeedColors colors = SeedColors.light;
    final Text prefix = tester.widget<Text>(find.text('Prefix'));
    final Text suffix = tester.widget<Text>(find.text('Suffix'));
    expect(prefix.style?.color, colors.fgNeutralSubtle);
    expect(prefix.style?.fontSize, 16);
    expect(suffix.style?.color, colors.fgNeutralSubtle);
    expect(suffix.style?.fontSize, 16);

    final Finder prefixIcon = find.byKey(const ValueKey<String>('prefix_icon'));
    final Finder suffixIcon = find.byKey(const ValueKey<String>('suffix_icon'));
    expect(
      _slotIconTheme(
        tester,
        prefixIcon,
        size: 20,
        color: colors.fgNeutralMuted,
      ).color,
      colors.fgNeutralMuted,
    );
    expect(
      _slotIconTheme(
        tester,
        suffixIcon,
        size: 20,
        color: colors.fgNeutralMuted,
      ).color,
      colors.fgNeutralMuted,
    );
    expect(tester.getSize(prefixIcon), const Size.square(20));
    expect(tester.getSize(suffixIcon), const Size.square(20));
    expect(tester.getTopLeft(prefixIcon).dx,
        lessThan(tester.getTopLeft(find.text('Prefix')).dx));
    expect(tester.getTopLeft(find.text('Prefix')).dx,
        lessThan(tester.getTopLeft(find.byType(TextField)).dx));
    expect(tester.getTopLeft(find.byType(TextField)).dx,
        lessThan(tester.getTopLeft(find.text('Suffix')).dx));
    expect(tester.getTopLeft(find.text('Suffix')).dx,
        lessThan(tester.getTopLeft(suffixIcon).dx));
  });

  testWidgets('clear button visibility, semantics and clear behavior',
      (WidgetTester tester) async {
    final TextEditingController controller =
        TextEditingController(text: 'Hello');
    addTearDown(controller.dispose);
    final FocusNode focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    final List<String> changes = <String>[];
    int clearCount = 0;

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          focusNode: focusNode,
          showClearButton: true,
          onChanged: changes.add,
          onClear: () => clearCount++,
        ),
      ),
    );

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    final Icon clearIcon = tester.widget<Icon>(find.byIcon(Icons.cancel));
    expect(clearIcon.size, 22);
    expect(clearIcon.color, SeedColors.light.fgNeutralSubtle);
    final Semantics defaultSemantics =
        _clearButtonSemantics(tester, '\uC9C0\uC6B0\uAE30');
    expect(defaultSemantics.properties.button, isTrue);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.byIcon(Icons.cancel));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changes, <String>['']);
    expect(clearCount, 1);
    expect(focusNode.hasFocus, isTrue);
    expect(find.byIcon(Icons.cancel), findsNothing);

    await tester.enterText(find.byType(TextField), 'Again');
    await tester.pump();
    expect(find.byIcon(Icons.cancel), findsOneWidget);
  });

  testWidgets('clear button hidden when empty, disabled or readOnly',
      (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          showClearButton: true,
        ),
      ),
    );
    expect(find.byIcon(Icons.cancel), findsNothing);

    await tester.enterText(find.byType(TextField), 'Text');
    await tester.pump();
    expect(find.byIcon(Icons.cancel), findsOneWidget);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          initialValue: 'Text',
          showClearButton: true,
          enabled: false,
        ),
      ),
    );
    expect(find.byIcon(Icons.cancel), findsNothing);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          initialValue: 'Text',
          showClearButton: true,
          readOnly: true,
        ),
      ),
    );
    expect(find.byIcon(Icons.cancel), findsNothing);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          initialValue: 'Text',
          showClearButton: false,
        ),
      ),
    );
    expect(find.byIcon(Icons.cancel), findsNothing);
  });

  testWidgets('clear button supports custom semantic label and metric sizes',
      (WidgetTester tester) async {
    final TextEditingController controller =
        TextEditingController(text: 'Value');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          showClearButton: true,
          clearButtonSemanticLabel: 'Clear input',
          size: SeedTextFieldSize.medium,
        ),
      ),
    );
    expect(
        _clearButtonSemantics(tester, 'Clear input').properties.button, isTrue);
    expect(tester.widget<Icon>(find.byIcon(Icons.cancel)).size, 18);

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          showClearButton: true,
          variant: SeedTextFieldVariant.underline,
          size: SeedTextFieldSize.large,
        ),
      ),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.cancel)).size, 22);

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          showClearButton: true,
          variant: SeedTextFieldVariant.underline,
          size: SeedTextFieldSize.medium,
        ),
      ),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.cancel)).size, 18);
  });

  testWidgets('character counter renders counts and state colors',
      (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController(text: 'abc');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          maxLength: 10,
        ),
      ),
    );

    final SeedColors colors = SeedColors.light;
    expect(_counterRoot(tester).toPlainText(), '3/10');
    expect(_counterCurrent(tester).text, '3');
    expect(_counterMax(tester).text, '/10');
    expect(_counterCurrent(tester).style?.color, colors.fgNeutral);
    expect(_counterMax(tester).style?.color, colors.fgNeutralSubtle);
    expect(_counterCurrent(tester).style?.fontSize, 14);

    final TextEditingController emptyController = TextEditingController();
    addTearDown(emptyController.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: emptyController,
          maxLength: 10,
        ),
      ),
    );
    expect(_counterCurrent(tester).style?.color, colors.fgNeutralSubtle);
    expect(_counterMax(tester).style?.color, colors.fgNeutralSubtle);

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          maxLength: 10,
          invalid: true,
          errorMessage: 'Too long',
        ),
      ),
    );
    expect(_counterRoot(tester).toPlainText(), '3/10');
    expect(_counterCurrent(tester).style?.color, colors.fgCritical);
    expect(_counterMax(tester).style?.color, colors.fgCritical);
    expect(find.text('Too long'), findsOneWidget);
    expect(find.byIcon(Icons.error), findsOneWidget);
  });

  testWidgets('character counter hiding and maxLength enforcement',
      (WidgetTester tester) async {
    final Finder counterFinder = find.byWidgetPredicate(
      (Widget widget) => widget is Text && widget.textSpan != null,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          initialValue: 'ab',
          maxLength: 4,
          hideCharacterCount: true,
        ),
      ),
    );
    expect(counterFinder, findsNothing);
    expect(_editable(tester).controller.text, 'ab');

    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          maxLength: 4,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abcdef');
    await tester.pump();
    expect(controller.text, 'abcd');
    expect(_counterRoot(tester).toPlainText(), '4/4');
  });

  testWidgets('controller, onChanged, onSubmitted and initialValue',
      (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    final List<String> changes = <String>[];
    String? submitted;

    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          onChanged: changes.add,
          onSubmitted: (String value) => submitted = value,
          textInputAction: TextInputAction.done,
        ),
      ),
    );

    expect(controller.text, isEmpty);
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    expect(controller.text, 'hello');
    expect(changes, <String>['hello']);
    expect(_editable(tester).style.color, SeedColors.light.fgNeutral);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, 'hello');

    await tester.pumpWidget(
      _host(const SeedTextField(initialValue: 'Initial')),
    );
    expect(_editable(tester).controller.text, 'Initial');
  });

  testWidgets('inputFormatters combine with maxLength formatter',
      (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          maxLength: 3,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'a1b2c3d4');
    await tester.pump();
    expect(controller.text, '123');
    expect(_counterRoot(tester).toPlainText(), '3/3');
  });

  testWidgets(
      'keyboard, obscure, autofill, alignment and callback pass-through',
      (WidgetTester tester) async {
    final ScrollPhysics physics = const NeverScrollableScrollPhysics();
    bool tapped = false;

    await tester.pumpWidget(
      _host(
        SeedTextField(
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const <String>[AutofillHints.email],
          textAlign: TextAlign.center,
          cursorColor: Colors.red,
          scrollPhysics: physics,
          onTap: () => tapped = true,
        ),
      ),
    );

    final TextField field = _textField(tester);
    expect(field.keyboardType, TextInputType.emailAddress);
    expect(field.textInputAction, TextInputAction.next);
    expect(field.textCapitalization, TextCapitalization.words);
    expect(field.obscureText, isTrue);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    expect(field.autofillHints, const <String>[AutofillHints.email]);
    expect(field.textAlign, TextAlign.center);
    expect(field.cursorColor, Colors.red);
    expect(field.scrollPhysics, physics);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tapped, isTrue);

    expect(
      () => SeedTextField(obscureText: true, multiline: true),
      throwsAssertionError,
    );
  });

  testWidgets('autofocus and external focusNode drive focus overlay',
      (WidgetTester tester) async {
    final FocusNode focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          focusNode: focusNode,
          autofocus: true,
        ),
      ),
    );
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      SeedColors.light.strokeNeutralContrast,
    );

    focusNode.unfocus();
    await tester.pump();
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      Colors.transparent,
    );
    focusNode.requestFocus();
    await tester.pump();
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      SeedColors.light.strokeNeutralContrast,
    );
  });

  testWidgets('multiline derives field configuration and default keyboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          multiline: true,
          minLines: 3,
          maxLines: 5,
        ),
      ),
    );
    TextField field = _textField(tester);
    expect(field.maxLines, 5);
    expect(field.minLines, 3);
    expect(field.keyboardType, TextInputType.multiline);
    expect(field.obscureText, isFalse);
    expect(tester.getSize(find.byKey(_frameKey)).height, 94);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          multiline: true,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
    field = _textField(tester);
    expect(field.maxLines, isNull);
    expect(field.minLines, isNull);
    expect(field.keyboardType, TextInputType.emailAddress);
    expect(field.textInputAction, TextInputAction.done);
    expect(tester.getSize(find.byKey(_frameKey)).height, 94);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          maxLines: 1,
          minLines: 1,
          keyboardType: TextInputType.phone,
        ),
      ),
    );
    field = _textField(tester);
    expect(field.maxLines, 1);
    expect(field.minLines, isNull);
    expect(field.keyboardType, TextInputType.phone);
    expect(tester.getSize(find.byKey(_frameKey)).height, 52);

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          maxLines: 4,
        ),
      ),
    );
    field = _textField(tester);
    expect(field.maxLines, 4);
    expect(field.minLines, 1);
    expect(field.keyboardType, TextInputType.multiline);
    expect(tester.getSize(find.byKey(_frameKey)).height, 94);
  });

  testWidgets('outline large and medium metrics match source tokens',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
        ),
      ),
    );
    BoxDecoration decoration = _frameDecoration(tester);
    Border border = _borderOf(_frameBorderDecoration(tester));
    expect(tester.getSize(find.byKey(_frameKey)).height, 52);
    expect(_frame(tester).padding, const EdgeInsets.symmetric(horizontal: 16));
    expect(decoration.borderRadius, BorderRadius.circular(12));
    expect(border.top.color, SeedColors.light.strokeNeutralWeak);
    expect(border.top.width, 1);
    expect(_editable(tester).style.fontSize, 16);
    expect(_editable(tester).style.height, 22 / 16);
    expect(_editable(tester).style.fontWeight, SeedTypography.regular);
    expect(
      tester
          .widget<Row>(
            find
                .descendant(
                  of: find.byKey(_frameKey),
                  matching: find.byType(Row),
                )
                .first,
          )
          .spacing,
      10,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 20,
        color: SeedColors.light.fgNeutralMuted,
      ).size,
      20,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          size: SeedTextFieldSize.medium,
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
        ),
      ),
    );
    decoration = _frameDecoration(tester);
    border = _borderOf(_frameBorderDecoration(tester));
    expect(tester.getSize(find.byKey(_frameKey)).height, 40);
    expect(_frame(tester).padding, const EdgeInsets.symmetric(horizontal: 14));
    expect(decoration.borderRadius, BorderRadius.circular(8));
    expect(border.top.color, SeedColors.light.strokeNeutralWeak);
    expect(border.top.width, 1);
    expect(_editable(tester).style.fontSize, 14);
    expect(_editable(tester).style.height, 19 / 14);
    expect(
      tester
          .widget<Row>(
            find
                .descendant(
                  of: find.byKey(_frameKey),
                  matching: find.byType(Row),
                )
                .first,
          )
          .spacing,
      8,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 16,
        color: SeedColors.light.fgNeutralMuted,
      ).size,
      16,
    );
  });

  testWidgets('underline large and medium metrics match source tokens',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          variant: SeedTextFieldVariant.underline,
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
        ),
      ),
    );
    BoxDecoration decoration = _frameDecoration(tester);
    Border border = _borderOf(_frameBorderDecoration(tester));
    expect(tester.getSize(find.byKey(_frameKey)).height, 40);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
    );
    expect(decoration.color, Colors.transparent);
    expect(decoration.borderRadius, isNull);
    expect(border.bottom.color, SeedColors.light.strokeNeutralWeak);
    expect(border.bottom.width, 1);
    expect(border.top.style, BorderStyle.none);
    expect(_editable(tester).style.fontSize, 18);
    expect(_editable(tester).style.height, 24 / 18);
    expect(
      tester
          .widget<Row>(
            find
                .descendant(
                  of: find.byKey(_frameKey),
                  matching: find.byType(Row),
                )
                .first,
          )
          .spacing,
      10,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 24,
        color: SeedColors.light.fgNeutralMuted,
      ).size,
      24,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          variant: SeedTextFieldVariant.underline,
          size: SeedTextFieldSize.medium,
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
        ),
      ),
    );
    decoration = _frameDecoration(tester);
    border = _borderOf(_frameBorderDecoration(tester));
    expect(tester.getSize(find.byKey(_frameKey)).height, 34);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
    );
    expect(decoration.color, Colors.transparent);
    expect(decoration.borderRadius, isNull);
    expect(border.bottom.color, SeedColors.light.strokeNeutralWeak);
    expect(border.bottom.width, 1);
    expect(_editable(tester).style.fontSize, 16);
    expect(_editable(tester).style.height, 22 / 16);
    expect(
      tester
          .widget<Row>(
            find
                .descendant(
                  of: find.byKey(_frameKey),
                  matching: find.byType(Row),
                )
                .first,
          )
          .spacing,
      8,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 20,
        color: SeedColors.light.fgNeutralMuted,
      ).size,
      20,
    );
  });

  testWidgets('multiline variant and size heights and padding match source',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          multiline: true,
          size: SeedTextFieldSize.medium,
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_frameKey)).height, 82);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          multiline: true,
          variant: SeedTextFieldVariant.underline,
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_frameKey)).height, 94);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          multiline: true,
          variant: SeedTextFieldVariant.underline,
          size: SeedTextFieldSize.medium,
        ),
      ),
    );
    expect(tester.getSize(find.byKey(_frameKey)).height, 82);
    expect(
      _frame(tester).padding,
      const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
    );
  });

  testWidgets('dark theme resolves dark tokens across field states',
      (WidgetTester tester) async {
    final TextEditingController controller =
        TextEditingController(text: 'Value');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        SeedTextField(
          controller: controller,
          label: 'Label',
          description: 'Description',
          prefix: 'Prefix',
          suffix: 'Suffix',
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
          showClearButton: true,
          maxLength: 10,
        ),
        theme: SeedTheme.dark(),
      ),
    );

    final SeedColors colors = SeedColors.dark;
    expect(_editable(tester).style.color, colors.fgNeutral);
    expect(
        tester.widget<Text>(find.text('Label')).style?.color, colors.fgNeutral);
    expect(
      tester.widget<Text>(find.text('Description')).style?.color,
      colors.fgNeutralSubtle,
    );
    expect(
      tester.widget<Text>(find.text('Prefix')).style?.color,
      colors.fgNeutralSubtle,
    );
    expect(
      tester.widget<Text>(find.text('Suffix')).style?.color,
      colors.fgNeutralSubtle,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 20,
        color: SeedColors.dark.fgNeutralMuted,
      ).color,
      colors.fgNeutralMuted,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.cancel)).color,
      colors.fgNeutralSubtle,
    );
    expect(_borderOf(_frameBorderDecoration(tester)).top.color,
        colors.strokeNeutralWeak);
    expect(_counterCurrent(tester).style?.color, colors.fgNeutral);
    expect(_counterMax(tester).style?.color, colors.fgNeutralSubtle);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      colors.strokeNeutralContrast,
    );

    await tester.pumpWidget(
      _host(
        const SeedTextField(
          initialValue: 'Value',
          invalid: true,
          errorMessage: 'Error',
        ),
        theme: SeedTheme.dark(),
      ),
    );
    expect(
      _borderOf(_overlayDecoration(tester)).bottom.color,
      colors.strokeCriticalSolid,
    );
    expect(
      tester.widget<Text>(find.text('Error')).style?.color,
      colors.fgCritical,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.error)).color,
      colors.fgCritical,
    );
  });

  testWidgets('placeholder and icons use dark theme disabled colors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          enabled: false,
          placeholder: 'Placeholder',
          prefixIcon: Icon(Icons.search, key: ValueKey<String>('icon')),
        ),
        theme: SeedTheme.dark(),
      ),
    );
    final SeedColors colors = SeedColors.dark;
    expect(
      tester.widget<Text>(find.text('Placeholder')).style?.color,
      colors.fgDisabled,
    );
    expect(
      _slotIconTheme(
        tester,
        find.byKey(const ValueKey<String>('icon')),
        size: 20,
        color: colors.fgDisabled,
      ).color,
      colors.fgDisabled,
    );
    expect(_frameDecoration(tester).color, colors.bgDisabled);
  });

  testWidgets('semanticsLabel overrides label and falls back to label',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SeedTextField(
          label: 'Email',
          semanticsLabel: 'Email input',
        ),
      ),
    );
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((Semantics semantics) =>
              semantics.properties.label == 'Email input')
          .length,
      1,
    );

    await tester.pumpWidget(
      _host(const SeedTextField(label: 'Email')),
    );
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where(
            (Semantics semantics) => semantics.properties.label == 'Email',
          )
          .length,
      greaterThanOrEqualTo(1),
    );
  });
}
