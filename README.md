<h1 align="center">pill_nav_bar</h1>

<p align="center">
A floating pill bottom navigation bar for Flutter: a spring-animated indicator, an optional action button in four placements, and a surface you choose, frosted glass or liquid glass.
</p>

<p align="center">
  <a href="https://github.com/aritzmmartinez/pill_nav_bar/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/aritzmmartinez/pill_nav_bar/ci.yml?branch=main&logo=github&label=CI" alt="CI status"></a>
  <a href="https://pub.dev/packages/pill_nav_bar"><img src="https://img.shields.io/pub/v/pill_nav_bar.svg?label=pill_nav_bar&color=blue" alt="pill_nav_bar on pub.dev"></a>
  <a href="https://pub.dev/packages/pill_nav_bar_liquid_glass"><img src="https://img.shields.io/pub/v/pill_nav_bar_liquid_glass.svg?label=pill_nav_bar_liquid_glass&color=blue" alt="pill_nav_bar_liquid_glass on pub.dev"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/aritzmmartinez/pill_nav_bar?color=blue" alt="MIT licence"></a>
</p>

<p align="center">
  <a href="#packages">Packages</a>
  ·
  <a href="#quick-start">Quick start</a>
  ·
  <a href="#development">Development</a>
  ·
  <a href="#releasing">Releasing</a>
</p>

---

![pill_nav_bar with pill_nav_bar_liquid_glass](packages/pill_nav_bar/doc/demo.webp)

<sub>Shown with pill_nav_bar_liquid_glass. On its own, pill_nav_bar draws the
frosted surface below.</sub>

<img src="packages/pill_nav_bar/doc/screenshot.png" alt="pill_nav_bar with its default frosted surface" width="270">

- **A spring-animated indicator** that jumps when the system asks to reduce
  motion, and can follow a `PageView` as the user swipes.
- **2 to 5 tabs and an optional action button**: `center`, `leading`,
  `trailing` or `above`.
- **Themed with its own `PillNavBarTheme`**, with monochrome defaults for
  light and dark, and no Material or Cupertino in the core package.
- **Accessible**: tab semantics, right-to-left layouts, clamped text scaling.
- **Pluggable surfaces**: frosted glass by default, liquid glass in a separate
  package, or your own.
- **No dependencies beyond Flutter** in the core package.

## Packages

| Package | Version | |
| ------- | ------- | - |
| [pill_nav_bar](packages/pill_nav_bar) | [![pub](https://img.shields.io/pub/v/pill_nav_bar.svg)](https://pub.dev/packages/pill_nav_bar) | The bar, its theme and the frosted surface. Flutter 3.41+. |
| [pill_nav_bar_liquid_glass](packages/pill_nav_bar_liquid_glass) | [![pub](https://img.shields.io/pub/v/pill_nav_bar_liquid_glass.svg)](https://pub.dev/packages/pill_nav_bar_liquid_glass) | Draws the bar as liquid glass with [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets). Flutter 3.41+. |

Liquid glass lives in its own package so the core stays dependency-free and
keeps supporting older Flutter versions.

## Quick start

```sh
flutter pub add pill_nav_bar
```

```dart
import 'package:pill_nav_bar/pill_nav_bar.dart';

Scaffold(
  extendBody: true,
  body: pages[index],
  bottomNavigationBar: PillNavBar(
    items: const [
      PillNavItem(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
      PillNavItem(icon: Icon(Icons.search), label: 'Search'),
      PillNavItem(icon: Icon(Icons.person_outline), label: 'Profile'),
    ],
    currentIndex: index,
    onTap: (i) => setState(() => index = i),
  ),
)
```

The action button, theming, following a `PageView` and custom surfaces are
covered in the [pill_nav_bar README](packages/pill_nav_bar/README.md); liquid
glass setup in the [pill_nav_bar_liquid_glass README](packages/pill_nav_bar_liquid_glass/README.md).
The [example](packages/pill_nav_bar/example) shows both.

## Development

```
packages/
  pill_nav_bar/                 core package + example app
  pill_nav_bar_liquid_glass/    liquid glass surface
```

Both packages are developed together: `pubspec_overrides.yaml` points
`pill_nav_bar_liquid_glass` and the example at the local `pill_nav_bar`, so a
change to the core is picked up without publishing.

The example runs on the latest stable Flutter (it uses liquid_glass_widgets):

```sh
cd packages/pill_nav_bar/example
flutter run
```

What CI checks, per package:

```sh
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
dart pub publish --dry-run
```

CI runs each package on its minimum Flutter version and on stable.

Note every user-facing change under `## [Unreleased]` in the package's
`CHANGELOG.md` (`Added`, `Changed`, `Fixed`, `Removed`), following
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## Releasing

Each package is versioned and published on its own, from GitHub Actions with
pub.dev's automated publishing. To release:

1. Move the `Unreleased` entries of the package's `CHANGELOG.md` under a new
   version heading with today's date, and add its compare link at the bottom.
2. Bump `version` in its `pubspec.yaml` (the
   [semver](https://semver.org/spec/v2.0.0.html) rules for 0.x: a breaking
   change bumps the minor).
3. Commit, then push a tag:

| Package | Tag |
| ------- | --- |
| pill_nav_bar | `v0.2.0` |
| pill_nav_bar_liquid_glass | `pill_nav_bar_liquid_glass-v0.2.0` |

The tag triggers the package's publish workflow. When a liquid glass release
needs an unreleased core change, release `pill_nav_bar` first and raise the
constraint in `pill_nav_bar_liquid_glass/pubspec.yaml`: it is published
against `pill_nav_bar` from pub.dev, not the local copy.

## License

© 2026 Aritz Martínez. Licensed under [MIT](LICENSE).
