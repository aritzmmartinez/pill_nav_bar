import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';

const _labels = ['Home', 'Wallet', 'Stats', 'Inbox', 'Settings'];

// Icons without a font: only their identity matters.
const _circle = IconData(1);
const _add = IconData(2);
const _home = IconData(3);
const _homeOutlined = IconData(4);
const _settings = IconData(5);
const _settingsOutlined = IconData(6);

/// The bar at the bottom of a screen, with no app or design system above.
Widget _screen(
  Widget bar, {
  TextDirection direction = TextDirection.ltr,
  MediaQueryData data = const MediaQueryData(),
}) => Directionality(
  textDirection: direction,
  child: MediaQuery(
    data: data,
    child: Align(alignment: Alignment.bottomCenter, child: bar),
  ),
);

/// The action button, found by its label.
final _actionButton = find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == 'Import CSV',
);

PillNavAction _action(
  PillNavActionPlacement placement, {
  VoidCallback? onTap,
}) => PillNavAction(
  icon: const Icon(_add),
  label: 'Import CSV',
  onTap: onTap ?? () {},
  placement: placement,
);

Widget _bar({
  int count = 4,
  bool reduceMotion = false,
  PillNavActionPlacement? placement = PillNavActionPlacement.trailing,
  VoidCallback? onAction,
  ValueListenable<double>? position,
  PillNavSurface surface = const FrostedPillSurface(),
  PillNavBarThemeData? theme,
  PillNavBarThemeData? inherited,
  bool enableFeedback = true,
  String Function(int index, int count)? tabSemanticsLabel,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness platformBrightness = Brightness.light,
  List<int>? taps,
}) {
  var current = 0;
  final bar = StatefulBuilder(
    builder: (context, setState) => PillNavBar(
      items: [
        for (final label in _labels.take(count))
          PillNavItem(icon: const Icon(_circle), label: label),
      ],
      currentIndex: current,
      onTap: (i) {
        taps?.add(i);
        setState(() => current = i);
      },
      position: position,
      action: placement == null ? null : _action(placement, onTap: onAction),
      surface: surface,
      theme: theme,
      tabSemanticsLabel: tabSemanticsLabel,
      enableFeedback: enableFeedback,
    ),
  );
  return _screen(
    inherited == null ? bar : PillNavBarTheme(data: inherited, child: bar),
    direction: direction,
    data: MediaQueryData(
      disableAnimations: reduceMotion,
      textScaler: TextScaler.linear(textScale),
      platformBrightness: platformBrightness,
    ),
  );
}

Finder get _indicator => find.descendant(
  of: find.byType(PositionedDirectional),
  matching: find.byType(DecoratedBox),
);

double _indicatorX(WidgetTester tester) => tester.getCenter(_indicator).dx;

double _tabX(WidgetTester tester, String label) =>
    tester.getCenter(find.text(label)).dx;

List<Object?> _mockHaptics(WidgetTester tester) {
  final haptics = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    },
  );
  return haptics;
}

/// Records the shapes a bar asks for and how often it builds the layer.
class _SpySurface extends PillNavSurface {
  _SpySurface();

  var layers = 0;
  final shapes = <PillNavShape>[];

  @override
  Widget buildLayer(BuildContext context, Widget child) {
    layers++;
    return child;
  }

  @override
  Widget buildSurface(BuildContext context, PillNavShape shape, Widget child) {
    shapes.add(shape);
    return KeyedSubtree(key: ValueKey(shape), child: child);
  }
}

