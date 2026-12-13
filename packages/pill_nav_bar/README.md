# pill_nav_bar

A floating pill bottom navigation bar for Flutter. An indicator springs to the
selected tab, an optional action button sits in one of four places, and the
surface behind it is yours to choose: frosted glass by default, or liquid glass
with [pill_nav_bar_liquid_glass](https://pub.dev/packages/pill_nav_bar_liquid_glass).

![pill_nav_bar with pill_nav_bar_liquid_glass](https://raw.githubusercontent.com/aritzmmartinez/pill_nav_bar/main/packages/pill_nav_bar/doc/demo.webp)

<sub>Shown with pill_nav_bar_liquid_glass. On its own, pill_nav_bar draws the
frosted surface below.</sub>

<img src="https://raw.githubusercontent.com/aritzmmartinez/pill_nav_bar/main/packages/pill_nav_bar/doc/screenshot.png" alt="pill_nav_bar with its default frosted surface" width="270">

- A spring-animated indicator (400 ms, bounce 0.2) that jumps when the system
  asks to reduce motion, and can follow a `PageView` as the user swipes.
- Tabs and the action button shrink a little while pressed, with no ripple.
  Changing tabs gives a selection click.
- 2 to 5 tabs, and an optional action button: `center`, `leading`, `trailing`
  or `above`.
- Themed with its own `PillNavBarTheme`, with monochrome defaults for light
  and dark.
- Tab semantics, right-to-left layouts and clamped text scaling.
- No dependencies beyond Flutter, and only on its widgets layer: no Material
  or Cupertino, so it works the same with `material_ui`, `cupertino_ui` or a
  plain `WidgetsApp`.

## Installation

```sh
flutter pub add pill_nav_bar
```

Requires Flutter 3.41 or later.

## Usage

In a Material app, put the bar in `Scaffold.bottomNavigationBar`, and set
`extendBody` so the page scrolls under the floating pill:

```dart
import 'package:pill_nav_bar/pill_nav_bar.dart';

Scaffold(
  extendBody: true,
  body: pages[index],
  bottomNavigationBar: PillNavBar(
    items: const [
      PillNavItem(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      PillNavItem(icon: Icon(Icons.search), label: 'Search'),
      PillNavItem(icon: Icon(Icons.person_outline), label: 'Profile'),
    ],
    currentIndex: index,
    onTap: (i) => setState(() => index = i),
  ),
)
```

Since the body extends under the bar, give scrolling content enough bottom
padding to clear it.

### Following a PageView

Pass the page of a `PageView` as `position` and the indicator slides along
while the user swipes. Update it only while the user drags, so that a tap on a
tab still springs the indicator:

```dart
final position = ValueNotifier(0.0);

NotificationListener<ScrollNotification>(
  onNotification: (n) {
    if (n is ScrollUpdateNotification && n.dragDetails != null) {
      position.value = controller.page!;
    }
    return false;
  },
  child: PageView(controller: controller, onPageChanged: select, children: pages),
);

PillNavBar(
  // ...
  position: position,
);
```

The [example](example/lib/main.dart) shows the whole setup.

## The action button

```dart
PillNavBar(
  // ...
  action: PillNavAction(
    icon: const Icon(Icons.add),
    label: 'New post', // screen reader label
    onTap: compose,
    placement: PillNavActionPlacement.trailing,
  ),
)
```

| Placement  | Where                                                         |
| ---------- | ------------------------------------------------------------- |
| `center`   | Inside the pill, between the two middle tabs, as a filled circle. Needs an even number of tabs. |
| `leading`  | A circle of its own before the pill, as high as it.           |
| `trailing` | A circle of its own after the pill, as high as it (default). |
| `above`    | Above the end of the pill, like a floating action button.     |

Without an action the pill takes the whole width. The action button never
vibrates.

## Theme

Every value comes from, in order: the bar's `theme` parameter, the nearest
`PillNavBarTheme`, and monochrome defaults for the brightness
(`PillNavBarThemeData.fallback`).

```dart
PillNavBarTheme(
  data: const PillNavBarThemeData(
    height: 64,
    iconSize: 24,
    maxTextScaleFactor: 1.2,
  ),
  child: app,
);
```

`PillNavBarTheme` is an `InheritedWidget` of its own, not tied to Material's
`ThemeData`. To give the bar your design system's colors, map them in the
app's `builder`. The brightness defaults to the platform's; pass the app's
when it has its own dark mode:

```dart
MaterialApp(
  // ...
  builder: (context, child) {
    final scheme = Theme.of(context).colorScheme;
    return PillNavBarTheme(
      data: PillNavBarThemeData(
        brightness: scheme.brightness,
        indicatorColor: scheme.secondaryContainer,
        selectedColor: scheme.onSecondaryContainer,
        unselectedColor: scheme.onSurfaceVariant,
        actionColor: scheme.primary,
        actionForegroundColor: scheme.onPrimary,
      ),
      child: child!,
    );
  },
);
```

`PillNavBarTheme.of(context)` gives the resolved values, every one non-null;
inside a bar (in a custom surface, for instance) it includes the bar's own
`theme`.

| Field                   | Default                                     |
| ----------------------- | ------------------------------------------- |
| `brightness`            | The platform's (`MediaQuery`)               |
| `height`                | 68                                          |
| `gap`                   | 10, between the pill and a detached action  |
| `margin`                | 16 at the sides, 12 at the bottom (minimum, inside a `SafeArea`) |
| `indicatorColor`        | Black at 8 % (dark: white at 16 %)          |
| `selectedColor`         | Near black (dark: near white)               |
| `unselectedColor`       | Gray                                        |
| `actionColor`           | Near black (dark: near white): the fill of a `center` action, the icon of a detached one |
| `actionForegroundColor` | White (dark: near black): the icon of a `center` action |
| `labelStyle`            | The `DefaultTextStyle` at 11, `FontWeight.w500` |
| `iconSize`              | 22                                          |
| `spring`                | 400 ms, bounce 0.2                          |
| `pressedScale`          | 0.92                                        |
| `maxTextScaleFactor`    | 1.3                                         |

## Surfaces

A `PillNavSurface` draws the bar's shapes. `buildLayer` wraps the whole bar
once, and `buildSurface` draws each shape: the pill and the circle of a
detached action. The default, `FrostedPillSurface`, blurs what lies behind
each shape under a tint, white or near black after the bar's brightness:

```dart
PillNavBar(
  // ...
  surface: const FrostedPillSurface(blurSigma: 30),
)
```

For liquid glass, add
[pill_nav_bar_liquid_glass](https://pub.dev/packages/pill_nav_bar_liquid_glass):

```dart
PillNavBar(
  // ...
  surface: const LiquidGlassPillSurface(),
)
```

To draw your own, extend `PillNavSurface`:

```dart
class FlatSurface extends PillNavSurface {
  const FlatSurface();

  @override
  Widget buildSurface(BuildContext context, PillNavShape shape, Widget child) {
    final dark = PillNavBarTheme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: dark ? const Color(0xFF262626) : const Color(0xFFF2F2F2),
        shape: shape == PillNavShape.pill
            ? const StadiumBorder()
            : const CircleBorder(),
      ),
      child: child,
    );
  }
}
```

## Accessibility

- Each tab is a tab to screen readers (`SemanticsRole.tab` inside a
  `SemanticsRole.tabBar`), selected or not, and announced with its position:
  "Tab 2 of 4", in English. Pass `tabSemanticsLabel` to translate it:

  ```dart
  PillNavBar(
    // ...
    tabSemanticsLabel: (index, count) => 'Pestaña ${index + 1} de $count',
  )
  ```

- The action button is a button labelled with `PillNavAction.label`.
- The layout and the indicator follow right-to-left text.
- Labels follow the system text scale up to `maxTextScaleFactor` (1.3), so the
  bar keeps its height.
- With reduce motion on, the indicator jumps instead of springing.
- `enableFeedback: false` turns off the selection click.

## License

[MIT](LICENSE)
