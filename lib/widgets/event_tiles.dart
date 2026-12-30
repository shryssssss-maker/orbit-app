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
                : Icon(icon, size: size * 1.12, color: OrbitColors.text2),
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

/// Red is only ever used for something happening right now.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 7),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: ShapeDecoration(color: Palette.error, shape: squircle(7)),
    child: Text('LIVE', style: OrbitText.tab.copyWith(
      color: Palette.paper, fontSize: 10, letterSpacing: 0.4, fontWeight: FontWeight.w700)),
  );
}

class FlameGlyph extends StatelessWidget {
  const FlameGlyph({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FlamePainter(OrbitColors.text2));
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.color);
  final Color color;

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
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.color != color;
}

class EventRow extends ConsumerWidget {
  const EventRow(
    this.event, {super.key, this.boxed = false, this.showHost = true, this.showDay = true});

  /// Off where the day is already in the heading and space is tight.
  final bool showDay;
  final bool showHost;
  final OrbitEvent event;

  /// On cream pages rows sit on their own white card.
  final bool boxed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    final club = ref.watch(clubsProvider).where((c) => c.id == event.clubId).firstOrNull;
    return CardSource(
      art: EventArt(event),
      label: '${event.title}, ${whenLabel(event, now)}, ${event.venue}',
      page: (_) => EventPage(event: event),
      builder: (context, art) => ColoredBox(
        color: boxed ? Color(0x00000000) : OrbitColors.surface,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: OrbitColors.surface,
            shape: squircle(OrbitRadius.card, side: boxed ? hairline : BorderSide.none)),
          child: Padding(
            padding: boxed
                ? const EdgeInsets.all(12)
                : const EdgeInsets.symmetric(horizontal: OrbitSpace.edge, vertical: 8),
            child: Row(
              children: [
                SizedBox.square(dimension: OrbitSpace.thumb, child: art),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: OrbitText.row,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                      SizedBox(height: 3),
                      Row(children: [
                      if (event.isLive(now)) const LiveBadge(),
                      Flexible(child: MetaLine([
                        if (!event.isLive(now)) (OrbitIcons.date,
                          showDay ? whenLabel(event, now) : timeLabel(event.start)),
                        (OrbitIcons.going, event.goingLabel),
                        (OrbitIcons.place, event.venue),
                      ])),
                      ]),
                      if (club != null && showHost) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            ClipOval(child: SizedBox.square(
                              dimension: 16, child: ClubArt(club))),
                            const SizedBox(width: 6),
                            Flexible(child: Text(club.name, style: OrbitText.meta,
                              maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The tall photo card used in Explore.
class EventPoster extends ConsumerWidget {
  const EventPoster(this.event, {super.key});
  final OrbitEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    return CardSource(
      art: EventArt(event),
      artRadius: OrbitRadius.hero,
      color: OrbitColors.cream,
      label: '${event.title}, ${whenLabel(event, now)}',
      page: (_) => EventPage(event: event),
      builder: (context, art) => ColoredBox(
        color: OrbitColors.cream,
        child: SizedBox(
          width: 216,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 216, height: 216, child: art),
              const SizedBox(height: 10),
              Text(event.title, style: OrbitText.row,
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              MetaLine([
                (OrbitIcons.date, whenLabel(event, now)),
                (OrbitIcons.going, event.goingLabel),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class ClubRow extends StatelessWidget {
  const ClubRow(this.club, {super.key, this.caption});
  final Club club;
  final String? caption;

  @override
  Widget build(BuildContext context) => CardSource(
    art: ClubArt(club),
    artRadius: 17,
    label: '${club.name}, ${club.members} members',
    page: (_) => ClubPage(club: club),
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
                Row(
                  children: [
                    Flexible(child: Text(club.name, style: OrbitText.row,
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
                    if (club.official) ...[
                      const SizedBox(width: 5),
                      const Icon(LucideIcons.badgeCheck, size: 16, color: OrbitColors.ink),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(caption ?? '${club.category} · ${club.members} members',
                  style: OrbitText.meta, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(LucideIcons.chevronRight, size: 18, color: OrbitColors.ink3),
        ],
      ),
    ),
  );
}
