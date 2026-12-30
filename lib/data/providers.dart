import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'sample_data.dart';

/// Overridden in tests so dates are predictable.
final nowProvider = Provider<DateTime>((ref) => DateTime.now());

/// Swap these two for Firestore streams when the backend is connected.
final eventsProvider = Provider<List<OrbitEvent>>(
  (ref) => sampleEvents(ref.watch(nowProvider))
    ..sort((a, b) => a.start.compareTo(b.start)),
);
final clubsProvider = Provider<List<Club>>((ref) => sampleClubs);

class IdSet extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
}

/// Kept in memory only for now; both move to the account with sign-in.
final interestedProvider = NotifierProvider<IdSet, Set<String>>(IdSet.new);
final joinedProvider = NotifierProvider<IdSet, Set<String>>(IdSet.new);
