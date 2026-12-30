import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/card_flight.dart';
import '../theme/orbit_theme.dart';
import '../widgets/controls.dart';
import '../widgets/detail_frame.dart';

/// Plasma belongs to LocaliTea and appears nowhere else.
class TeaArt extends StatelessWidget {
  const TeaArt({super.key});

  @override
  Widget build(BuildContext context) => const FittedBox(
    fit: BoxFit.cover,
    child: SizedBox.square(
      dimension: 200,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Palette.plasma, Palette.plasmaDeep])),
        child: Icon(LucideIcons.venetianMask, size: 92, color: Palette.paper),
      ),
    ),
  );
}

class TeaCard extends StatelessWidget {
  const TeaCard({super.key});

  @override
  Widget build(BuildContext context) => CardSource(
    art: const TeaArt(),
    artRadius: 17,
    label: 'LocaliTea, anonymous, gone in 48 hours',
    page: (_) => const TeaPage(),
    builder: (context, art) => OrbitCard(
      padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
      child: Row(
        children: [
          SizedBox.square(dimension: 54, child: art),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LocaliTea', style: OrbitText.row),
                const SizedBox(height: 4),
                Text('Anonymous. Gone in 48 hours.',
                  style: OrbitText.meta.copyWith(color: OrbitColors.tea),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 18, color: OrbitColors.text3),
        ],
      ),
    ),
  );
}

class TeaPage extends StatelessWidget {
  const TeaPage({super.key});

  static const _points = [
    (LucideIcons.venetianMask, 'Fully anonymous', 'Nobody can see who posted.'),
    (LucideIcons.timer, 'Gone in 48 hours', 'Posts and replies delete themselves.'),
    (LucideIcons.scale, 'True or cap', 'Tea gets voted on. Confessions get reactions.'),
  ];

  @override
  Widget build(BuildContext context) => DetailFrame(
    tint: Palette.plasmaDeep,
    art: const TeaArt(),
    title: 'LocaliTea',
    subtitle: Text('What campus is whispering',
      style: OrbitText.meta.copyWith(fontSize: 15)),
    menu: const [],
    children: [
      for (final (icon, title, body) in _points)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OrbitCard(
            padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
            child: Row(
              children: [
                Container(
                  width: 54, height: 54,
                  decoration: ShapeDecoration(
                    color: OrbitColors.tea.withValues(alpha: 0.14), shape: squircle(17)),
                  child: Icon(icon, size: 24, color: OrbitColors.tea),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: OrbitText.row),
                      const SizedBox(height: 4),
                      Text(body, style: OrbitText.meta),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
