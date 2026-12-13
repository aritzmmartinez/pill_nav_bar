# pill_nav_bar_liquid_glass

Draws a [pill_nav_bar](https://pub.dev/packages/pill_nav_bar) as liquid glass,
with [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets).

The pill and a detached action button share one glass layer, so what lies
behind the bar is captured once. Both are superellipses with a fine
gradient rim along their top edge.

![pill_nav_bar with pill_nav_bar_liquid_glass](https://raw.githubusercontent.com/aritzmmartinez/pill_nav_bar/main/packages/pill_nav_bar/doc/demo.webp)

## Installation

```sh
flutter pub add pill_nav_bar pill_nav_bar_liquid_glass
```

Requires Flutter 3.41 or later (the minimum of liquid_glass_widgets).

Initialize liquid_glass_widgets before `runApp`, as its documentation asks:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: const MyApp(),
    ),
  );
}
```

## Usage

```dart
import 'package:pill_nav_bar/pill_nav_bar.dart';
import 'package:pill_nav_bar_liquid_glass/pill_nav_bar_liquid_glass.dart';

PillNavBar(
  items: items,
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  surface: const LiquidGlassPillSurface(),
)
```

Everything else (tabs, action button, theme) is `PillNavBar`'s. Light or
dark follows `PillNavBarThemeData.brightness`, the platform's by default.

### Options

| Parameter       | Default                                                          |
| --------------- | ---------------------------------------------------------------- |
| `lightSettings` | `LiquidGlassSettings.ios27Light` without its rim shade           |
| `darkSettings`  | `LiquidGlassSettings.ios27Dark`                                  |
| `tintColor`     | White (light), a dark gray (dark)                                |
| `tintOpacity`   | 0.55                                                             |
| `rimColor`      | Black at 10 % (light), white at 10 % (dark)                      |
| `quality`       | `GlassQuality.premium`                                           |

## Impeller

`GlassQuality.premium` refracts the backdrop with a shader filter, which needs
the Impeller renderer (the default on iOS and on recent Android). Where it is
not available, liquid_glass_widgets falls back to its lighter rendering. Pass
`quality: GlassQuality.standard` to use the lighter one everywhere.

## License

[MIT](LICENSE)
