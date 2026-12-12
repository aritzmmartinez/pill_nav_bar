import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';
import 'package:pill_nav_bar_liquid_glass/pill_nav_bar_liquid_glass.dart';

// Icons without a font: only their identity matters.
const _icon = IconData(1);

Widget _bar(
  PillNavActionPlacement? placement, {
  Brightness brightness = Brightness.light,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(platformBrightness: brightness),
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xFF009688))),
          Align(
            alignment: Alignment.bottomCenter,
            child: PillNavBar(
              items: const [
                PillNavItem(icon: Icon(_icon), label: 'Home'),
                PillNavItem(icon: Icon(_icon), label: 'Wallet'),
                PillNavItem(icon: Icon(_icon), label: 'Stats'),
                PillNavItem(icon: Icon(_icon), label: 'Settings'),
              ],
              currentIndex: 0,
              onTap: (_) {},
              action: placement == null
                  ? null
                  : PillNavAction(
                      icon: const Icon(_icon),
                      label: 'Add',
                      onTap: () {},
                      placement: placement,
                    ),
              surface: const LiquidGlassPillSurface(),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  for (final placement in [null, ...PillNavActionPlacement.values]) {
    final detached =
        placement != null && placement != PillNavActionPlacement.center;
    testWidgets('one glass layer for every shape, $placement', (tester) async {
      await tester.pumpWidget(_bar(placement));
      final layer = find.byType(AdaptiveLiquidGlassLayer);
      expect(layer, findsOneWidget);
      expect(
        find.descendant(of: layer, matching: find.byType(GlassContainer)),
        findsNWidgets(detached ? 2 : 1),
      );
      expect(
        tester.widget<AdaptiveLiquidGlassLayer>(layer).blendAmount,
        0,
        reason: 'shapes stay apart',
      );
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('paints in the test environment, $brightness', (tester) async {
      await tester.pumpWidget(
        _bar(PillNavActionPlacement.trailing, brightness: brightness),
      );
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Home'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Add',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('the glass follows the bar brightness', (tester) async {
    Color glass() => tester
        .widget<AdaptiveLiquidGlassLayer>(find.byType(AdaptiveLiquidGlassLayer))
        .settings!
        .glassColor;
    await tester.pumpWidget(_bar(null));
    expect(glass(), const Color(0xFFFFFFFF).withValues(alpha: 0.55));
    await tester.pumpWidget(_bar(null, brightness: Brightness.dark));
    expect(glass(), const Color(0xFF363636).withValues(alpha: 0.55));
  });

  testWidgets('the glass is a superellipse with round ends', (tester) async {
    await tester.pumpWidget(_bar(PillNavActionPlacement.trailing));
    for (final glass in tester.widgetList<GlassContainer>(
      find.byType(GlassContainer),
    )) {
      expect(glass.shape, const LiquidRoundedSuperellipse(borderRadius: 34));
    }
  });
}
