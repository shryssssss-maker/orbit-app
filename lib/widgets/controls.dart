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
