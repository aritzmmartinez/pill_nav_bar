import 'dart:ui' show Brightness, lerpDouble;

import 'package:flutter/widgets.dart';

import 'pill_nav_bar.dart';
import 'pill_nav_surface.dart';

/// The look of a [PillNavBar]: the data of a [PillNavBarTheme], or passed to
/// the bar itself as `PillNavBar.theme`.
///
/// Every field is optional. A bar takes each value from its own `theme`
/// first, then from the nearest [PillNavBarTheme], and the rest from
/// [PillNavBarThemeData.fallback] for the [brightness].
@immutable
class PillNavBarThemeData {
  /// Creates the data of a theme; `null` fields fall back as the class
  /// documentation says.
  const PillNavBarThemeData({
    this.brightness,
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

  /// The values every bar falls back to: monochrome, in neutral colors for
  /// [brightness]. [labelStyle] is left out: it defaults to the
  /// [DefaultTextStyle] around the bar at 11 logical pixels, medium weight.
  factory PillNavBarThemeData.fallback(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return PillNavBarThemeData(
      brightness: brightness,
      height: 68,
      gap: 10,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      indicatorColor: dark ? const Color(0x29FFFFFF) : const Color(0x14000000),
      selectedColor: dark ? const Color(0xFFF2F2F2) : const Color(0xFF1C1C1C),
      unselectedColor: dark ? const Color(0xFF9E9E9E) : const Color(0xFF6B6B6B),
      actionColor: dark ? const Color(0xFFF2F2F2) : const Color(0xFF1C1C1C),
      actionForegroundColor: dark
          ? const Color(0xFF1C1C1C)
          : const Color(0xFFFFFFFF),
      iconSize: 22,
      spring: SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 400),
        bounce: 0.2,
      ),
      pressedScale: 0.92,
      maxTextScaleFactor: 1.3,
    );
  }

  /// Whether the bar is light or dark; the default colors, and those of
  /// the surfaces, follow it.
  ///
  /// Defaults to [MediaQueryData.platformBrightness]. Set it when the app's
  /// brightness can differ from the platform's (an app with its own dark
  /// mode switch, for instance).
  final Brightness? brightness;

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
  /// Defaults to black at 8 % opacity, or white at 16 % when dark.
  final Color? indicatorColor;

  /// The icon and label color of the selected tab.
  ///
  /// Defaults to near black, or near white when dark.
  final Color? selectedColor;

  /// The icon and label color of the other tabs.
  ///
  /// Defaults to a gray.
  final Color? unselectedColor;

  /// The color of the action button, used in two ways:
  ///
  /// * with [PillNavActionPlacement.center], it fills the circle that sits
  ///   inside the pill, under an icon in [actionForegroundColor];
  /// * with any other placement, the button is a surface of its own (drawn
  ///   like the pill) and this is the color of its icon.
  ///
  /// Defaults to near black, or near white when dark.
  final Color? actionColor;

  /// The icon color of the filled action button inside the pill
  /// ([PillNavActionPlacement.center] only).
  ///
  /// Defaults to white, or near black when dark.
  final Color? actionForegroundColor;

  /// The style of the tab labels; its color is replaced by [selectedColor]
  /// or [unselectedColor].
  ///
  /// Defaults to the [DefaultTextStyle] around the bar at a size of 11 and
  /// [FontWeight.w500].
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

