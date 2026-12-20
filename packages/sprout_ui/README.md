<img src="assets/sprout_ui_banner.png" alt="sprout_ui" width="100%">

# sprout_ui

A token-driven Flutter UI library with a complete design language, reusable widgets, and touch feedback.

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

The default brand tokens use an orange accent palette. Override the brand semantic tokens to use the `sprout_ui` banner primary color (`#075FFF`) and its supporting tones:

```dart
final SeedColors colors = SeedColors.light.copyWith(
  fgBrand: const Color(0xFF075FFF),
  fgBrandContrast: const Color(0xFF0044BD),
  bgBrandSolid: const Color(0xFF075FFF),
  bgBrandSolidPressed: const Color(0xFF0052E0),
  bgBrandWeak: const Color(0xFFEEF4FF),
  bgBrandWeakPressed: const Color(0xFFDDE9FF),
  strokeBrandSolid: const Color(0xFF0052E0),
  strokeBrandWeak: const Color(0xFFBFD5FF),
);

final ThemeData theme = SeedTheme.light(colors: colors);
```

Widgets read colors from `BuildContext` using `context.seedColors`, `context.seedPalette`, `context.seedRadii`, and `context.seedTypography`.

## License

MIT
