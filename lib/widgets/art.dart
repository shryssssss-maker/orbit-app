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
