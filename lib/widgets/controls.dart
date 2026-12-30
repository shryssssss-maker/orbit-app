import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';

ShapeBorder squircle(double r, {BorderSide side = BorderSide.none}) =>
    RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(r), side: side);

class OrbitCard extends StatelessWidget {
  const OrbitCard({
    super.key, required this.child, this.padding = const EdgeInsets.all(12),
    this.radius = OrbitRadius.card,
  });
  final double radius;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: OrbitColors.surface, shape: squircle(radius, side: hairline)),
    child: Padding(padding: padding, child: child),
  );
}

class RoundIcon extends StatelessWidget {
  const RoundIcon({
    super.key, required this.icon, required this.label, required this.onTap,
    this.size = 40, this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    scale: 0.9,
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: Container(
          width: size, height: size,
          decoration: ShapeDecoration(
            color: color ?? OrbitColors.surface, shape: squircle(15, side: hairline)),
          child: Icon(icon, size: 20, color: OrbitColors.text),
        ),
      ),
    ),
  );
}

class OrbitChip extends StatelessWidget {
  const OrbitChip({
    super.key, required this.label, required this.icon, required this.onTap,
    this.iconColor, this.count, this.selected = false,
  });
  final String label;
  final IconData icon;
  final Color? iconColor;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? OrbitColors.onFill : OrbitColors.text;
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: ShapeDecoration(
          color: selected ? OrbitColors.fill : OrbitColors.surface,
          shape: squircle(15, side: BorderSide(
            color: selected ? OrbitColors.fill : OrbitColors.line, width: 1.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? fg : OrbitColors.text2),
            SizedBox(width: 6),
            Text(label, style: OrbitText.label.copyWith(color: fg, fontSize: 13, letterSpacing: -0.25)),
            if (count != null) ...[
              const SizedBox(width: 4),
              Text('($count)', style: OrbitText.label.copyWith(
                fontSize: 13, letterSpacing: -0.25, fontWeight: FontWeight.w500,
                color: selected ? OrbitColors.onFill.withValues(alpha: 0.6) : OrbitColors.text2)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Text tabs with an underline that springs between them.
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key, required this.tabs, required this.index, required this.onChanged,
  });
  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth / tabs.length;
      return SizedBox(
        height: 58,
        child: Stack(
          children: [
            Row(
              children: [
                for (final (i, tab) in tabs.indexed)
                  Expanded(
                    child: Pressable(
                      onTap: () => onChanged(i),
                      selected: i == index,
                      child: Center(
                        child: Text(tab, style: OrbitText.label.copyWith(
                          color: OrbitColors.text, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              bottom: 0, left: 0,
              child: SingleMotionBuilder(
                motion: const CupertinoMotion.snappy(),
                value: index * w,
                builder: (context, x, child) =>
                    Transform.translate(offset: Offset(x, 0), child: child),
                child: Container(
                  width: w, height: 3,
                  decoration: ShapeDecoration(
                    color: OrbitColors.fill, shape: StadiumBorder()),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// A menu that grows out of the button that opened it.
Future<void> showOrbitMenu(
  BuildContext anchor, List<({IconData icon, String label, VoidCallback onTap})> items,
) {
  final box = anchor.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  return Navigator.of(anchor, rootNavigator: true).push(_MenuRoute(rect, items));
}

class _MenuRoute extends PopupRoute<void> {
  _MenuRoute(this.anchor, this.items);
  final Rect anchor;
  final List<({IconData icon, String label, VoidCallback onTap})> items;

  @override
  Color? get barrierColor => const Color(0x1F000000);
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => 'Close menu';
  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> _) {
    final scale = CurvedAnimation(
      parent: animation, curve: const Cubic(0.2, 1.25, 0.35, 1), reverseCurve: Curves.easeIn);
    return Stack(
      children: [
        Positioned(
          top: anchor.bottom + 2,
          right: MediaQuery.sizeOf(context).width - anchor.right + 4,
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.45)),
            child: ScaleTransition(
              scale: Tween(begin: 0.25, end: 1.0).animate(scale),
              alignment: Alignment.topRight,
              child: Material(
                color: OrbitColors.surface,
                elevation: 18,
                shadowColor: Colors.black45,
                shape: squircle(20, side: hairline),
                clipBehavior: Clip.antiAlias,
                child: IntrinsicWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in items)
                        Pressable(
                          scale: 0.98,
                          onTap: () {
                            Navigator.of(context).pop();
                            item.onTap();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                            child: Row(
                              children: [
                                Icon(item.icon, size: 18, color: OrbitColors.text),
                                SizedBox(width: 12),
                                Text(item.label, style: OrbitText.label),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(32, 56, 32, 32),
    child: Column(
      children: [
        Icon(LucideIcons.calendarDays, size: 28, color: OrbitColors.text3),
        SizedBox(height: 12),
        Text(title, style: OrbitText.row, textAlign: TextAlign.center),
        if (action != null) ...[
          const SizedBox(height: 16),
          OrbitChip(label: action!, icon: LucideIcons.arrowRight, onTap: onAction!),
        ],
      ],
    ),
  );
}

/// The little street-map tile that stands in for a place.
class PlaceTile extends StatelessWidget {
  const PlaceTile({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRSuperellipse(
    borderRadius: BorderRadius.circular(size * 0.33),
    child: CustomPaint(
      painter: _StreetsPainter(
        OrbitColors.dark.value ? Palette.graphite : const Color(0xFFEDEDEA),
        OrbitColors.dark.value ? Palette.ink : const Color(0xFFFFFFFF)),
      child: SizedBox.square(
        dimension: size,
        child: Icon(Icons.location_on_rounded, size: size * 0.5, color: OrbitColors.accent),
      ),
    ),
  );
}

class _StreetsPainter extends CustomPainter {
  const _StreetsPainter(this.color, this.road);
  final Color color, road;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = color);
    final stroke = Paint()
      ..color = road
      ..strokeWidth = s.width * 0.07;
    void line(double x1, double y1, double x2, double y2) => canvas.drawLine(
      Offset(x1 * s.width, y1 * s.height), Offset(x2 * s.width, y2 * s.height), stroke);
    line(0, 0.3, 1, 0.22);
    line(0, 0.74, 1, 0.82);
    line(0.26, 0, 0.2, 1);
    line(0.76, 0, 0.84, 1);
    line(0.76, 0.24, 1, 0.55);
  }

  @override
  bool shouldRepaint(_StreetsPainter old) => old.color != color;
}
