# Example

```dart
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pill_nav_bar/pill_nav_bar.dart';
import 'package:pill_nav_bar_liquid_glass/pill_nav_bar_liquid_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: const MaterialApp(home: Home()),
    ),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: ListView(
        children: [
          for (final color in Colors.primaries)
            Container(height: 120, color: color),
        ],
      ),
      bottomNavigationBar: PillNavBar(
        items: const [
          PillNavItem(icon: Icon(Icons.home), label: 'Home'),
          PillNavItem(icon: Icon(Icons.search), label: 'Search'),
          PillNavItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        action: PillNavAction(
          icon: const Icon(Icons.add),
          label: 'New',
          onTap: () {},
        ),
        surface: const LiquidGlassPillSurface(),
      ),
    );
  }
}
```

The [pill_nav_bar example](https://github.com/aritzmmartinez/pill_nav_bar/tree/main/packages/pill_nav_bar/example)
switches between the frosted and the liquid glass surfaces.
