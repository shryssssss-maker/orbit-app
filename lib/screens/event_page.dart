import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';
import '../widgets/art.dart';
import '../widgets/controls.dart';
import '../widgets/detail_frame.dart';
import '../widgets/event_tiles.dart';

class EventPage extends ConsumerWidget {
  const EventPage({super.key, required this.event});
  final OrbitEvent event;

  Future<void> _directions() => launchUrl(
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': event.venue.contains('Fort')
          ? '${event.venue}, Jaipur'
          : '${event.venue}, Manipal University Jaipur',
    }),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    final interested = ref.watch(interestedProvider).contains(event.id);
    final club = ref.watch(clubsProvider).where((c) => c.id == event.clubId).firstOrNull;
    final summary = '${event.title}\n${longDate(event.start)}, '
        '${timeLabel(event.start)}\n${event.venue}';

    void share() => SharePlus.instance.share(ShareParams(text: summary));

    return DetailFrame(
      tint: event.image != null ? Palette.ink : washFor(posterFor(event.id, featured: event.featured)),
      backdrop: event.image,
      art: EventArt(event),
      title: event.title,
      subtitle: MetaLine(center: true, size: 15, [
        (OrbitIcons.date, rangeLabel(event, now)),
        (OrbitIcons.going, event.goingLabel),
        (OrbitIcons.price, event.priceLabel),
      ]),
      menu: [
        (icon: LucideIcons.share, label: 'Share event', onTap: share),
        (
          icon: LucideIcons.copy,
          label: 'Copy details',
          onTap: () => Clipboard.setData(ClipboardData(text: summary)),
        ),
      ],
      bottomBar: Row(
        children: [
          Expanded(
            child: _InterestedButton(
              on: interested,
              onTap: () => ref.read(interestedProvider.notifier).toggle(event.id),
            ),
          ),
          const SizedBox(width: 8),
          Pressable(
            label: 'Share',
            onTap: share,
            child: Container(
              width: 52, height: 52,
              decoration: ShapeDecoration(
                color: OrbitColors.surface, shape: squircle(OrbitRadius.button),
                shadows: const [BoxShadow(
                  color: Color(0x1F000000), blurRadius: 14, offset: Offset(0, 4))]),
              child: const Icon(LucideIcons.share, size: 20, color: OrbitColors.ink),
            ),
          ),
        ],
      ),
      children: [
        if (club != null) ...[
          ClubRow(club, caption: 'Hosting this event'),
          const SizedBox(height: 8),
        ],
        Pressable(
          scale: 0.98,
          label: 'Directions to ${event.venue}',
          onTap: _directions,
          child: OrbitCard(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            child: Row(
              children: [
                const PlaceTile(size: 54, color: Color(0xFFFBEFE4)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.venue, style: OrbitText.row),
                      const SizedBox(height: 4),
                      Text('Jaipur', style: OrbitText.meta),
                    ],
                  ),
                ),
                Container(
                  width: 34, height: 34,
                  decoration: ShapeDecoration(
                    shape: squircle(12, side: const BorderSide(color: OrbitColors.line))),
                  child: const Icon(OrbitIcons.directions, size: 19, color: OrbitColors.ink),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Details', style: OrbitText.heading),
              const SizedBox(height: 8),
              Text(event.about, style: OrbitText.body),
              if (event.spotsLeft != null) ...[
                const SizedBox(height: 12),
                Text('${event.spotsLeft} spots left',
                  style: OrbitText.label.copyWith(color: OrbitColors.green)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InterestedButton extends StatelessWidget {
  const _InterestedButton({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    child: Container(
      height: 52,
      decoration: ShapeDecoration(
        color: OrbitColors.fill, shape: squircle(OrbitRadius.button),
        shadows: const [BoxShadow(
          color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6))]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SingleMotionBuilder(
            motion: const CupertinoMotion.bouncy(),
            value: on ? 1 : 0,
            builder: (context, v, _) => Transform.rotate(
              angle: v * 1.2566,
              child: Transform.scale(
                scale: 1 + 0.12 * v,
                child: Icon(
                  on ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 22,
                  color: on ? const Color(0xFFFFC94D) : Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(on ? "You're interested" : 'Interested',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: OrbitText.row.copyWith(color: Colors.white))),
        ],
      ),
    ),
  );
}
