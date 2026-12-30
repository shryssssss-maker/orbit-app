import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The groupings the website's Explore page uses.
enum Interest {
  music('Music & nights', LucideIcons.music, Color(0xFFD6336C)),
  tech('Tech & build', LucideIcons.cpu, Color(0xFF3B5BDB)),
  people('Meet people', LucideIcons.coffee, Color(0xFFE8590C)),
  sport('Sport & fitness', LucideIcons.bike, Color(0xFF2F9E44)),
  arts('Arts & photo', LucideIcons.palette, Color(0xFF7048E8));

  const Interest(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

@immutable
class Club {
  const Club({
    required this.id,
    required this.name,
    required this.handle,
    required this.category,
    required this.members,
    required this.about,
    required this.tint,
    this.official = false,
    this.image,
  });

  final String id, name, handle, category, about;
  final int members;
  final Color tint;
  final bool official;
  final String? image;
}
