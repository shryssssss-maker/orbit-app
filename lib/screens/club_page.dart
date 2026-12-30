import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../motion/pressable.dart';
import '../theme/orbit_theme.dart';
import '../widgets/art.dart';
import '../widgets/controls.dart';
import '../widgets/detail_frame.dart';
import '../widgets/event_tiles.dart';

class ClubPage extends ConsumerStatefulWidget {
  const ClubPage({super.key, required this.club});
  final Club club;

  @override
  ConsumerState<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends ConsumerState<ClubPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final club = widget.club;
    final joined = ref.watch(joinedProvider).contains(club.id);
    final events =
        ref.watch(eventsProvider).where((e) => e.clubId == club.id).toList();

    void share() => SharePlus.instance
        .share(ShareParams(text: '${club.name} (@${club.handle}) on Orbit'));
    void copy() => Clipboard.setData(ClipboardData(text: '@${club.handle}'));

    return DetailFrame(
      tint: club.image != null ? Palette.ink : washFor(posterFor(club.id)),
      backdrop: club.image,
      art: ClubArt(club),
      title: club.name,
      subtitle: Text(
        '@${club.handle}\n${club.official ? 'Official club' : 'Student community'}'
        ' · ${club.members} members',
        style: OrbitText.meta.copyWith(fontSize: 15, height: 1.4),
        textAlign: TextAlign.center,
      ),
      menu: [
        (icon: LucideIcons.share, label: 'Share club', onTap: share),
        (icon: LucideIcons.atSign, label: 'Copy handle', onTap: copy),
      ],
      children: [
        Row(
          children: [
            _Action(
              icon: joined ? LucideIcons.check : LucideIcons.plus,
              label: joined ? 'Joined' : 'Join',
              color: joined ? Palette.success : null,
              onTap: () => ref.read(joinedProvider.notifier).toggle(club.id),
            ),
            const SizedBox(width: 8),
            _Action(icon: LucideIcons.atSign, label: 'Copy handle', onTap: copy),
            const SizedBox(width: 8),
            _Action(icon: LucideIcons.share, label: 'Share', onTap: share),
          ],
        ),
        const SizedBox(height: 8),
        UnderlineTabs(
          tabs: const ['Events', 'About'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter, children: [...previous, ?current]),
          child: _tab == 0
              ? Column(
                  key: const ValueKey('events'),
                  children: [
                    if (events.isEmpty)
                      const EmptyNote(title: 'No events coming up'),
                    for (final e in events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: EventRow(e, boxed: true, showHost: false),
                      ),
                  ],
                )
              : Padding(
                  key: const ValueKey('about'),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(club.about, style: OrbitText.body),
                      const SizedBox(height: 14),
                      Text(club.category, style: OrbitText.label),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon, required this.label, required this.onTap, this.color});
  final Color? color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Pressable(
      onTap: onTap,
      child: OrbitCard(
        radius: 22,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color ?? OrbitColors.text),
            SizedBox(height: 4),
            Text(label, style: OrbitText.label.copyWith(fontSize: 14.5)),
          ],
        ),
      ),
    ),
  );
}
