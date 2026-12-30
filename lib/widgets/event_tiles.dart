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
