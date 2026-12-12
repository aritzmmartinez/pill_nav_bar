import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pill_nav_bar_theme.dart';
import 'pill_nav_surface.dart';

/// A tab of a [PillNavBar].
@immutable
class PillNavItem {
  /// Creates a tab with an [icon] and a [label].
  const PillNavItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });

  /// The tab's icon, usually an [Icon]. The bar sets its color and size
  /// through [IconTheme].
  final Widget icon;

  /// The icon shown while the tab is selected; [icon] when `null`.
  final Widget? selectedIcon;

  /// The text under the icon, also read by screen readers.
  final String label;
}

/// Where a [PillNavBar] puts its [PillNavAction].
enum PillNavActionPlacement {
  /// Inside the pill, between the two middle tabs, as a filled circle.
  ///
  /// The bar needs an even number of tabs for this placement.
  center,

  /// Before the pill (on the left in left-to-right text), as a circle of
  /// its own as high as the pill.
  leading,

  /// After the pill (on the right in left-to-right text), as a circle of
  /// its own as high as the pill.
  trailing,

  /// Above the end of the pill, like a floating action button.
  above,
}

/// The action button of a [PillNavBar]: one main action beside the tabs,
/// such as "New" or "Add".
@immutable
class PillNavAction {
  /// Creates an action button.
  const PillNavAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.placement = PillNavActionPlacement.trailing,
  });

  /// The button's icon, usually an [Icon]. The bar sets its color and size
  /// through [IconTheme].
  final Widget icon;

  /// What the button does, read by screen readers.
  final String label;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Where the button sits.
  final PillNavActionPlacement placement;
}

