import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';
import 'calendar_screen.dart';
import 'explore_screen.dart';
import 'places_screen.dart';
import 'search_screen.dart';

/// Black frame, rounded content panel, tab bar underneath.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  final _visited = {0};

  static const _tabs = [
    ('Calendar', LucideIcons.calendarDays, Icons.calendar_month_rounded),
    ('Places', LucideIcons.map, Icons.map_rounded),
    ('Explore', LucideIcons.newspaper, LucideIcons.newspaper),
    ('Search', LucideIcons.search, LucideIcons.search),
  ];

  static const _screens = [
    CalendarScreen(), PlacesScreen(), ExploreScreen(), SearchScreen(),
  ];

  void _select(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: darkStatusIcons,
      child: Scaffold(
        backgroundColor: OrbitColors.shell,
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: ClipRSuperellipse(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(OrbitRadius.panel)),
                child: ColoredBox(
                  color: OrbitColors.cream,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final (i, screen) in _screens.indexed)
                        if (_visited.contains(i)) _TabLayer(active: i == _index, child: screen),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(38, 0, 38, bottom),
              child: SizedBox(
                height: 66,
                child: Row(
                  children: [
                    for (final (i, (label, icon, active)) in _tabs.indexed)
                      Expanded(
                        child: Pressable(
                          scale: 0.9,
                          selected: i == _index,
                          onTap: () => _select(i),
                          child: _TabItem(
                            label: label,
                            icon: i == _index ? active : icon,
                            on: i == _index,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.label, required this.icon, required this.on});
  final String label;
  final IconData icon;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final color = on ? Colors.white : OrbitColors.tabIdle;
    return Column(
      children: [
        const SizedBox(height: 13),
        Icon(icon, size: 25, color: color),
        const SizedBox(height: 5),
        Text(label, maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
          style: OrbitText.tab.copyWith(color: color),
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2)),
      ],
    );
  }
}

/// Keeps each tab alive and cross-fades between them.
class _TabLayer extends StatelessWidget {
  const _TabLayer({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !active,
    child: ExcludeSemantics(
      excluding: !active,
      child: AnimatedOpacity(
        opacity: active ? 1 : 0,
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOut,
        child: AnimatedScale(
          scale: active ? 1 : 0.985,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: TickerMode(enabled: active, child: child),
        ),
      ),
    ),
  );
}
