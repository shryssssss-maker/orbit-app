import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/orbit_theme.dart';
import 'pressable.dart';

/// Where a card currently sits on screen.
typedef CardGeometry = ({Rect card, Rect art, Size layoutSize});

/// A card that grows into a full page from exactly where it is.
///
/// [builder] lays the card out around an artwork slot. While the page is open
/// the card is hidden, so it reads as one object that moved.
class CardSource extends StatefulWidget {
  const CardSource({
    super.key,
    required this.art,
    required this.builder,
    required this.page,
    required this.label,
    this.radius = OrbitRadius.card,
    this.artRadius = OrbitRadius.art,
    this.color,
  });

  final Widget art;
  final Widget Function(BuildContext context, Widget art) builder;
  final WidgetBuilder page;
  final String label;
  final double radius;
  final double artRadius;
  final Color? color;

  @override
  State<CardSource> createState() => CardSourceState();
}

class CardSourceState extends State<CardSource> {
  final _cardKey = GlobalKey();
  final _artKey = GlobalKey();
  bool _away = false;

  void _setAway(bool value) {
    if (mounted && _away != value) setState(() => _away = value);
  }

  static Rect _globalRect(RenderBox box) =>
      MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

  CardGeometry? measure() {
    if (!mounted) return null;
    final card = _cardKey.currentContext?.findRenderObject();
    final art = _artKey.currentContext?.findRenderObject();
    if (card is! RenderBox || art is! RenderBox) return null;
    if (!card.attached || !card.hasSize || !art.attached || !art.hasSize) {
      return null;
    }
    return (card: _globalRect(card), art: _globalRect(art), layoutSize: card.size);
  }

  Widget _slot({required bool visible, Key? key}) => KeyedSubtree(
    key: key,
    child: Opacity(
      opacity: visible ? 1 : 0,
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(widget.artRadius),
        child: widget.art,
      ),
    ),
  );

  void open() {
    final geometry = measure();
    if (geometry == null || _away) return;
    Navigator.of(context, rootNavigator: true)
        .push(CardRoute<void>(source: this, geometry: geometry));
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: open,
      scale: 0.97,
      label: widget.label,
      child: Opacity(
        opacity: _away ? 0 : 1,
        child: KeyedSubtree(
          key: _cardKey,
          child: widget.builder(context, _slot(visible: true, key: _artKey)),
        ),
      ),
    );
  }
}

/// How far the open page has been pulled away from its resting place.
class DismissDrag extends ChangeNotifier {
  Offset _offset = Offset.zero;
  bool locked = false;

  Offset get offset => _offset;
  bool get active => _offset != Offset.zero;

  set offset(Offset value) {
    if (value == _offset) return;
    _offset = value;
    notifyListeners();
  }

  /// Takes vertical finger movement and returns what the scroll view may use.
  double consume(double dy) {
    if (locked) return 0;
    final next = _offset.dy + dy;
    if (next <= 0) {
      offset = Offset.zero;
      return next;
    }
    offset = Offset(_offset.dx, next);
    return 0;
  }
}

/// Hands a downward pull at the top of the page to [DismissDrag].
class DismissScrollPhysics extends BouncingScrollPhysics {
  const DismissScrollPhysics(this.drag, {super.parent});
  final DismissDrag drag;

  @override
  DismissScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      DismissScrollPhysics(drag, parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final pullingDown = position.pixels <= position.minScrollExtent && offset > 0;
    if (!drag.active && !pullingDown) {
      return super.applyPhysicsToUserOffset(position, offset);
    }
    return drag.consume(offset);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (drag.active && !position.outOfRange) return null;
    return super.createBallisticSimulation(position, velocity);
  }
}

class FlightScope extends InheritedWidget {
  const FlightScope({
    super.key,
    required this.artKey,
    required this.animation,
    required this.drag,
    required super.child,
  });

  final GlobalKey artKey;
  final Animation<double> animation;
  final DismissDrag drag;

  static FlightScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FlightScope>();

  static ScrollPhysics physicsOf(BuildContext context) {
    final scope = maybeOf(context);
    return scope == null
        ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : DismissScrollPhysics(scope.drag);
  }

  @override
  bool updateShouldNotify(FlightScope old) =>
      artKey != old.artKey || animation != old.animation || drag != old.drag;
}

const _artShadow = BoxShadow(
  color: Color(0x26000000), blurRadius: 18, offset: Offset(0, 6));

