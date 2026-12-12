import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';

/// A [PillNavSurface] of liquid glass: the pill and a detached action button
/// are superellipses of glass with a fine rim along their top edge.
///
/// ```dart
/// PillNavBar(
///   items: items,
///   currentIndex: index,
///   onTap: onTap,
///   surface: const LiquidGlassPillSurface(),
/// )
/// ```
///
/// The whole bar shares one glass layer: what lies behind it is captured
/// once for the pill and the button, and the two shapes never blend into
/// each other.
///
/// [GlassQuality.premium], the default, needs Impeller; elsewhere
/// liquid_glass_widgets falls back to its lighter rendering.
class LiquidGlassPillSurface extends PillNavSurface {
  /// Creates a liquid glass surface.
  const LiquidGlassPillSurface({
    this.lightSettings,
    this.darkSettings,
    this.tintOpacity = 0.55,
    this.tintColor,
    this.rimColor,
    this.quality = GlassQuality.premium,
  });

  /// The glass when the bar's [PillNavBarThemeData.brightness] is light.
  ///
  /// Defaults to [LiquidGlassSettings.ios27Light] without its rim shade.
  final LiquidGlassSettings? lightSettings;

  /// The glass when the bar's [PillNavBarThemeData.brightness] is dark.
  ///
  /// Defaults to [LiquidGlassSettings.ios27Dark].
  final LiquidGlassSettings? darkSettings;

  /// How much of [tintColor] covers what lies behind the bar: enough to keep
  /// the labels legible over busy content, little enough to let it show.
  final double tintOpacity;

  /// The tint of the glass, at [tintOpacity].
  ///
  /// Defaults to white, or a dark gray when the bar is dark.
  final Color? tintColor;

  /// The color of the rim along the top edge of each shape, fading out
  /// towards the middle.
  ///
  /// Defaults to black at 10 % opacity, or white at 10 % when the bar is
  /// dark.
  final Color? rimColor;

  /// The rendering quality of the glass.
  final GlassQuality quality;

  @override
  Widget buildLayer(BuildContext context, Widget child) {
    final dark = _isDark(context);
    final settings = dark
        ? darkSettings ?? LiquidGlassSettings.ios27Dark
        : lightSettings ?? LiquidGlassSettings.ios27Light.copyWith(rimShade: 0);
    final tint =
        tintColor ?? (dark ? const Color(0xFF363636) : const Color(0xFFFFFFFF));
    return AdaptiveLiquidGlassLayer(
      quality: quality,
      // No blending: shapes a few pixels apart stay apart.
      blendAmount: 0,
      settings: settings.copyWith(
        glassColor: tint.withValues(alpha: tintOpacity),
      ),
      child: child,
    );
  }

  @override
  Widget buildSurface(BuildContext context, PillNavShape shape, Widget child) {
    return LayoutBuilder(
      builder: (context, box) {
        // Round ends: the bar lays each shape out at its height.
        final radius = box.maxHeight / 2;
        return CustomPaint(
          foregroundPainter: _TopRim(
            rimColor ??
                (_isDark(context)
                    ? const Color(0x1AFFFFFF)
                    : const Color(0x1A000000)),
            radius,
          ),
          child: GlassContainer(
            quality: quality,
            shape: LiquidRoundedSuperellipse(borderRadius: radius),
            child: child,
          ),
        );
      },
    );
  }
}

bool _isDark(BuildContext context) =>
    PillNavBarTheme.of(context).brightness == Brightness.dark;

class _TopRim extends CustomPainter {
  const _TopRim(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.5);
    final path = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
    ).getOuterPath(rect);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, 0.5],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_TopRim old) => old.color != color || old.radius != radius;
}
