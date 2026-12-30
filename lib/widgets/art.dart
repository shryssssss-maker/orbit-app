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

/// A small typographic poster for anything without a photo. Laid out on a
/// fixed canvas and scaled, so it looks identical at every size.
class _Poster extends StatelessWidget {
  const _Poster({required this.title, required this.tint, this.icon});
  final String title;
  final Color tint;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(tint);
    final light = hsl
        .withLightness((hsl.lightness + 0.42).clamp(0.0, 0.88))
        .withSaturation((hsl.saturation + 0.1).clamp(0.0, 1.0))
        .toColor();
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: 200,
        height: 200,
        child: ColoredBox(
          color: tint,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(
                  right: -78, bottom: -78,
                  child: Container(
                    width: 150, height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: light.withValues(alpha: 0.35), width: 20),
                    ),
                  ),
                ),
                if (icon != null)
                  Positioned(
                    right: 16, bottom: 16,
                    child: Icon(icon, size: 34, color: light),
                  ),
                Positioned(
                  left: 16, top: 16, right: 16, bottom: 58,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                    child: Text(
                      title.toUpperCase().split(' ').join('\n'),
                      textScaler: TextScaler.noScaling,
                      style: OrbitText.title.copyWith(
                        color: light, height: 0.94, fontWeight: FontWeight.w900,
                        letterSpacing: -1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
