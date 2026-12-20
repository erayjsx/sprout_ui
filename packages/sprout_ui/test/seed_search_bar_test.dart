import 'dart:ui' show SemanticsInputType;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _inputRootKey =
    ValueKey<String>('seed_search_bar_input_root');
const ValueKey<String> _clearKey =
    ValueKey<String>('seed_search_bar_clear_button');
const ValueKey<String> _backKey =
    ValueKey<String>('seed_search_bar_back_button');
const ValueKey<String> _closeKey =
    ValueKey<String>('seed_search_bar_close_button');

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, child: child),
      ),
    ),
  );
}

Container _inputRoot(WidgetTester tester) {
  return tester.widget<Container>(find.byKey(_inputRootKey));
}

TextField _textField(WidgetTester tester) {
  return tester.widget<TextField>(find.byType(TextField));
}

Semantics _semanticsWithLabel(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .firstWhere((Semantics semantics) => semantics.properties.label == label);
}

void main() {
  group('SeedSearchBar', () {
    testWidgets('renders source-backed search input and close action',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSearchBar(
            placeholder: 'Search items',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.text('Search items'), findsOneWidget);
      expect(find.text('\uB2EB\uAE30'), findsOneWidget);
      expect(find.byKey(_closeKey), findsOneWidget);
      expect(find.byKey(_backKey), findsNothing);
      expect(find.byKey(_clearKey), findsNothing);
      expect(tester.getSize(find.byType(SeedSearchBar)), const Size(400, 56));

      final ColoredBox bar = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(SeedSearchBar),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(bar.color, colors.bgLayerFloating);

      final double closeWidth = tester.getSize(find.byKey(_closeKey)).width;
      expect(
        tester.getSize(find.byKey(_inputRootKey)),
        Size(400 - 12 - closeWidth, 44),
      );
      final Container inputRoot = _inputRoot(tester);
      expect(
        inputRoot.padding,
        const EdgeInsets.only(left: 16, right: 4),
      );
      final BoxDecoration decoration = inputRoot.decoration! as BoxDecoration;
      expect(decoration.color, colors.bgNeutralWeak);
      expect(decoration.borderRadius, BorderRadius.circular(10));

      final TextField field = _textField(tester);
      expect(field.decoration?.hintText, 'Search items');
      expect(field.decoration?.isCollapsed, isTrue);
      expect(field.decoration?.border, InputBorder.none);
      expect(field.style?.fontSize, 18);
      expect(field.style?.height, closeTo(24 / 18, 0.000001));
      expect(field.style?.fontWeight, SeedTypography.regular);
      expect(field.style?.color, colors.fgNeutral);
      expect(field.decoration?.hintStyle?.fontSize, 18);
      expect(field.decoration?.hintStyle?.height, closeTo(24 / 18, 0.000001));
      expect(field.decoration?.hintStyle?.color, colors.fgPlaceholder);
      expect(field.keyboardType, TextInputType.text);
      expect(field.textInputAction, TextInputAction.search);
      expect(field.maxLines, 1);
      expect(field.minLines, 1);
      expect(field.enabled, isTrue);
      expect(field.readOnly, isFalse);
      expect(_semanticsWithLabel(tester, '\uAC80\uC0C9').properties.label,
          '\uAC80\uC0C9');
      expect(_semanticsWithLabel(tester, '\uAC80\uC0C9').properties.inputType,
          SemanticsInputType.search);
    });

    testWidgets('shows clear button for input and preserves focus on clear',
        (WidgetTester tester) async {
      final TextEditingController controller = TextEditingController();
      final FocusNode focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      final List<String> changes = <String>[];
      final List<String> values = <String>[];
      int clears = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            controller: controller,
            focusNode: focusNode,
            placeholder: 'Search',
            onChanged: changes.add,
            onValueChange: values.add,
            onClear: () => clears++,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(find.byKey(_clearKey), findsNothing);

      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      expect(controller.text, 'hello');
      expect(changes, contains('hello'));
      expect(values, contains('hello'));
      expect(find.byKey(_clearKey), findsOneWidget);
      final SeedPressSurface clearSurface =
          tester.widget<SeedPressSurface>(find.byKey(_clearKey));
      expect(clearSurface.semanticLabel, '\uC9C0\uC6B0\uAE30');
      expect(clearSurface.padding, const EdgeInsets.all(12));
      expect(clearSurface.borderRadius, BorderRadius.circular(9999));
      expect(clearSurface.isButton, isTrue);
      final Icon clearIcon = tester.widget<Icon>(find.byIcon(Icons.cancel));
      expect(clearIcon.size, 20);
      expect(clearIcon.color, SeedColors.light.fgNeutralSubtle);

      await tester.tap(find.byKey(_clearKey));
      await tester.pump();
      expect(controller.text, '');
      expect(changes.last, '');
      expect(values.last, '');
      expect(clears, 1);
      expect(focusNode.hasFocus, isTrue);
      expect(find.byKey(_clearKey), findsNothing);
    });

    testWidgets('follows external controller changes and custom clear label',
        (WidgetTester tester) async {
      final TextEditingController controller =
          TextEditingController(text: 'Initial');
      addTearDown(controller.dispose);
      int clears = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            controller: controller,
            clearButtonLabel: 'Clear search',
            onClear: () => clears++,
          ),
        ),
      );
      expect(find.text('Initial'), findsOneWidget);
      expect(find.byKey(_clearKey), findsOneWidget);
      expect(
        tester.widget<SeedPressSurface>(find.byKey(_clearKey)).semanticLabel,
        'Clear search',
      );
      expect(
        _semanticsWithLabel(tester, 'Clear search').properties.button,
        isTrue,
      );

      controller.text = 'Updated';
      await tester.pump();
      expect(find.text('Updated'), findsOneWidget);
      expect(find.byKey(_clearKey), findsOneWidget);

      controller.clear();
      await tester.pump();
      expect(find.byKey(_clearKey), findsNothing);

      await tester.enterText(find.byType(TextField), 'Again');
      await tester.pump();
      await tester.tap(find.byKey(_clearKey));
      await tester.pump();
      expect(controller.text, '');
      expect(clears, 1);
    });

    testWidgets('submits on keyboard search action and blurs by default',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<String> submitted = <String>[];
      final List<String> submits = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            initialValue: 'query',
            focusNode: focusNode,
            onSubmitted: submitted.add,
            onSubmit: submits.add,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'query');
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(submitted, <String>['query']);
      expect(submits, <String>['query']);
      expect(focusNode.hasFocus, isFalse);

      final FocusNode keepFocusNode = FocusNode();
      addTearDown(keepFocusNode.dispose);
      final List<String> kept = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            key: const ValueKey<String>('keep-focus'),
            initialValue: 'keep',
            focusNode: keepFocusNode,
            blurOnSubmit: false,
            onSubmitted: kept.add,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'keep');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(kept, <String>['keep']);
      expect(keepFocusNode.hasFocus, isTrue);
    });

    testWidgets('supports back and close actions with customizable labels',
        (WidgetTester tester) async {
      int backs = 0;
      int closes = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            closeLabel: 'Cancel',
            onBack: () => backs++,
            onClose: () => closes++,
          ),
        ),
      );
      expect(find.byKey(_backKey), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      await tester.tap(find.byKey(_backKey));
      await tester.pump();
      expect(backs, 1);
      expect(closes, 0);
      await tester.tap(find.byKey(_closeKey));
      await tester.pump();
      expect(closes, 1);

      int bounds = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            key: const ValueKey<String>('show-back'),
            showBackButton: true,
            onBack: () => bounds++,
            onClose: () {},
          ),
        ),
      );
      expect(find.byKey(_backKey), findsOneWidget);
      await tester.tap(find.byKey(_backKey));
      await tester.pump();
      expect(bounds, 1);
      final Semantics backSemantics =
          _semanticsWithLabel(tester, '\uB4A4\uB85C');
      expect(backSemantics.properties.button, isTrue);

      await tester.pumpWidget(
        _host(
          const SeedSearchBar(
            key: ValueKey<String>('hidden-back'),
            showBackButton: false,
          ),
        ),
      );
      expect(find.byKey(_backKey), findsNothing);
      expect(find.byKey(_closeKey), findsOneWidget);
    });

    testWidgets('blocks input and hides clear in disabled and readOnly states',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            initialValue: 'Disabled value',
            focusNode: focusNode,
            enabled: false,
            placeholder: 'Disabled placeholder',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(_textField(tester).enabled, isFalse);
      expect(find.byKey(_clearKey), findsNothing);
      expect(
        _textField(tester).style?.color,
        colors.fgDisabled,
      );
      expect(
        _textField(tester).decoration?.hintStyle?.color,
        colors.fgDisabled,
      );
      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);

      final FocusNode readOnlyFocus = FocusNode();
      addTearDown(readOnlyFocus.dispose);
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            key: const ValueKey<String>('readonly'),
            initialValue: 'Read only value',
            focusNode: readOnlyFocus,
            readOnly: true,
          ),
        ),
      );
      expect(_textField(tester).readOnly, isTrue);
      expect(find.byKey(_clearKey), findsNothing);
      expect(_textField(tester).style?.color, colors.fgNeutral);
    });

    testWidgets('applies maxLength and custom input options',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSearchBar(
            maxLength: 5,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
          ),
        ),
      );
      final TextField field = _textField(tester);
      expect(field.maxLength, isNull);
      expect(field.inputFormatters, isNotNull);
      expect(field.inputFormatters, hasLength(1));
      expect(field.keyboardType, TextInputType.number);
      expect(field.textInputAction, TextInputAction.done);
      expect(field.textCapitalization, TextCapitalization.characters);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      await tester.enterText(find.byType(TextField), '123456789');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '12345',
      );
    });

    testWidgets('keeps focus on outside taps and exposes custom semantics',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      int outsideCalls = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            focusNode: focusNode,
            semanticLabel: 'Search products',
            clearButtonLabel: 'Clear products',
            initialValue: 'abc',
            onTapOutside: (PointerDownEvent event) => outsideCalls++,
          ),
        ),
      );
      expect(
        _semanticsWithLabel(tester, 'Search products').properties.label,
        'Search products',
      );
      expect(
        _semanticsWithLabel(tester, 'Clear products').properties.button,
        isTrue,
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      await tester.tapAt(const Offset(700, 500));
      await tester.pump();
      expect(outsideCalls, 1);
      expect(focusNode.hasFocus, isTrue);

      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            key: const ValueKey<String>('default-outside'),
            focusNode: focusNode,
            initialValue: 'abc',
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.tapAt(const Offset(700, 500));
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('keyboard clear moves focus to the input',
        (WidgetTester tester) async {
      final TextEditingController controller =
          TextEditingController(text: 'abc');
      final FocusNode focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      int clears = 0;
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            controller: controller,
            focusNode: focusNode,
            onClear: () => clears++,
          ),
        ),
      );
      await tester.pump();
      final SeedPressSurface clearSurface =
          tester.widget<SeedPressSurface>(find.byKey(_clearKey));
      clearSurface.focusNode!.requestFocus();
      await tester.pump();
      expect(clearSurface.focusNode!.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(clears, 1);
      expect(controller.text, '');
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('pointer clear does not focus an unfocused input',
        (WidgetTester tester) async {
      final TextEditingController controller =
          TextEditingController(text: 'abc');
      final FocusNode focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedSearchBar(
            controller: controller,
            focusNode: focusNode,
          ),
        ),
      );
      expect(focusNode.hasFocus, isFalse);
      await tester.tap(find.byKey(_clearKey));
      await tester.pump();
      expect(controller.text, '');
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('uses dark theme tokens across bar and input parts',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSearchBar(
            placeholder: 'Dark search',
            initialValue: 'Dark value',
            showBackButton: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      final BoxDecoration decoration =
          _inputRoot(tester).decoration! as BoxDecoration;
      expect(decoration.color, colors.bgNeutralWeak);
      expect(_textField(tester).style?.color, colors.fgNeutral);
      expect(
        _textField(tester).decoration?.hintStyle?.color,
        colors.fgPlaceholder,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.cancel)).color,
        colors.fgNeutralSubtle,
      );
      final ColoredBox bar = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(SeedSearchBar),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(bar.color, colors.bgLayerFloating);
      final IconThemeData backTheme = tester
          .widget<IconTheme>(
            find
                .ancestor(
                  of: find.byIcon(Icons.chevron_left),
                  matching: find.byType(IconTheme),
                )
                .first,
          )
          .data;
      expect(backTheme.color, colors.fgNeutral);
    });
  });
}
