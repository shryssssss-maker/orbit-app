import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../motion/card_flight.dart';
import '../screens/club_page.dart';
import '../screens/event_page.dart';
import '../theme/orbit_theme.dart';
import 'art.dart';
import 'controls.dart';

abstract final class OrbitIcons {
  static const date = LucideIcons.calendarDays;
  /// Drawn by [FlameGlyph]; the icon fonts have no solid flame.
  static const going = Icons.local_fire_department_rounded;
  static const price = LucideIcons.ticket;
  static const place = Icons.location_on_rounded;
  static const directions = Icons.near_me_rounded;
}

class MetaLine extends StatelessWidget {
  const MetaLine(this.parts, {super.key, this.center = false, this.size = 13});
  final double size;
  final List<(IconData, String)> parts;
  final bool center;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(children: [
      for (final (i, (icon, text)) in parts.indexed) ...[
        if (i > 0) const TextSpan(text: '\u2009 · \u2009'),
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: EdgeInsets.only(right: size * 0.3),
            child: icon == OrbitIcons.going
                ? FlameGlyph(size: size * 1.12)
                : Icon(icon, size: size * 1.12, color: OrbitColors.ink2),
          ),
        ),
        TextSpan(text: text),
      ],
    ]),
    style: OrbitText.meta.copyWith(fontSize: size),
    maxLines: center ? 2 : 1,
    overflow: TextOverflow.ellipsis,
    textAlign: center ? TextAlign.center : TextAlign.start,
  );
}

class FlameGlyph extends StatelessWidget {
  const FlameGlyph({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _FlamePainter());
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      Path()
        ..moveTo(12.8, 1.4)
        ..cubicTo(13.2, 5.4, 19.8, 8.6, 19.8, 15)
        ..arcToPoint(const Offset(4.2, 15), radius: const Radius.circular(7.8))
        ..cubicTo(4.2, 11.6, 5.9, 9.4, 7.4, 7.5)
        ..cubicTo(7.8, 9, 8.6, 9.9, 9.7, 10.2)
        ..cubicTo(9.4, 7, 10.6, 3.6, 12.8, 1.4)
        ..close(),
      Paint()..color = OrbitColors.ink2,
    );
  }

  @override
  bool shouldRepaint(_FlamePainter old) => false;
}
