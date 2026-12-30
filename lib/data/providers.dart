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
