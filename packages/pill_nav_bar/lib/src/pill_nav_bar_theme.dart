import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'pill_nav_bar.dart';

/// The look of a [PillNavBar], as a
/// [ThemeExtension] of the app's [ThemeData] or passed to the bar itself.
///
/// Every field is optional. A bar takes each value from its own `theme`
/// first, then from the [PillNavBarTheme] in [ThemeData.extensions], and
/// derives what is still missing from the active [ColorScheme] and
/// [TextTheme] (see [resolve]).
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: const [PillNavBarTheme(height: 64, iconSize: 24)],
///   ),
/// )
/// ```
@immutable
class PillNavBarTheme extends ThemeExtension<PillNavBarTheme> {
  /// Creates a theme for the bar; `null` fields fall back as [resolve] says.
  const PillNavBarTheme({
    this.height,
    this.gap,
    this.margin,
    this.indicatorColor,
    this.selectedColor,
    this.unselectedColor,
    this.actionColor,
    this.actionForegroundColor,
    this.labelStyle,
    this.iconSize,
    this.spring,
    this.pressedScale,
    this.maxTextScaleFactor,
  });

  /// The height of the pill, and the diameter of a detached action button.
  ///
  /// Defaults to 68.
  final double? height;

  /// The space between the pill and a detached action button.
  ///
  /// Defaults to 10.
  final double? gap;

  /// The least space around the bar; the bar's [SafeArea] keeps at least
  /// this much on each side, and more where the system needs it.
  ///
  /// Defaults to 16 at the sides and 12 at the bottom.
  final EdgeInsetsGeometry? margin;

  /// The color of the indicator under the selected tab.
  ///
  /// Defaults to [ColorScheme.secondaryContainer].
  final Color? indicatorColor;

  /// The icon and label color of the selected tab.
  ///
  /// Defaults to [ColorScheme.onSecondaryContainer].
  final Color? selectedColor;

  /// The icon and label color of the other tabs.
  ///
  /// Defaults to [ColorScheme.onSurfaceVariant].
  final Color? unselectedColor;

  /// The color of the action button, used in two ways:
  ///
  /// * with [PillNavActionPlacement.center], it fills the circle that sits
  ///   inside the pill, under an icon in [actionForegroundColor];
  /// * with any other placement, the button is a surface of its own (drawn
  ///   like the pill) and this is the color of its icon.
  ///
  /// Defaults to [ColorScheme.primary].
  final Color? actionColor;

  /// The icon color of the filled action button inside the pill
  /// ([PillNavActionPlacement.center] only).
  ///
  /// Defaults to [ColorScheme.onPrimary].
  final Color? actionForegroundColor;

  /// The style of the tab labels; its color is replaced by [selectedColor]
  /// or [unselectedColor].
  ///
  /// Defaults to [TextTheme.labelSmall].
  final TextStyle? labelStyle;

  /// The size of every icon in the bar.
  ///
  /// Defaults to 22.
  final double? iconSize;

  /// The spring the indicator moves with when the selected tab changes.
  ///
  /// Defaults to a spring of 400 ms with a bounce of 0.2.
  final SpringDescription? spring;

  /// How much a tab or the action button shrinks while pressed.
  ///
  /// Defaults to 0.92.
  final double? pressedScale;

  /// The largest text scale the labels follow, so the bar keeps its height
  /// with large system fonts.
  ///
  /// Defaults to 1.3.
  final double? maxTextScaleFactor;

  /// The values of [local], then of the [PillNavBarTheme] extension of
  /// [context]'s theme, then derived from its [ColorScheme] and
  /// [TextTheme]. Every field of the result is non-null.
  static PillNavBarTheme resolve(
    BuildContext context, [
    PillNavBarTheme? local,
  ]) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final defaults = PillNavBarTheme(
      height: 68,
      gap: 10,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      indicatorColor: scheme.secondaryContainer,
      selectedColor: scheme.onSecondaryContainer,
      unselectedColor: scheme.onSurfaceVariant,
      actionColor: scheme.primary,
      actionForegroundColor: scheme.onPrimary,
      labelStyle: theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11),
      iconSize: 22,
      spring: SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 400),
        bounce: 0.2,
      ),
      pressedScale: 0.92,
      maxTextScaleFactor: 1.3,
    );
    return defaults.merge(theme.extension<PillNavBarTheme>()).merge(local);
  }

  /// This theme with the non-null fields of [other] in place of its own.
  PillNavBarTheme merge(PillNavBarTheme? other) {
    if (other == null) return this;
    return copyWith(
      height: other.height,
      gap: other.gap,
      margin: other.margin,
      indicatorColor: other.indicatorColor,
      selectedColor: other.selectedColor,
      unselectedColor: other.unselectedColor,
      actionColor: other.actionColor,
      actionForegroundColor: other.actionForegroundColor,
      labelStyle: other.labelStyle,
      iconSize: other.iconSize,
      spring: other.spring,
      pressedScale: other.pressedScale,
      maxTextScaleFactor: other.maxTextScaleFactor,
    );
  }

  @override
  PillNavBarTheme copyWith({
    double? height,
    double? gap,
    EdgeInsetsGeometry? margin,
    Color? indicatorColor,
    Color? selectedColor,
    Color? unselectedColor,
    Color? actionColor,
    Color? actionForegroundColor,
    TextStyle? labelStyle,
    double? iconSize,
    SpringDescription? spring,
    double? pressedScale,
    double? maxTextScaleFactor,
  }) {
    return PillNavBarTheme(
      height: height ?? this.height,
      gap: gap ?? this.gap,
      margin: margin ?? this.margin,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      selectedColor: selectedColor ?? this.selectedColor,
      unselectedColor: unselectedColor ?? this.unselectedColor,
      actionColor: actionColor ?? this.actionColor,
      actionForegroundColor:
          actionForegroundColor ?? this.actionForegroundColor,
      labelStyle: labelStyle ?? this.labelStyle,
      iconSize: iconSize ?? this.iconSize,
      spring: spring ?? this.spring,
      pressedScale: pressedScale ?? this.pressedScale,
      maxTextScaleFactor: maxTextScaleFactor ?? this.maxTextScaleFactor,
    );
  }

  @override
  PillNavBarTheme lerp(PillNavBarTheme? other, double t) {
    if (other == null) return this;
    return PillNavBarTheme(
      height: lerpDouble(height, other.height, t),
      gap: lerpDouble(gap, other.gap, t),
      margin: EdgeInsetsGeometry.lerp(margin, other.margin, t),
      indicatorColor: Color.lerp(indicatorColor, other.indicatorColor, t),
      selectedColor: Color.lerp(selectedColor, other.selectedColor, t),
      unselectedColor: Color.lerp(unselectedColor, other.unselectedColor, t),
      actionColor: Color.lerp(actionColor, other.actionColor, t),
      actionForegroundColor: Color.lerp(
        actionForegroundColor,
        other.actionForegroundColor,
        t,
      ),
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t),
      iconSize: lerpDouble(iconSize, other.iconSize, t),
      spring: t < 0.5 ? spring : other.spring,
      pressedScale: lerpDouble(pressedScale, other.pressedScale, t),
      maxTextScaleFactor: lerpDouble(
        maxTextScaleFactor,
        other.maxTextScaleFactor,
        t,
      ),
    );
  }
}
