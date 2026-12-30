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
      color: OrbitColors.surface, shape: squircle(radius)),
    child: Padding(padding: padding, child: child),
  );
}

class RoundIcon extends StatelessWidget {
  const RoundIcon({
    super.key, required this.icon, required this.label, required this.onTap,
    this.size = 40, this.color = OrbitColors.surface,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final Color color;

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
          decoration: ShapeDecoration(color: color, shape: squircle(15)),
          child: Icon(icon, size: 20, color: OrbitColors.ink),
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
    final fg = selected ? Colors.white : OrbitColors.ink;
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
            Icon(icon, size: 16, color: selected ? fg : iconColor ?? fg),
            const SizedBox(width: 6),
            Text(label, style: OrbitText.label.copyWith(color: fg, fontSize: 13, letterSpacing: -0.25)),
            if (count != null) ...[
              const SizedBox(width: 4),
              Text('($count)', style: OrbitText.label.copyWith(
                fontSize: 13, letterSpacing: -0.25, fontWeight: FontWeight.w500,
                color: selected ? Colors.white70 : OrbitColors.ink2)),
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
                          color: OrbitColors.ink, fontWeight: FontWeight.w500)),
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
                  decoration: const ShapeDecoration(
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
