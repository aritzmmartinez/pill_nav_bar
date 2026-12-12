import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';
import 'package:pill_nav_bar_liquid_glass/pill_nav_bar_liquid_glass.dart';

Widget _bar(PillNavActionPlacement? placement, {Brightness? brightness}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness ?? Brightness.light),
    home: Scaffold(
      extendBody: true,
      body: const ColoredBox(color: Colors.teal),
      bottomNavigationBar: PillNavBar(
        items: const [
          PillNavItem(icon: Icon(Icons.home), label: 'Home'),
          PillNavItem(icon: Icon(Icons.wallet), label: 'Wallet'),
          PillNavItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          PillNavItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        currentIndex: 0,
        onTap: (_) {},
        action: placement == null
            ? null
            : PillNavAction(
                icon: const Icon(Icons.add),
                label: 'Add',
                onTap: () {},
                placement: placement,
              ),
        surface: const LiquidGlassPillSurface(),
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
      expect(find.byTooltip('Add'), findsOneWidget);
    });
  }

  testWidgets('the glass is a superellipse with round ends', (tester) async {
    await tester.pumpWidget(_bar(PillNavActionPlacement.trailing));
    for (final glass in tester.widgetList<GlassContainer>(
      find.byType(GlassContainer),
    )) {
      expect(glass.shape, const LiquidRoundedSuperellipse(borderRadius: 34));
    }
  });
}