/// Marks where the travelling artwork lands on the page.
class FlightArt extends StatelessWidget {
  const FlightArt({super.key, required this.child, this.radius = OrbitRadius.hero});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final art = DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius)),
        shadows: const [_artShadow],
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
    final scope = FlightScope.maybeOf(context);
    if (scope == null || MediaQuery.disableAnimationsOf(context)) return art;
    return KeyedSubtree(
      key: scope.artKey,
      child: AnimatedBuilder(
        animation: scope.animation,
        builder: (context, child) =>
            Opacity(opacity: scope.animation.value < 1 ? 0 : 1, child: child),
        child: art,
      ),
    );
  }
}

class CardRoute<T> extends PageRoute<T> {
  CardRoute({required this.source, required this.geometry})
    : art = source.widget.art,
      cardBuilder = source.widget.builder,
      pageBuilder = source.widget.page,
      radius = source.widget.radius,
      artRadius = source.widget.artRadius,
      color = source.widget.color ?? OrbitColors.surface;

  final CardSourceState source;
  final CardGeometry geometry;
  final Widget art;
  final Widget Function(BuildContext, Widget) cardBuilder;
  final WidgetBuilder pageBuilder;
  final double radius;
  final double artRadius;
  final Color color;

  double? _releaseVelocity;

  @override
  bool get opaque => false;
  @override
  bool get maintainState => true;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 400);

  /// A spring that starts from the current value and speed, so the flight can
  /// be reversed at any moment without a jump.
  @override
  Simulation createSimulation({required bool forward}) {
    final velocity = forward
        ? controller!.velocity
        : _releaseVelocity ?? controller!.velocity;
    return SpringSimulation(
      SpringDescription.withDurationAndBounce(
        duration: forward ? transitionDuration : reverseTransitionDuration,
      ),
      controller!.value,
      forward ? 1 : 0,
      velocity,
      snapToEnd: true,
      tolerance: const Tolerance(distance: 0.0008, velocity: 0.01),
    );
  }

  @override
  void install() {
    super.install();
    controller!.addStatusListener((status) {
      source._setAway(status != AnimationStatus.dismissed);
    });
  }

  void release(double velocity) {
    _releaseVelocity = velocity;
    navigator?.pop();
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) {
    return _CardFlight(route: this, animation: animation);
  }
}

class _CardFlight extends StatefulWidget {
  const _CardFlight({required this.route, required this.animation});
  final CardRoute<dynamic> route;
  final Animation<double> animation;

  @override
  State<_CardFlight> createState() => _CardFlightState();
}