/// A floating pill of 2 to 5 tabs with an indicator that springs to the
/// selected one, and an optional [PillNavAction].
///
/// In a Material app, put it in `Scaffold.bottomNavigationBar`, with
/// `Scaffold.extendBody` set so that content scrolls under the floating pill:
///
/// ```dart
/// Scaffold(
///   extendBody: true,
///   body: pages[index],
///   bottomNavigationBar: PillNavBar(
///     items: const [
///       PillNavItem(icon: Icon(Icons.home_outlined), label: 'Home'),
///       PillNavItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
///     ],
///     currentIndex: index,
///     onTap: (i) => setState(() => index = i),
///   ),
/// )
/// ```
///
/// The bar keeps a minimum margin inside a [SafeArea], and its labels
/// follow the system text scale up to
/// [PillNavBarThemeData.maxTextScaleFactor].
///
/// Each tab is announced as a selected or unselected tab, with its position
/// from [tabSemanticsLabel] ("Tab 2 of 4" by default).
///
/// The bar depends on no design system: it looks the same in a Material, a
/// Cupertino or a plain [WidgetsApp], themed by [PillNavBarTheme].
class PillNavBar extends StatelessWidget {
  /// Creates a bar of [items] with [currentIndex] selected.
  const PillNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.position,
    this.action,
    this.surface = const FrostedPillSurface(),
    this.theme,
    this.tabSemanticsLabel,
    this.enableFeedback = true,
  }) : assert(
         items.length >= 2 && items.length <= 5,
         'PillNavBar needs from 2 to 5 items.',
       ),
       assert(
         currentIndex >= 0 && currentIndex < items.length,
         'PillNavBar.currentIndex must be the index of one of its items.',
       );

  /// The tabs, from 2 to 5.
  final List<PillNavItem> items;

  /// The index of the selected tab in [items].
  final int currentIndex;

  /// Called with the index of a tab when it is tapped, including the
  /// selected one (to scroll its page back to the top, for instance).
  final ValueChanged<int> onTap;

  /// Where the indicator is, as a tab index that may be fractional, while
  /// it follows something other than [currentIndex].
  ///
  /// Pass the page of a [PageView] here so the indicator slides along as
  /// the user swipes between pages; when [currentIndex] changes the
  /// indicator springs to it as usual. When `null`, the indicator only
  /// follows [currentIndex].
  final ValueListenable<double>? position;

  /// The action button; when `null` the bar has none and leaves no room for
  /// it.
  final PillNavAction? action;

  /// How the pill and a detached action button are drawn.
  ///
  /// Defaults to a [FrostedPillSurface].
  final PillNavSurface surface;

  /// Overrides the nearest [PillNavBarTheme] for this bar.
  final PillNavBarThemeData? theme;

  /// The position of a tab that screen readers announce after its label,
  /// given the tab's [index] in [items] (from 0) and their [count].
  ///
  /// Defaults to "Tab 2 of 4", in English: pass a translation in other
  /// languages.
  final String Function(int index, int count)? tabSemanticsLabel;

  /// Whether selecting another tab gives haptic feedback
  /// ([HapticFeedback.selectionClick]). The action button never does.
  final bool enableFeedback;

  /// The width of the action button inside the pill, with
  /// [PillNavActionPlacement.center].
  static const double _inlineActionExtent = 44;

  /// The pill's inner padding at the start and end.
  static const double _pillPadding = 12;

  @override
  Widget build(BuildContext context) {
    // Below this theme, PillNavBarTheme.of (in a surface, for instance)
    // gives what the bar uses, its own theme included.
    return PillNavBarTheme(
      data: resolvePillNavBarTheme(context, theme),
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final t = PillNavBarTheme.of(context);
    final height = t.height!;
    final count = items.length;
    final action = this.action;
    final inline = action?.placement == PillNavActionPlacement.center;
    assert(
      !inline || count.isEven,
      'PillNavActionPlacement.center needs an even number of items, '
      'so that the action sits between the two middle tabs.',
    );
    final tabPosition = tabSemanticsLabel ?? _englishPosition;

    void select(int index) {
      if (enableFeedback && index != currentIndex) {
        HapticFeedback.selectionClick();
      }
      onTap(index);
    }

    Widget tab(int i) => Expanded(
      child: _Tab(
        item: items[i],
        selected: i == currentIndex,
        semanticLabel: '${items[i].label}\n${tabPosition(i, count)}',
        theme: t,
        onTap: () => select(i),
      ),
    );

    final pill = SizedBox(
      height: height,
      child: surface.buildSurface(
        context,
        PillNavShape.pill,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _pillPadding),
          child: LayoutBuilder(
            builder: (context, box) {
              final inlineActionExtent = inline ? _inlineActionExtent : 0.0;
              return Stack(
                fit: StackFit.expand,
                children: [
                  _SlidingIndicator(
                    index: currentIndex,
                    position: position,
                    tabExtent: (box.maxWidth - inlineActionExtent) / count,
                    inlineActionExtent: inlineActionExtent,
                    // The tab after which the inline action sits.
                    inlineActionAfter: count ~/ 2 - 1,
                    color: t.indicatorColor!,
                    spring: t.spring!,
                  ),
                  // Only tabs in the tab bar: an inline action is laid over
                  // the gap left for it, outside the tab bar's semantics.
                  Semantics(
                    container: true,
                    role: SemanticsRole.tabBar,
                    explicitChildNodes: true,
                    child: Row(
                      children: [
                        for (var i = 0; i < count; i++) ...[
                          if (inline && i == count ~/ 2)
                            const SizedBox(width: _inlineActionExtent),
                          tab(i),
                        ],
                      ],
                    ),
                  ),
                  if (inline)
                    Center(
                      child: _ActionButton(
                        action: action!,
                        theme: t,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: t.actionColor,
                            shape: const CircleBorder(),
                          ),
                          child: SizedBox.square(
                            dimension: _inlineActionExtent,
                            child: _icon(
                              action.icon,
                              t.actionForegroundColor!,
                              t,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );

    Widget detached() => _ActionButton(
      action: action!,
      theme: t,
      child: SizedBox.square(
        dimension: height,
        child: surface.buildSurface(
          context,
          PillNavShape.circle,
          _icon(action.icon, t.actionColor!, t),
        ),
      ),
    );

    final gap = t.gap!;
    final bar = switch (action?.placement) {
      null || PillNavActionPlacement.center => pill,
      PillNavActionPlacement.leading => Row(
        spacing: gap,
        children: [
          detached(),
          Expanded(child: pill),
        ],
      ),
      PillNavActionPlacement.trailing => Row(
        spacing: gap,
        children: [
          Expanded(child: pill),
          detached(),
        ],
      ),
      PillNavActionPlacement.above => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: gap,
        children: [detached(), pill],
      ),
    };

    return SafeArea(
      top: false,
      minimum: t.margin!.resolve(Directionality.of(context)),
      // The bar keeps its height: text inside it scales only so far.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: t.maxTextScaleFactor!,
        child: surface.buildLayer(context, bar),
      ),
    );
  }
}

String _englishPosition(int index, int count) => 'Tab ${index + 1} of $count';

Widget _icon(Widget icon, Color color, PillNavBarThemeData theme) => Center(
  child: IconTheme.merge(
    data: IconThemeData(color: color, size: theme.iconSize),
    child: icon,
  ),
);

/// Moves the indicator with a spring to [index], or follows [position].
class _SlidingIndicator extends StatefulWidget {
  const _SlidingIndicator({
    required this.index,
    required this.position,
    required this.tabExtent,
    required this.inlineActionExtent,
    required this.inlineActionAfter,
    required this.color,
    required this.spring,
  });

  final int index;
  final ValueListenable<double>? position;
  final double tabExtent;

  /// The width of the action button between the middle tabs, or 0.
  final double inlineActionExtent;

  /// The index of the tab the inline action follows.
  final int inlineActionAfter;
  final Color color;
  final SpringDescription spring;

  @override
  State<_SlidingIndicator> createState() => _SlidingIndicatorState();
}

class _SlidingIndicatorState extends State<_SlidingIndicator>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );

  @override
  void initState() {
    super.initState();
    widget.position?.addListener(_follow);
  }

  void _follow() => _position.value = widget.position!.value;

  @override
  void didUpdateWidget(_SlidingIndicator old) {
    super.didUpdateWidget(old);
    if (widget.position != old.position) {
      old.position?.removeListener(_follow);
      widget.position?.addListener(_follow);
    }
    if (widget.index == old.index) return;
    final target = widget.index.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = target;
    } else {
      _position.animateWith(
        SpringSimulation(
          widget.spring,
          _position.value,
          target,
          _position.velocity,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.position?.removeListener(_follow);
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _position,
      builder: (context, indicator) {
        final t = _position.value;
        final passed = clampDouble(t - widget.inlineActionAfter, 0, 1);
        return PositionedDirectional(
          start: t * widget.tabExtent + widget.inlineActionExtent * passed,
          top: 0,
          bottom: 0,
          width: widget.tabExtent,
          child: indicator!,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: widget.color,
            shape: const StadiumBorder(),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.semanticLabel,
    required this.theme,
    required this.onTap,
  });

  final PillNavItem item;
  final bool selected;
  final String semanticLabel;
  final PillNavBarThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? theme.selectedColor! : theme.unselectedColor!;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: selected,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: _Pressable(
        scale: theme.pressedScale!,
        onTap: onTap,
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color, size: theme.iconSize),
                child: selected ? item.selectedIcon ?? item.icon : item.icon,
              ),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.labelStyle!.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.action,
    required this.theme,
    required this.child,
  });

  final PillNavAction action;
  final PillNavBarThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: action.label,
      onTap: action.onTap,
      excludeSemantics: true,
      child: _Pressable(
        scale: theme.pressedScale!,
        onTap: action.onTap,
        child: child,
      ),
    );
  }
}

/// Shrinks its child to [scale] while pressed, without a ripple.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.scale,
    required this.onTap,
    required this.child,
  });

  final double scale;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  var _down = false;

  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _press(true),
      onTapUp: (_) => _press(false),
      onTapCancel: () => _press(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
