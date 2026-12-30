import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../theme/orbit_theme.dart';
import '../widgets/event_tiles.dart';
import 'tea_page.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
    child: Text(text, style: OrbitText.heading),
  );
}

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final clubs = ref.watch(clubsProvider);
    final trending = [...events]..sort((a, b) => b.going.compareTo(a.going));

    return ListView(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 14, bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Explore', style: OrbitText.display),
        ),
        const SectionTitle('Trending at MUJ'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in trending.take(6))
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: EventPoster(e, key: ValueKey(e.id))),
            ],
          ),
        ),
        const SectionTitle('Only on Orbit'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: OrbitSpace.card),
          child: TeaCard()),
        for (final (title, official) in [
          ('Official clubs', true), ('Student communities', false)]) ...[
          SectionTitle(title),
          for (final c in clubs.where((c) => c.official == official))
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrbitSpace.card, 0, OrbitSpace.card, 8),
              child: ClubRow(c, key: ValueKey(c.id))),
        ],
      ],
    );
  }
}
