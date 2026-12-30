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