class _CardFlightState extends State<_CardFlight>
    with SingleTickerProviderStateMixin {
  final _pageKey = GlobalKey();
  final _artKey = GlobalKey();
  final _drag = DismissDrag();
  late final _settle = AnimationController.unbounded(vsync: this);
  late CardGeometry _source = widget.route.geometry;
  late final Widget _page;
  Offset _settleFrom = Offset.zero;
  VelocityTracker? _tracker;
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() => _drag.offset = _settleFrom * _settle.value);
    _page = FlightScope(
      artKey: _artKey,
      animation: widget.animation,
      drag: _drag,
      child: RepaintBoundary(
        key: _pageKey,
        child: Builder(builder: widget.route.pageBuilder),
      ),
    );
  }

  @override
  void dispose() {
    _settle.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _onMove(PointerMoveEvent e) {
    _tracker?.addPosition(e.timeStamp, e.position);
    if (_drag.active && !_drag.locked && !_settle.isAnimating) {
      _drag.offset += Offset(e.delta.dx * 0.7, 0);
      final past = _drag.offset.dy > _dismissDistance;
      if (past != _armed) {
        _armed = past;
        HapticFeedback.selectionClick();
      }
    }
  }

  static const _dismissDistance = 110.0;

  void _onRelease() {
    final velocity = _tracker?.getVelocity().pixelsPerSecond ?? Offset.zero;
    _tracker = null;
    if (!_drag.active || _drag.locked) return;
    final o = _drag.offset;
    final dismiss = (o.dy > _dismissDistance && velocity.dy > -200) ||
        velocity.dy > 750 ||
        (o.dy < 40 && (o.dx > 100 || velocity.dx > 750));
    if (dismiss) {
      _drag.locked = true;
      final travel = math.max(
        160.0, (_source.card.center - (o + _screen.center(Offset.zero))).distance);
      widget.route.release(-(velocity.distance / travel).clamp(0.0, 6.0));
    } else {
      _settleFrom = o;
      _settle.animateWith(SpringSimulation(
        SpringDescription.withDurationAndBounce(
          duration: const Duration(milliseconds: 380), bounce: 0.12),
        1, 0, 0,
        snapToEnd: true,
      ));
    }
    _armed = false;
  }

  Size get _screen => MediaQuery.sizeOf(context);

  Rect _pageArt() {
    final page = _pageKey.currentContext?.findRenderObject();
    final art = _artKey.currentContext?.findRenderObject();
    if (page is RenderBox && art is RenderBox && art.attached && art.hasSize) {
      return art.localToGlobal(Offset.zero, ancestor: page) & art.size;
    }
    return Rect.fromCenter(
      center: Offset(_screen.width / 2, 170), width: 200, height: 200);
  }

  static double _band(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final size = _screen;

    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: widget.animation, child: _page);
    }

    final cardCopy = route.cardBuilder(
      context,
      Opacity(opacity: 0, child: route.art),
    );

    return Material(
      type: MaterialType.transparency,
      child: Listener(
        onPointerDown: (e) {
          _settle.stop();
          _tracker = VelocityTracker.withKind(e.kind)
            ..addPosition(e.timeStamp, e.position);
        },
        onPointerMove: _onMove,
        onPointerUp: (_) => _onRelease(),
        onPointerCancel: (_) => _onRelease(),
        child: AnimatedBuilder(
          animation: Listenable.merge([widget.animation, _drag]),
          builder: (context, _) {
            final t = widget.animation.value;
            final flying = t < 1;
            if (flying) _source = route.source.measure() ?? _source;

            final pull = (_drag.offset.distance / 320).clamp(0.0, 1.0);
            final shrink = 1 - 0.16 * pull;
            final resting = Rect.fromLTWH(
              _drag.offset.dx + size.width * (1 - shrink) / 2,
              _drag.offset.dy * 0.8 + size.height * (1 - shrink) * 0.25,
              size.width * shrink,
              size.height * shrink,
            );
            final rect = Rect.lerp(_source.card, resting, t)!;
            final scale = rect.width / size.width;
            final radius = lerpDouble(
              route.radius, OrbitRadius.panel * math.min(pull * 5, 1), t)!;

            return Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Palette.ink.withValues(alpha: 0.72 * t * (1 - 0.5 * pull)),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRSuperellipse(
                    clipBehavior: flying || pull > 0 ? Clip.antiAlias : Clip.none,
                    borderRadius: BorderRadius.circular(radius),
                    child: Container(
                      color: Color.lerp(route.color, OrbitColors.page, t)!,
                      foregroundDecoration: ShapeDecoration(
                        shape: RoundedSuperellipseBorder(
                          borderRadius: BorderRadius.circular(radius),
                          side: BorderSide(
                            color: OrbitColors.line.withValues(
                              alpha: flying ? 1 - _band(t, 0.9, 1) : math.min(pull * 5, 1)),
                            width: 1.2))),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Opacity(
                            opacity: _band(t, 0.12, 0.6),
                            child: OverflowBox(
                              alignment: Alignment.topLeft,
                              minWidth: size.width,
                              maxWidth: size.width,
                              minHeight: size.height,
                              maxHeight: size.height,
                              child: Transform.scale(
                                scale: scale,
                                alignment: Alignment.topLeft,
                                child: _page,
                              ),
                            ),
                          ),
                          if (t < 0.3)
                            IgnorePointer(
                              child: ExcludeSemantics(
                                child: Opacity(
                                  opacity: 1 - _band(t, 0, 0.3),
                                  child: OverflowBox(
                                    alignment: Alignment.topLeft,
                                    minWidth: _source.layoutSize.width,
                                    maxWidth: _source.layoutSize.width,
                                    minHeight: _source.layoutSize.height,
                                    maxHeight: _source.layoutSize.height,
                                    child: Transform.scale(
                                      scale: rect.width / _source.layoutSize.width,
                                      alignment: Alignment.topLeft,
                                      child: cardCopy,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (flying)
                  Positioned.fromRect(
                    rect: () {
                      final a = _pageArt();
                      return Rect.lerp(
                        _source.art,
                        (rect.topLeft + a.topLeft * scale) & (a.size * scale),
                        t,
                      )!;
                    }(),
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.circular(
                              lerpDouble(route.artRadius, OrbitRadius.hero, t)!)),
                          shadows: [BoxShadow.lerp(null, _artShadow, t)!],
                        ),
                        child: ClipRSuperellipse(
                          borderRadius: BorderRadius.circular(
                            lerpDouble(route.artRadius, OrbitRadius.hero, t)!),
                          child: route.art,
                        ),
                      ),
                    ),
                  ),
                if (!flying)
                  Positioned(
                    left: 0, top: 0, bottom: 0, width: 22,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragUpdate: (d) {
                        if (_drag.locked || _drag.active) return;
                        _drag.offset = Offset(math.max(d.delta.dx, 0.01), 0);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
