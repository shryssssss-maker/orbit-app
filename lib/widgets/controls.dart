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
