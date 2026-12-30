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

@immutable
class OrbitEvent {
  const OrbitEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.venue,
    required this.interest,
    required this.going,
    required this.about,
    required this.tint,
    this.price = 0,
    this.spotsLeft,
    this.clubId,
    this.image,
    this.featured = false,
  });

  final String id, title, venue, about;
  final DateTime start, end;
  final Interest interest;
  final int going, price;
  final int? spotsLeft;
  final String? clubId, image;

  /// Colours the top of the event page.
  final Color tint;
  final bool featured;

  bool get isFree => price == 0;
  String get priceLabel => isFree ? 'Free' : '₹$price';
  String get goingLabel =>
      going >= 1000 ? '${(going / 1000).toStringAsFixed(1)}k' : '$going';
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole calendar days, unaffected by clock changes.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

String timeLabel(DateTime t) =>
    DateFormat(t.minute == 0 ? 'h a' : 'h:mm a', 'en_US').format(t);

String dayLabel(DateTime t, DateTime now) {
  final d = daysBetween(now, t);
  if (d == 0) return t.hour >= 18 ? 'Tonight' : 'Today';
  if (d == 1) return 'Tomorrow';
  if (d > 1 && d < 7) return DateFormat('EEE').format(t);
  return DateFormat('d MMM').format(t);
}

String whenLabel(OrbitEvent e, DateTime now) =>
    '${dayLabel(e.start, now)}, ${timeLabel(e.start)}';

String rangeLabel(OrbitEvent e, DateTime now) {
  final a = timeLabel(e.start), b = timeLabel(e.end);
  final sameHalf = a.substring(a.length - 2) == b.substring(b.length - 2);
  return '${dayLabel(e.start, now)}, '
      '${sameHalf ? a.substring(0, a.length - 3) : a} - $b';
}

String longDate(DateTime d) {
  final n = d.day;
  final suffix = n >= 11 && n <= 13
      ? 'th'
      : switch (n % 10) { 1 => 'st', 2 => 'nd', 3 => 'rd', _ => 'th' };
  return '${DateFormat('EEEE, MMMM').format(d)} $n$suffix';
}