  /// This data with the non-null fields of [other] in place of its own.
  PillNavBarThemeData merge(PillNavBarThemeData? other) {
    if (other == null) return this;
    return copyWith(
      brightness: other.brightness,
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

  /// A copy of this data with the given fields replaced.
  PillNavBarThemeData copyWith({
    Brightness? brightness,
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
    return PillNavBarThemeData(
      brightness: brightness ?? this.brightness,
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

  /// Interpolates between [a] and [b]; [brightness] and [spring] switch
  /// halfway.
  static PillNavBarThemeData? lerp(
    PillNavBarThemeData? a,
    PillNavBarThemeData? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return PillNavBarThemeData(
      brightness: t < 0.5 ? a?.brightness : b?.brightness,
      height: lerpDouble(a?.height, b?.height, t),
      gap: lerpDouble(a?.gap, b?.gap, t),
      margin: EdgeInsetsGeometry.lerp(a?.margin, b?.margin, t),
      indicatorColor: Color.lerp(a?.indicatorColor, b?.indicatorColor, t),
      selectedColor: Color.lerp(a?.selectedColor, b?.selectedColor, t),
      unselectedColor: Color.lerp(a?.unselectedColor, b?.unselectedColor, t),
      actionColor: Color.lerp(a?.actionColor, b?.actionColor, t),
      actionForegroundColor: Color.lerp(
        a?.actionForegroundColor,
        b?.actionForegroundColor,
        t,
      ),
      labelStyle: TextStyle.lerp(a?.labelStyle, b?.labelStyle, t),
      iconSize: lerpDouble(a?.iconSize, b?.iconSize, t),
      spring: t < 0.5 ? a?.spring : b?.spring,
      pressedScale: lerpDouble(a?.pressedScale, b?.pressedScale, t),
      maxTextScaleFactor: lerpDouble(
        a?.maxTextScaleFactor,
        b?.maxTextScaleFactor,
        t,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PillNavBarThemeData &&
      other.brightness == brightness &&
      other.height == height &&
      other.gap == gap &&
      other.margin == margin &&
      other.indicatorColor == indicatorColor &&
      other.selectedColor == selectedColor &&
      other.unselectedColor == unselectedColor &&
      other.actionColor == actionColor &&
      other.actionForegroundColor == actionForegroundColor &&
      other.labelStyle == labelStyle &&
      other.iconSize == iconSize &&
      other.spring == spring &&
      other.pressedScale == pressedScale &&
      other.maxTextScaleFactor == maxTextScaleFactor;

  @override
  int get hashCode => Object.hash(
    brightness,
    height,
    gap,
    margin,
    indicatorColor,
    selectedColor,
    unselectedColor,
    actionColor,
    actionForegroundColor,
    labelStyle,
    iconSize,
    spring,
    pressedScale,
    maxTextScaleFactor,
  );
}

/// Gives the [PillNavBar]s below it a [PillNavBarThemeData].
///
/// It depends on no design system, so it works the same under a
/// `MaterialApp`, a `CupertinoApp` or a [WidgetsApp]:
///
/// ```dart
/// PillNavBarTheme(
///   data: const PillNavBarThemeData(height: 64, iconSize: 24),
///   child: app,
/// )
/// ```
class PillNavBarTheme extends InheritedWidget {
  /// Applies [data] to the bars in [child].
  const PillNavBarTheme({super.key, required this.data, required super.child});

  /// The look of the bars below.
  final PillNavBarThemeData data;

  /// The data of the nearest [PillNavBarTheme], or `null` when there is
  /// none.
  static PillNavBarThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PillNavBarTheme>()?.data;

  /// The look of a bar at [context]: the data of the nearest
  /// [PillNavBarTheme], completed with [PillNavBarThemeData.fallback] for
  /// its brightness, or else the platform's. Every field of the result is
  /// non-null.
  ///
  /// Inside a [PillNavBar], and so in a [PillNavSurface], this includes the
  /// bar's own `theme`.
  static PillNavBarThemeData of(BuildContext context) =>
      resolvePillNavBarTheme(context, null);

  @override
  bool updateShouldNotify(PillNavBarTheme oldWidget) => data != oldWidget.data;
}

/// The values of [local], then of the nearest [PillNavBarTheme], then of
/// [PillNavBarThemeData.fallback]. Not exported.
PillNavBarThemeData resolvePillNavBarTheme(
  BuildContext context,
  PillNavBarThemeData? local,
) {
  final given =
      (PillNavBarTheme.maybeOf(context) ?? const PillNavBarThemeData()).merge(
        local,
      );
  final brightness =
      given.brightness ??
      MediaQuery.maybePlatformBrightnessOf(context) ??
      Brightness.light;
  return PillNavBarThemeData.fallback(brightness)
      .copyWith(
        labelStyle: DefaultTextStyle.of(
          context,
        ).style.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
      )
      .merge(given);
}
