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
    this.color = OrbitColors.surface,
  });

  final Widget art;
  final Widget Function(BuildContext context, Widget art) builder;
  final WidgetBuilder page;
  final String label;
  final double radius;
  final double artRadius;
  final Color color;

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
      color = source.widget.color;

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
