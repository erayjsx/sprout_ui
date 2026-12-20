# sprout_ui

A Flutter port of design system visual language, design tokens, widgets, and touch feedback.

## Features

- 53 reusable widgets built with design tokens instead of hard-coded values.
- `SeedColors`, `SeedPalette`, `SeedRadii`, `SeedTypography`, `SeedMotion`, and `SeedHaptics`.
- Light and dark themes generated with `SeedTheme.light()` and `SeedTheme.dark()`.
- Keyboard-only focus rings, semantic labels, reduced-motion support, and touch feedback.
- An interactive showcase application in the `example/` directory.

## Installation

```sh
flutter pub add sprout_ui
```

## Usage

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

void main() {
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: SeedTheme.light(),
      darkTheme: SeedTheme.dark(),
      home: Scaffold(
        appBar: SeedAppBar(title: 'Sprout UI'),
        body: Center(
          child: SeedButton(
            label: 'Get started',
            onPressed: () {},
          ),
        ),
      ),
    );
  }
}
```

### Customize the brand color

The default brand tokens follow design system carrot orange. Override the brand semantic tokens to use another palette, for example design system blue:

```dart
final SeedColors colors = SeedColors.light.copyWith(
  fgBrand: SeedPalette.light.blue700,
  fgBrandContrast: SeedPalette.light.blue900,
  bgBrandSolid: SeedPalette.light.blue700,
  bgBrandSolidPressed: SeedPalette.light.blue800,
  bgBrandWeak: SeedPalette.light.blue100,
  bgBrandWeakPressed: SeedPalette.light.blue200,
  strokeBrandSolid: SeedPalette.light.blue800,
  strokeBrandWeak: SeedPalette.light.blue300,
);

final ThemeData theme = SeedTheme.light(colors: colors);
```

Widgets read colors from `BuildContext` using `context.seedColors`, `context.seedPalette`, `context.seedRadii`, and `context.seedTypography`.

## License

MIT
