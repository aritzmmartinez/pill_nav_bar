import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'pill_nav_bar.dart';
import 'pill_nav_bar_theme.dart';

/// A shape of the bar that a [PillNavSurface] draws.
enum PillNavShape {
  /// The pill that holds the tabs: a stadium as wide as the bar allows.
  pill,

  /// A detached action button: a circle as wide as the pill is high.
  circle,
}

/// How a [PillNavBar] is drawn behind its tabs and its action button.
///
/// The bar calls [buildLayer] once, around everything it shows, and
/// [buildSurface] once for each shape: the pill, and the circle of a
/// detached action button. A surface that captures what lies behind the bar
/// (liquid glass, for instance) can do it once in [buildLayer] and share
/// that capture with every shape.
///
/// [FrostedPillSurface] is the default. The
/// [pill_nav_bar_liquid_glass](https://pub.dev/packages/pill_nav_bar_liquid_glass)
/// package draws the bar as liquid glass.
///
/// ```dart
/// class FlatSurface extends PillNavSurface {
///   const FlatSurface();
///
///   @override
///   Widget buildSurface(
///     BuildContext context,
///     PillNavShape shape,
///     Widget child,
///   ) {
///     return DecoratedBox(
///       decoration: ShapeDecoration(
///         color: Theme.of(context).colorScheme.surfaceContainer,
///         shape: shape == PillNavShape.pill
///             ? const StadiumBorder()
///             : const CircleBorder(),
///       ),
///       child: child,
///     );
///   }
/// }
/// ```
abstract class PillNavSurface {
  /// Lets subclasses be const.
  const PillNavSurface();

  /// Wraps the whole bar: the pill and, when there is one, the detached
  /// action button. Returns [child] unchanged by default.
  Widget buildLayer(BuildContext context, Widget child) => child;

  /// Draws [shape] behind [child].
  ///
  /// The bar lays the result out at the shape's size: the height of the bar
  /// ([PillNavBarTheme.height]), and that same width for a
  /// [PillNavShape.circle]. Read it with a [LayoutBuilder] when the drawing
  /// depends on it.
  Widget buildSurface(BuildContext context, PillNavShape shape, Widget child);
}

/// The default [PillNavSurface]: frosted glass, a tinted blur of what lies
/// behind each shape.
///
/// The blur needs something behind the bar to show; put the bar in
/// [Scaffold.bottomNavigationBar] with [Scaffold.extendBody] set so the page
/// scrolls under it.
class FrostedPillSurface extends PillNavSurface {
  /// Creates a frosted surface.
  const FrostedPillSurface({this.blurSigma = 20, this.tint});

  /// The blur radius of the backdrop, in logical pixels.
  final double blurSigma;

  /// The color laid over the blur. Defaults to [ColorScheme.surface] at 70 %
  /// opacity.
  final Color? tint;

  @override
  Widget buildSurface(BuildContext context, PillNavShape shape, Widget child) {
    final border = switch (shape) {
      PillNavShape.pill => const StadiumBorder(),
      PillNavShape.circle => const CircleBorder(),
    };
    return ClipPath(
      clipper: ShapeBorderClipper(shape: border),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color:
                tint ??
                Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
            shape: border,
          ),
          child: child,
        ),
      ),
    );
  }
}
