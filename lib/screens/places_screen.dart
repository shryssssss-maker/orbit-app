import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../theme/orbit_theme.dart';
import '../widgets/event_tiles.dart';
import 'explore_screen.dart';

/// Events grouped by where they happen. Becomes the map once campus venues
/// have coordinates.
class PlacesScreen extends ConsumerWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = <String, List<OrbitEvent>>{};
    for (final e in ref.watch(eventsProvider)) {
      places.putIfAbsent(e.venue, () => []).add(e);
    }
    return ListView(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 14, bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Places', style: OrbitText.display),
        ),
        for (final MapEntry(key: venue, value: events) in places.entries) ...[
          SectionTitle(venue),
          for (final e in events)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrbitSpace.card, 0, OrbitSpace.card, 8),
              child: EventRow(e, boxed: true, key: ValueKey(e.id))),
        ],
      ],
    );
  }
}
