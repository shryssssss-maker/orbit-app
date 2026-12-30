import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/card_flight.dart';
import '../theme/orbit_theme.dart';
import 'controls.dart';

/// Shared layout of the event and club pages: tinted top, centred artwork,
/// content on cream, and an optional bar floating at the bottom.
class DetailFrame extends StatelessWidget {
  const DetailFrame({
    super.key,
    required this.tint,
    this.backdrop,
    required this.art,
    required this.title,
    required this.subtitle,
    required this.menu,
    required this.children,
    this.bottomBar,
  });

  final Color tint;

  /// Photo whose own colours wash the top of the page.
  final String? backdrop;
  final Widget art;
  final String title;
  final Widget subtitle;
  final List<({IconData icon, String label, VoidCallback onTap})> menu;
  final List<Widget> children;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    final artSize = (MediaQuery.sizeOf(context).width * 0.612).clamp(200.0, 300.0).roundToDouble();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ThemeData.estimateBrightnessForColor(tint) == Brightness.dark
          ? lightStatusIcons
          : pageStatusIcons,
      child: Material(
        color: OrbitColors.page,
        child: Stack(
          children: [
            CustomScrollView(
              physics: FlightScope.physicsOf(context),
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0, left: 0, right: 0,
                        height: inset.top + 4 + artSize - 14,
                        child: _Backdrop(tint: tint, photo: backdrop),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, inset.top + 5, 20, 0),
                        child: Column(
                          children: [
                            SizedBox(width: double.infinity, child: Center(
                              child: SizedBox.square(
                                dimension: artSize, child: FlightArt(child: art)))),
                            const SizedBox(height: 15),
                            Text(title, style: OrbitText.title, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            subtitle,
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    OrbitSpace.card, 0, OrbitSpace.card, inset.bottom + (bottomBar == null ? 28 : 104)),
                  sliver: SliverList.list(children: children),
                ),
              ],
            ),
            Positioned(
              top: inset.top + 4, left: 20, right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RoundIcon(
                    icon: LucideIcons.arrowLeft,
                    label: 'Back',
                    color: OrbitColors.surface.withValues(alpha: 0.82),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  if (menu.isNotEmpty) Builder(
                    builder: (anchor) => RoundIcon(
                      icon: LucideIcons.ellipsis,
                      label: 'More',
                      color: OrbitColors.surface.withValues(alpha: 0.82),
                      onTap: () => showOrbitMenu(anchor, menu),
                    ),
                  ),
                ],
              ),
            ),
            if (bottomBar != null)
              Positioned(
                left: 0, right: 0, bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        OrbitColors.page.withValues(alpha: 0),
                        OrbitColors.page.withValues(alpha: 0.94)],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 28, 20, inset.bottom + 16),
                    child: bottomBar,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The photo decoded to a handful of pixels and stretched, which gives a soft
/// wash of its colours without paying for a live blur.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.tint, this.photo});
  final Color tint;
  final String? photo;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ColoredBox(color: tint),
        if (photo != null)
          Opacity(
            opacity: 0.62,
            child: Image.asset(
              'assets/images/$photo',
              cacheWidth: 7,
              cacheHeight: 5,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        // One point taller than the wash, so no edge of it shows underneath.
        Positioned(top: 0, left: 0, right: 0, bottom: -1, child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                for (final a in [0.0, 0.12, 0.55, 0.9, 1.0])
                  OrbitColors.page.withValues(alpha: a),
              ],
              stops: [0, 0.42, 0.68, 0.86, 0.985],
            ),
          ),
        )),
      ],
    ),
  );
}
