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

class OrbitApp extends StatefulWidget {
  const OrbitApp({super.key, this.opening = true});

  /// Plays the logo animation over the first screen.
  final bool opening;

  @override
  State<OrbitApp> createState() => _OrbitAppState();
}

class _OrbitAppState extends State<OrbitApp> {
  @override
  void initState() {
    super.initState();
    OrbitColors.dark.addListener(_recolour);
  }

  @override
  void dispose() {
    OrbitColors.dark.removeListener(_recolour);
    super.dispose();
  }

  /// Colours are read while building, so every element is asked to rebuild.
  /// State, scroll positions and open pages all stay where they are.
  void _recolour() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }
    (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit Alt',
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
