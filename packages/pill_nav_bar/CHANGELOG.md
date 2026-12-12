# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-12

### Added

- `PillNavBar`: a floating pill of 2 to 5 tabs with an indicator that springs
  to the selected tab, jumps with reduce motion and can follow a
  `ValueListenable<double>` such as a `PageView`'s page.
- `PillNavAction`: an optional action button, placed `center`, `leading`,
  `trailing` or `above`.
- `PillNavSurface` with `buildLayer` and `buildSurface`, and
  `FrostedPillSurface`, the default.
- `PillNavBarTheme`, an `InheritedWidget` with a `PillNavBarThemeData`, and
  monochrome defaults for light and dark (`PillNavBarThemeData.fallback`).
- Tab semantics (selected state, "Tab N of M", translatable with
  `tabSemanticsLabel`), right-to-left layout, clamped text scale and optional
  haptic feedback.
- Depends only on Flutter's widgets layer, without Material or Cupertino.
  Requires Flutter 3.41 or later.

[Unreleased]: https://github.com/aritzmmartinez/pill_nav_bar/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/aritzmmartinez/pill_nav_bar/releases/tag/v0.1.0
