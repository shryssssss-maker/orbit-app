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
      : _Poster(
          title: event.title, look: posterFor(event.id, featured: event.featured), icon: event.interest.icon);
}

class ClubArt extends StatelessWidget {
  const ClubArt(this.club, {super.key});
  final Club club;

  @override
  Widget build(BuildContext context) => club.image != null
      ? Photo(club.image!)
      : _Poster(title: club.name, look: posterFor(club.id));
}

typedef PosterInk = ({Color back, Color type, Color ring});

/// Volt is kept for featured posters, so it always means something.
const _loud = (back: Palette.volt, type: Palette.ink, ring: Color(0x260B0B0F));

/// The rest are picked by id, so each poster keeps its own look.
PosterInk posterFor(String id, {bool featured = false}) => featured ? _loud : const <PosterInk>[
  (back: Palette.graphite, type: Palette.volt, ring: Color(0x40D4FF3A)),
  (back: Palette.paper, type: Palette.ink, ring: Palette.volt),
  (back: Palette.graphite, type: Palette.paper, ring: Color(0x668A8A94)),
][id.codeUnits.fold(0, (a, b) => a + b) % 3];

/// A small typographic poster for anything without a photo. Laid out on a
/// fixed canvas and scaled, so it looks identical at every size.
class _Poster extends StatelessWidget {
  const _Poster({required this.title, required this.look, this.icon});
  final String title;
  final PosterInk look;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.cover,
    child: SizedBox(
      width: 200,
      height: 200,
      child: ColoredBox(
        color: look.back,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                right: -46, bottom: -46,
                child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: look.ring, width: 20)),
                ),
              ),
              if (icon != null)
                Positioned(
                  right: 16, bottom: 16,
                  child: Icon(icon, size: 32, color: look.type)),
              Positioned(
                left: 16, top: 16, right: 16, bottom: 58,
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topLeft,
                  child: Text(
                    title.toUpperCase().split(' ').join('\n'),
                    textScaler: TextScaler.noScaling,
                    style: OrbitText.title.copyWith(
                      color: look.type, height: 0.94, letterSpacing: -1.2,
                      fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The soft colour a poster casts over the top of its page.
Color washFor(PosterInk look) => Color.lerp(
  look.back, OrbitColors.page, OrbitColors.dark.value ? 0.72 : 0.3)!;
