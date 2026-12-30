import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../theme/orbit_theme.dart';
import '../widgets/controls.dart';
import '../widgets/event_tiles.dart';

void openPlans(BuildContext context) => Navigator.of(context)
    .push(CupertinoPageRoute<void>(builder: (_) => const PlansPage()));

/// Everything marked as interested, and the clubs you joined.
class PlansPage extends ConsumerWidget {
  const PlansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(interestedProvider);
    final joined = ref.watch(joinedProvider);
    final events = ref.watch(eventsProvider).where((e) => saved.contains(e.id)).toList();
    final clubs = ref.watch(clubsProvider).where((c) => joined.contains(c.id)).toList();
    final inset = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: pageStatusIcons,
      child: Material(
        color: OrbitColors.page,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            OrbitSpace.card, inset.top + 4, OrbitSpace.card, inset.bottom + 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RoundIcon(icon: LucideIcons.arrowLeft, label: 'Back',
                        onTap: () => Navigator.of(context).pop()),
                      RoundIcon(
                        icon: OrbitColors.dark.value ? LucideIcons.sun : LucideIcons.moon,
                        label: OrbitColors.dark.value ? 'Light mode' : 'Dark mode',
                        onTap: () => OrbitColors.dark.value = !OrbitColors.dark.value),
                    ],
                  ),
                  SizedBox(height: 18),
                  Text('Your plans', style: OrbitText.display),
                ],
              ),
            ),
            if (events.isEmpty && clubs.isEmpty)
              const EmptyNote(title: 'Events you star and clubs you join show up here'),
            for (final e in events)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: EventRow(e, boxed: true, key: ValueKey(e.id))),
            for (final c in clubs)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClubRow(c, key: ValueKey(c.id))),
          ],
        ),
      ),
    );
  }
}
