import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'motion/opening.dart';
import 'screens/shell.dart';
import 'theme/orbit_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: OrbitApp()));
}

class OrbitApp extends StatelessWidget {
  const OrbitApp({super.key, this.opening = true});

  /// Plays the logo animation over the first screen.
  final bool opening;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit Rect',
    debugShowCheckedModeBanner: false,
    theme: orbitTheme(),
    scrollBehavior: const _OrbitScroll(),
    builder: (context, child) => opening ? Opening(child: child!) : child!,
    home: const Shell(),
  );
}

/// iOS-style rubber banding on every platform, with no glow or stretch.
class _OrbitScroll extends MaterialScrollBehavior {
  const _OrbitScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context, Widget child, ScrollableDetails details) => child;
}
