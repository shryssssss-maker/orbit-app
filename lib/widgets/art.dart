import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/orbit_theme.dart';

/// One decode size everywhere, so a thumbnail and the full artwork share the
/// same cached image and nothing reloads mid-flight.
class Photo extends StatelessWidget {
  const Photo(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name',
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    cacheHeight: 640,
    gaplessPlayback: true,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

class EventArt extends StatelessWidget {
  const EventArt(this.event, {super.key});
  final OrbitEvent event;

  @override
  Widget build(BuildContext context) => event.image != null
      ? Photo(event.image!)
      : _Poster(title: event.title, tint: event.tint, icon: event.interest.icon);
}

class ClubArt extends StatelessWidget {
  const ClubArt(this.club, {super.key});
  final Club club;

  @override
  Widget build(BuildContext context) => club.image != null
      ? Photo(club.image!)
      : _Poster(title: club.name, tint: club.tint);
}