void main() {
  testWidgets('the indicator springs under the tapped tab', (tester) async {
    await tester.pumpWidget(_bar());
    await tester.tap(find.text('Inbox'));
    await tester.pump(const Duration(milliseconds: 50));
    final target = _tabX(tester, 'Inbox');
    expect(_indicatorX(tester), lessThan(target - 1), reason: 'still moving');
    await tester.pumpAndSettle();
    expect(_indicatorX(tester), moreOrLessEquals(target, epsilon: 0.5));
  });

  group('the indicator ends under the tapped tab', () {
    for (final count in [2, 3, 4, 5]) {
      testWidgets('with $count tabs', (tester) async {
        await tester.pumpWidget(_bar(count: count));
        for (final label in _labels.take(count).toList().reversed) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(
            _indicatorX(tester),
            moreOrLessEquals(_tabX(tester, label), epsilon: 0.5),
          );
        }
      });
    }
    for (final count in [2, 4]) {
      testWidgets('with $count tabs and the action in the center', (
        tester,
      ) async {
        await tester.pumpWidget(
          _bar(count: count, placement: PillNavActionPlacement.center),
        );
        for (final label in _labels.take(count).toList().reversed) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(
            _indicatorX(tester),
            moreOrLessEquals(_tabX(tester, label), epsilon: 0.5),
          );
        }
      });
    }
  });

  testWidgets('with reduce motion the indicator jumps', (tester) async {
    await tester.pumpWidget(_bar(reduceMotion: true));
    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(_tabX(tester, 'Stats'), epsilon: 0.5),
    );
  });

  testWidgets('the indicator follows position', (tester) async {
    final position = ValueNotifier(0.0);
    addTearDown(position.dispose);
    await tester.pumpWidget(_bar(position: position));
    position.value = 2;
    await tester.pump();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(_tabX(tester, 'Stats'), epsilon: 0.5),
    );
    position.value = 0.5;
    await tester.pump();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(
        (_tabX(tester, 'Home') + _tabX(tester, 'Wallet')) / 2,
        epsilon: 0.5,
      ),
    );
  });

  testWidgets('with the action in the center, the indicator crosses it '
      'following position', (tester) async {
    final position = ValueNotifier(0.0);
    addTearDown(position.dispose);
    await tester.pumpWidget(
      _bar(position: position, placement: PillNavActionPlacement.center),
    );
    position.value = 2;
    await tester.pump();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(_tabX(tester, 'Stats'), epsilon: 0.5),
    );
    position.value = 1.5;
    await tester.pump();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(tester.getCenter(_actionButton).dx, epsilon: 0.5),
    );
  });

  testWidgets('a tab scales while pressed and clicks on tap', (tester) async {
    final haptics = _mockHaptics(tester);
    await tester.pumpWidget(_bar());
    final scale = find.ancestor(
      of: find.text('Wallet'),
      matching: find.byType(AnimatedScale),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Wallet')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale).scale, 0.92);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale).scale, 1);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('the selected tab can be tapped again, without a click', (
    tester,
  ) async {
    final haptics = _mockHaptics(tester);
    final taps = <int>[];
    await tester.pumpWidget(_bar(taps: taps));
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(taps, [0]);
    expect(haptics, isEmpty);
  });

  testWidgets('the action shrinks while pressed, without a click', (
    tester,
  ) async {
    final haptics = _mockHaptics(tester);
    var actions = 0;
    await tester.pumpWidget(_bar(onAction: () => actions++));
    final scale = find.descendant(
      of: _actionButton,
      matching: find.byType(AnimatedScale),
    );
    final gesture = await tester.startGesture(tester.getCenter(_actionButton));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale).scale, 0.92);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(actions, 1);
    expect(haptics, isEmpty);
  });

  testWidgets('enableFeedback false turns the click off', (tester) async {
    final haptics = _mockHaptics(tester);
    await tester.pumpWidget(_bar(enableFeedback: false));
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
  });

  testWidgets('selectedIcon replaces the icon of the selected tab', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        PillNavBar(
          items: const [
            PillNavItem(
              icon: Icon(_homeOutlined),
              selectedIcon: Icon(_home),
              label: 'Home',
            ),
            PillNavItem(
              icon: Icon(_settingsOutlined),
              selectedIcon: Icon(_settings),
              label: 'Settings',
            ),
          ],
          currentIndex: 0,
          onTap: (_) {},
        ),
      ),
    );
    expect(find.byIcon(_home), findsOneWidget);
    expect(find.byIcon(_settingsOutlined), findsOneWidget);
  });

  group('semantics', () {
    testWidgets('tabs are tabs, selected or not, with their position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_bar());
      expect(
        tester.getSemantics(find.text('Home')),
        isSemantics(
          label: 'Home\nTab 1 of 4',
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      final wallet = tester.getSemantics(find.text('Wallet'));
      expect(
        wallet,
        isSemantics(
          label: 'Wallet\nTab 2 of 4',
          isSelected: false,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      expect(wallet.getSemanticsData().role, SemanticsRole.tab);
      handle.dispose();
    });

    testWidgets('tabSemanticsLabel translates the positions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _bar(tabSemanticsLabel: (i, n) => 'Pestaña ${i + 1} de $n'),
      );
      expect(
        tester.getSemantics(find.text('Wallet')),
        isSemantics(
          label: 'Wallet\nPestaña 2 de 4',
          isSelected: false,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    for (final placement in PillNavActionPlacement.values) {
      testWidgets('the action is a button with its label, $placement', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_bar(placement: placement));
        expect(find.bySemanticsLabel('Import CSV'), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Import CSV')),
          isSemantics(label: 'Import CSV', isButton: true, hasTapAction: true),
        );
        // The tab bar holds tabs only, or Flutter's role checks fail.
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  });

  testWidgets('right-to-left puts the first tab on the right', (tester) async {
    await tester.pumpWidget(
      _bar(
        direction: TextDirection.rtl,
        placement: PillNavActionPlacement.leading,
      ),
    );
    expect(_tabX(tester, 'Home'), greaterThan(_tabX(tester, 'Wallet')));
    expect(
      _indicatorX(tester),
      moreOrLessEquals(_tabX(tester, 'Home'), epsilon: 0.5),
    );
    expect(
      tester.getCenter(_actionButton).dx,
      greaterThan(_tabX(tester, 'Home')),
      reason: 'leading is on the right',
    );
    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(
      _indicatorX(tester),
      moreOrLessEquals(_tabX(tester, 'Inbox'), epsilon: 0.5),
    );
  });

  testWidgets('labels scale only up to maxTextScaleFactor', (tester) async {
    await tester.pumpWidget(_bar(textScale: 2));
    final context = tester.element(find.text('Home'));
    expect(MediaQuery.textScalerOf(context).scale(10), 13);
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });

  group('asserts', () {
    PillNavBar bar(int count, [PillNavActionPlacement? placement]) =>
        PillNavBar(
          items: [
            for (final label in _labels.take(count))
              PillNavItem(icon: const Icon(_circle), label: label),
          ],
          currentIndex: 0,
          onTap: (_) {},
          action: placement == null ? null : _action(placement),
        );

    test('from 2 to 5 tabs', () {
      expect(() => bar(1), throwsAssertionError);
      expect(
        () => PillNavBar(
          items: [
            for (var i = 0; i < 6; i++)
              PillNavItem(icon: const Icon(_circle), label: '$i'),
          ],
          currentIndex: 0,
          onTap: (_) {},
        ),
        throwsAssertionError,
      );
      expect(() => bar(2), returnsNormally);
      expect(() => bar(5), returnsNormally);
    });

    testWidgets('center needs an even number of tabs', (tester) async {
      await tester.pumpWidget(
        _bar(count: 3, placement: PillNavActionPlacement.center),
      );
      final error = tester.takeException();
      expect(error, isAssertionError);
      expect('$error', contains('even number of items'));
    });
  });

  group('the action button', () {
    Rect pill(WidgetTester tester) =>
        tester.getRect(find.byKey(const ValueKey(PillNavShape.pill)));
    Rect action(WidgetTester tester) => tester.getRect(_actionButton);
    List<double> tabWidths(WidgetTester tester) => [
      for (final label in _labels.take(4))
        tester
            .getRect(
              find
                  .ancestor(
                    of: find.text(label),
                    matching: find.byType(Expanded),
                  )
                  .first,
            )
            .width,
    ];

    testWidgets('trails the pill as a circle as high as it, a gap away', (
      tester,
    ) async {
      await tester.pumpWidget(_bar(surface: _SpySurface()));
      final p = pill(tester);
      final a = action(tester);
      expect(a.height, 68);
      expect(a.width, a.height);
      expect(a.top, p.top);
      expect(a.left - p.right, 10);
      expect(tabWidths(tester).toSet(), hasLength(1), reason: 'equal tabs');
    });

    testWidgets('can lead the pill', (tester) async {
      await tester.pumpWidget(
        _bar(surface: _SpySurface(), placement: PillNavActionPlacement.leading),
      );
      expect(pill(tester).left - action(tester).right, 10);
    });

    testWidgets('can sit above the end of the pill', (tester) async {
      await tester.pumpWidget(
        _bar(surface: _SpySurface(), placement: PillNavActionPlacement.above),
      );
      final p = pill(tester);
      final a = action(tester);
      expect(p.top - a.bottom, 10);
      expect(a.right, p.right);
    });

    testWidgets('can sit inside the pill, between the middle tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        _bar(surface: _SpySurface(), placement: PillNavActionPlacement.center),
      );
      final a = action(tester);
      expect(pill(tester).contains(a.center), isTrue);
      expect(a.left, greaterThan(_tabX(tester, 'Wallet')));
      expect(a.right, lessThan(_tabX(tester, 'Stats')));
      expect(tabWidths(tester).toSet(), hasLength(1), reason: 'equal tabs');
    });

    testWidgets('leaves no room when there is none', (tester) async {
      await tester.pumpWidget(_bar(surface: _SpySurface(), placement: null));
      expect(_actionButton, findsNothing);
      final p = pill(tester);
      final tabs = tabWidths(tester);
      expect(tabs.toSet(), hasLength(1));
      expect(tabs.first * 4 + 2 * 12, moreOrLessEquals(p.width));
    });
  });

  group('the surface', () {
    final expected = {
      null: [PillNavShape.pill],
      PillNavActionPlacement.center: [PillNavShape.pill],
      PillNavActionPlacement.leading: [PillNavShape.circle, PillNavShape.pill],
      PillNavActionPlacement.trailing: [PillNavShape.pill, PillNavShape.circle],
      PillNavActionPlacement.above: [PillNavShape.pill, PillNavShape.circle],
    };
    for (final MapEntry(key: placement, value: shapes) in expected.entries) {
      testWidgets('builds one layer and $shapes for $placement', (
        tester,
      ) async {
        final surface = _SpySurface();
        await tester.pumpWidget(_bar(surface: surface, placement: placement));
        expect(surface.layers, 1);
        expect(surface.shapes.toSet(), shapes.toSet());
        expect(surface.shapes, hasLength(shapes.length));
        for (final shape in shapes) {
          expect(
            find.descendant(
              of: find.byKey(ValueKey(shape)),
              matching: shape == PillNavShape.pill
                  ? find.text('Home')
                  : find.byIcon(_add),
            ),
            findsOneWidget,
          );
        }
      });
    }

    testWidgets('frosted by default', (tester) async {
      await tester.pumpWidget(_bar());
      expect(find.byType(BackdropFilter), findsNWidgets(2));
    });
  });

  group('theme', () {
    Color labelColor(WidgetTester tester, String label) =>
        tester.widget<Text>(find.text(label)).style!.color!;
    Color tint(WidgetTester tester) =>
        ((tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(BackdropFilter),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration)
                as ShapeDecoration)
            .color!;

    for (final brightness in Brightness.values) {
      testWidgets('derives from the platform brightness, $brightness', (
        tester,
      ) async {
        await tester.pumpWidget(_bar(platformBrightness: brightness));
        final fallback = PillNavBarThemeData.fallback(brightness);
        expect(labelColor(tester, 'Home'), fallback.selectedColor);
        expect(labelColor(tester, 'Wallet'), fallback.unselectedColor);
      });
    }

    testWidgets('a brightness in the theme wins over the platform', (
      tester,
    ) async {
      await tester.pumpWidget(_bar());
      final light = tint(tester);
      await tester.pumpWidget(
        _bar(inherited: const PillNavBarThemeData(brightness: Brightness.dark)),
      );
      final dark = PillNavBarThemeData.fallback(Brightness.dark);
      expect(labelColor(tester, 'Home'), dark.selectedColor);
      expect(tint(tester), isNot(light), reason: 'the surface follows it');
    });

    testWidgets('labels take the DefaultTextStyle', (tester) async {
      await tester.pumpWidget(
        DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Inter', letterSpacing: 0.2),
          child: _bar(),
        ),
      );
      final style = tester.widget<Text>(find.text('Home')).style!;
      expect(style.fontFamily, 'Inter');
      expect(style.letterSpacing, 0.2);
      expect(style.fontSize, 11);
    });

    testWidgets('the inherited theme wins over the defaults', (tester) async {
      await tester.pumpWidget(
        _bar(
          inherited: const PillNavBarThemeData(
            selectedColor: Color(0xFF00FF00),
            height: 60,
          ),
        ),
      );
      expect(labelColor(tester, 'Home'), const Color(0xFF00FF00));
      expect(tester.getSize(_actionButton).height, 60);
    });

    testWidgets('the widget parameter wins over the inherited theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _bar(
          inherited: const PillNavBarThemeData(
            selectedColor: Color(0xFF00FF00),
            height: 60,
          ),
          theme: const PillNavBarThemeData(selectedColor: Color(0xFFFF0000)),
        ),
      );
      expect(labelColor(tester, 'Home'), const Color(0xFFFF0000));
      expect(tester.getSize(_actionButton).height, 60);
    });

    test('lerps', () {
      const a = PillNavBarThemeData(
        height: 60,
        indicatorColor: Color(0xFF000000),
      );
      const b = PillNavBarThemeData(
        height: 80,
        indicatorColor: Color(0xFFFFFFFF),
      );
      final mid = PillNavBarThemeData.lerp(a, b, 0.5)!;
      expect(mid.height, 70);
      expect(
        mid.indicatorColor,
        Color.lerp(a.indicatorColor, b.indicatorColor, 0.5),
      );
    });
  });
}
