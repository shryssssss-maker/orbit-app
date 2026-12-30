import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/orbit_theme.dart';

/// Timing and size of the opening, as plain functions of time.
///
/// The logo is born from a point, draws a small breath, then rushes forward
/// until the opening in its ring is larger than the screen.
abstract final class OpeningMotion {
  static const grow = 0.54;
  static const breathe = 0.15;
  static const zoom = 0.48;
  static const total = grow + breathe + zoom;

  static const _breath = 0.9;

  static final _birth = SpringSimulation(
    SpringDescription.withDurationAndBounce(
      duration: const Duration(milliseconds: 430), bounce: 0.16),
    0, 1, 0,
  );

  /// 0 until the zoom starts, 1 when it ends.
  static double zoomAt(double t) => ((t - grow - breathe) / zoom).clamp(0.0, 1.0);

  /// Logo size relative to its resting size. [end] is the size at which the
  /// screen fits through the ring.
  static double scaleAt(double t, double end) {
    if (t <= 0) return 0;
    if (t < grow) return math.max(0, _birth.x(t));
    final settled = _birth.x(grow);
    if (t < grow + breathe) {
      final p = Curves.easeInOut.transform((t - grow) / breathe);
      return ui.lerpDouble(settled, _breath, p)!;
    }
    // Growing by a steady factor per frame is what reads as moving forward;
    // the ease only softens the start.
    final p = Curves.easeIn.transform(zoomAt(t));
    return _breath * math.pow(end / _breath, p);
  }

  /// How much of the app is lit inside the ring.
  static double revealAt(double t) =>
      Curves.easeOut.transform(((zoomAt(t) - 0.12) / 0.5).clamp(0.0, 1.0));

  /// The app drifts up to full size as you arrive.
  static double appScaleAt(double t) =>
      0.93 + 0.07 * Curves.easeOutCubic.transform(((zoomAt(t) - 0.12) / 0.88).clamp(0.0, 1.0));
}

/// Plays once when the app starts from nothing, over the finished app.
class Opening extends StatefulWidget {
  const Opening({super.key, required this.child});
  final Widget child;

  @override
  State<Opening> createState() => _OpeningState();
}

class _OpeningState extends State<Opening> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    upperBound: OpeningMotion.total,
    duration: Duration(microseconds: (OpeningMotion.total * 1e6).round()),
  );
  ui.Image? _logo;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _play();
  }

  Future<void> _play() async {
    try {
      final bytes = await rootBundle.load('assets/images/orbit_logo.png');
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      if (!mounted) return frame.image.dispose();
      setState(() => _logo = frame.image);
    } catch (_) {
      return _finish();
    }
    // The first screen is built and painted behind the black, so nothing heavy
    // is left to do once the logo moves.
    final images = PaintingBinding.instance.imageCache;
    for (var i = 0; i < 40 && images.pendingImageCount > 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) return _finish();
    await _clock.forward().orCancel.catchError((_) {});
    _finish();
  }

  void _finish() {
    if (mounted) setState(() => _done = true);
  }

  @override
  void dispose() {
    _clock.dispose();
    _logo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    textDirection: TextDirection.ltr,
    children: [
      AnimatedBuilder(
        animation: _clock,
        builder: (context, child) => Transform.scale(
          scale: _done ? 1 : OpeningMotion.appScaleAt(_clock.value), child: child),
        child: RepaintBoundary(child: widget.child),
      ),
      if (!_done)
        AbsorbPointer(
          child: AnimatedBuilder(
            animation: _clock,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: OpeningMotion.revealAt(_clock.value) > 0.9
                  ? darkStatusIcons
                  : lightStatusIcons.copyWith(
                      systemNavigationBarColor: OrbitColors.shell,
                      systemNavigationBarIconBrightness: Brightness.light),
              child: child!,
            ),
            child: CustomPaint(
              painter: _OpeningPainter(_clock, _logo), size: Size.infinite),
          ),
        ),
    ],
  );
}
