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
      value: pageStatusIcons,
      child: Scaffold(
        backgroundColor: OrbitColors.shell,
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: ClipRSuperellipse(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(OrbitRadius.panel)),
                child: Container(
                  color: OrbitColors.page,
                  // The curve stays readable when the page is as dark as the bar.
                  foregroundDecoration: ShapeDecoration(shape: _PanelEdge(hairline)),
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
    final color = on ? Palette.paper : OrbitColors.tabIdle;
    return Column(
      children: [
        SizedBox(height: 13),
        Icon(icon, size: 25, color: on ? Palette.volt : color),
        SizedBox(height: 5),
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

/// Only the bottom curve of the panel, fading out as it climbs the sides.
class _PanelEdge extends ShapeBorder {
  const _PanelEdge(this.side);
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);
  @override
  ShapeBorder scale(double t) => _PanelEdge(side.scale(t));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    const r = OrbitRadius.panel;
    final band = Rect.fromLTRB(rect.left, rect.bottom - r, rect.right, rect.bottom);
    canvas.save();
    canvas.clipRect(band);
    canvas.drawRSuperellipse(
      RSuperellipse.fromRectAndCorners(
        rect.deflate(0.6),
        bottomLeft: const Radius.circular(r), bottomRight: const Radius.circular(r)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [side.color.withValues(alpha: 0), side.color],
        ).createShader(band));
    canvas.restore();
  }
}
