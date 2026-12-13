import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';
import 'package:pill_nav_bar_liquid_glass/pill_nav_bar_liquid_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // tool/record_demo.sh builds with RECORDING=true: no system bars on screen.
  if (const bool.fromEnvironment('RECORDING')) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }
  // Only needed for the liquid glass surface.
  await LiquidGlassWidgets.initialize();
  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: const ExampleApp(),
    ),
  );
}

const _tabs = [
  PillNavItem(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home),
    label: 'Home',
  ),
  PillNavItem(
    icon: Icon(Icons.account_balance_wallet_outlined),
    selectedIcon: Icon(Icons.account_balance_wallet),
    label: 'Wallet',
  ),
  PillNavItem(
    icon: Icon(Icons.bar_chart_outlined),
    selectedIcon: Icon(Icons.bar_chart),
    label: 'Stats',
  ),
  PillNavItem(
    icon: Icon(Icons.inbox_outlined),
    selectedIcon: Icon(Icons.inbox),
    label: 'Inbox',
  ),
  PillNavItem(
    icon: Icon(Icons.settings_outlined),
    selectedIcon: Icon(Icons.settings),
    label: 'Settings',
  ),
];

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  var _dark = false;

  @override
  Widget build(BuildContext context) {
    final seed = Colors.indigo;
    return MaterialApp(
      title: 'pill_nav_bar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      // The bar follows the platform brightness by default: give it the
      // app's, which the switch below can change.
      builder: (context, child) => PillNavBarTheme(
        data: PillNavBarThemeData(brightness: Theme.brightnessOf(context)),
        child: child!,
      ),
      home: Home(dark: _dark, onDark: (dark) => setState(() => _dark = dark)),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key, required this.dark, required this.onDark});

  final bool dark;
  final ValueChanged<bool> onDark;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _pages = PageController();
  final _position = ValueNotifier(0.0);
  var _index = 0;
  var _count = 4;
  var _dragging = false;
  PillNavActionPlacement? _placement = PillNavActionPlacement.trailing;
  var _glass = false;

  @override
  void dispose() {
    _pages.dispose();
    _position.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    _pages.jumpToPage(index);
  }

  void _setCount(int count) {
    setState(() => _count = count);
    if (_index >= count) _select(count - 1);
  }

  /// Moves the indicator along while the user swipes between pages.
  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    switch (n) {
      case ScrollStartNotification(dragDetails: _?):
        _dragging = true;
      case ScrollUpdateNotification() when _dragging:
        _position.value = _pages.page!;
      case ScrollEndNotification():
        _dragging = false;
        final page = _pages.page!.round();
        if (page != _index) {
          HapticFeedback.selectionClick();
          setState(() => _index = page);
        }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final controls = _Controls(
      count: _count,
      onCount: _setCount,
      placement: _placement,
      onPlacement: (placement) {
        setState(() => _placement = placement);
        if (placement == PillNavActionPlacement.center && _count.isOdd) {
          _setCount(_count == 5 ? 4 : _count + 1);
        }
      },
      glass: _glass,
      onGlass: (glass) => setState(() => _glass = glass),
      dark: widget.dark,
      onDark: widget.onDark,
    );
    return Scaffold(
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: PageView(
          controller: _pages,
          children: [
            for (var i = 0; i < _count; i++)
              _Page(title: _tabs[i].label, seed: i, header: controls),
          ],
        ),
      ),
      bottomNavigationBar: PillNavBar(
        items: _tabs.take(_count).toList(),
        currentIndex: _index,
        position: MediaQuery.disableAnimationsOf(context) ? null : _position,
        onTap: _select,
        action: _placement == null
            ? null
            : PillNavAction(
                icon: const Icon(Icons.add),
                label: 'New',
                onTap: () => ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(const SnackBar(content: Text('New'))),
                placement: _placement!,
              ),
        surface: _glass
            ? const LiquidGlassPillSurface()
            : const FrostedPillSurface(),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.count,
    required this.onCount,
    required this.placement,
    required this.onPlacement,
    required this.glass,
    required this.onGlass,
    required this.dark,
    required this.onDark,
  });

  final int count;
  final ValueChanged<int> onCount;
  final PillNavActionPlacement? placement;
  final ValueChanged<PillNavActionPlacement?> onPlacement;
  final bool glass;
  final ValueChanged<bool> onGlass;
  final bool dark;
  final ValueChanged<bool> onDark;

  @override
  Widget build(BuildContext context) {
    final center = placement == PillNavActionPlacement.center;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const Text('Tabs'),
            SegmentedButton<int>(
              segments: [
                for (var n = 2; n <= 5; n++)
                  ButtonSegment(
                    value: n,
                    label: Text('$n'),
                    enabled: !center || n.isEven,
                  ),
              ],
              selected: {count},
              onSelectionChanged: (s) => onCount(s.single),
            ),
            const Text('Action'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<PillNavActionPlacement?>(
                segments: [
                  const ButtonSegment(value: null, label: Text('None')),
                  for (final p in PillNavActionPlacement.values)
                    ButtonSegment(value: p, label: Text(p.name)),
                ],
                selected: {placement},
                onSelectionChanged: (s) => onPlacement(s.single),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Liquid glass'),
              value: glass,
              onChanged: onGlass,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark mode'),
              value: dark,
              onChanged: onDark,
            ),
          ],
        ),
      ),
    );
  }
}

/// A colorful page, so there is something behind the bar to blur.
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.seed, required this.header});

  final String title;
  final int seed;
  final Widget header;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        padding.top + 16,
        16,
        padding.bottom + 120,
      ),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        header,
        for (var i = 0; i < 20; i++)
          Container(
            height: 72,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              // Gradients rather than flat colors, so the blur shows.
              gradient: LinearGradient(
                colors: [
                  Colors.primaries[(seed * 3 + i) % Colors.primaries.length],
                  Colors.primaries[(seed * 3 + i + 4) %
                      Colors.primaries.length],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
