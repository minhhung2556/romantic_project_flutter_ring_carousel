import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ring_geometry.dart';

part 'ring_carousel_controller.dart';

/// A ring of items rotating in 3D around a vertical axis.
///
/// Items are laid out evenly on a circle. Dragging rotates the ring, with
/// optional inertia and snapping. Everything about the geometry (radius,
/// perspective, camera pitch, item facing) and the look of each item (opacity,
/// scale, offset by depth) can be changed.
class RingCarousel extends StatefulWidget {
  /// Creates a ring carousel.
  const RingCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemSize,
    this.controller,
    this.initialIndex = 0,
    this.radius,
    this.perspective = 0.0008,
    this.pitch = 0,
    this.orientation = RingOrientation.outward,
    this.orientationOffset = 0,
    this.itemEffect = defaultRingItemEffect,
    this.backfaceVisible = true,
    this.alignment = Alignment.center,
    this.center,
    this.centerDepth = 0.5,
    this.dragEnabled = true,
    this.dragSensitivity = 1,
    this.reverseDrag = false,
    this.inertia = true,
    this.friction = 0.05,
    this.snap = true,
    this.snapDuration = const Duration(milliseconds: 600),
    this.snapCurve = Curves.easeOutCubic,
    this.autoRotateSpeed = 0,
    this.autoRotateResumeDelay = const Duration(seconds: 2),
    this.onFocusedIndexChanged,
    this.onItemTap,
    this.clipBehavior = Clip.none,
  }) : assert(itemCount >= 0),
       assert(perspective >= 0),
       assert(friction > 0);

  /// Number of items on the ring.
  final int itemCount;

  /// Builds an item. Called when the widget configuration changes, not on
  /// every frame, so heavy children such as images are built once.
  final IndexedWidgetBuilder itemBuilder;

  /// Size of every item before the 3D transform.
  final Size itemSize;

  /// Optional controller to read and drive the rotation.
  final RingCarouselController? controller;

  /// Item shown at the front at start. Ignored if the controller has a
  /// non-zero rotation.
  final int initialIndex;

  /// Radius of the ring in logical pixels. Defaults to 40% of the width.
  final double? radius;

  /// Perspective strength, the value of the 3D matrix entry (3, 2). 0 is flat.
  final double perspective;

  /// Camera pitch in radians. Positive looks at the ring from above.
  final double pitch;

  /// Which way item faces point.
  final RingOrientation orientation;

  /// Extra rotation of item faces in radians, added to [orientation].
  final double orientationOffset;

  /// Opacity, scale and offset of each item from its position on the ring.
  final RingItemEffectBuilder itemEffect;

  /// Whether items turned away from the viewer are drawn.
  final bool backfaceVisible;

  /// Where the ring center sits inside the available area.
  final AlignmentGeometry alignment;

  /// Optional widget that does not rotate. Items behind [centerDepth] are
  /// drawn under it, items in front of it are drawn over it.
  final Widget? center;

  /// Depth from 0 (back) to 1 (front) at which [center] is inserted.
  final double centerDepth;

  /// Whether dragging rotates the ring.
  final bool dragEnabled;

  /// Multiplier on the drag distance converted to rotation.
  final double dragSensitivity;

  /// Flips the drag direction.
  final bool reverseDrag;

  /// Whether the ring keeps spinning after a fling.
  final bool inertia;

  /// Friction of the fling, as in [FrictionSimulation]. Lower spins longer.
  final double friction;

  /// Whether the ring settles with an item at the front.
  final bool snap;

  /// Duration of the settle animation.
  final Duration snapDuration;

  /// Curve of the settle animation.
  final Curve snapCurve;

  /// Spin speed in radians per second when idle. 0 disables auto rotation.
  final double autoRotateSpeed;

  /// Idle time after an interaction before auto rotation resumes.
  final Duration autoRotateResumeDelay;

  /// Called when another item reaches the front.
  final ValueChanged<int>? onFocusedIndexChanged;

  /// Called when an item is tapped.
  final ValueChanged<int>? onItemTap;

  /// Clip applied to the ring area.
  final Clip clipBehavior;

  @override
  State<RingCarousel> createState() => _RingCarouselState();
}

class _RingCarouselState extends State<RingCarousel>
    with TickerProviderStateMixin {
  late RingCarouselController _controller;
  bool _ownsController = false;
  late final AnimationController _anim;
  late final Ticker _autoTicker;
  List<Widget> _children = const [];
  bool _dragging = false;
  Duration _lastInteraction = Duration.zero;
  Duration _autoNow = Duration.zero;
  Duration _autoLast = Duration.zero;
  int? _lastFocused;

  double get _step =>
      widget.itemCount == 0 ? 0 : 2 * math.pi / widget.itemCount;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController.unbounded(vsync: this)
      ..addListener(() => _controller._setRotation(_anim.value));
    _autoTicker = createTicker(_onAutoTick);
    _bindController(initial: true);
    _rebuildChildren();
    _syncAutoTicker();
  }

  void _bindController({bool initial = false}) {
    final given = widget.controller;
    if (given != null) {
      _controller = given;
      _ownsController = false;
    } else {
      _controller = RingCarouselController();
      _ownsController = true;
    }
    if (initial && _controller.rotation == 0 && widget.itemCount > 0) {
      _controller.jumpTo(-widget.initialIndex * _step);
    }
    _controller
      .._attach(widget.itemCount, _animateTo)
      ..addListener(_onControllerChanged);
    _lastFocused = _controller.focusedIndex;
  }

  void _unbindController() {
    _controller.removeListener(_onControllerChanged);
    _controller._detach();
    if (_ownsController) _controller.dispose();
  }

  void _onControllerChanged() {
    final f = _controller.focusedIndex;
    if (f != _lastFocused) {
      _lastFocused = f;
      if (f != null) widget.onFocusedIndexChanged?.call(f);
    }
  }

  void _rebuildChildren() {
    _children = List<Widget>.generate(
      widget.itemCount,
      (i) => KeyedSubtree(
        key: ValueKey<int>(i),
        child: Builder(builder: (c) => widget.itemBuilder(c, i)),
      ),
    );
  }

  @override
  void didUpdateWidget(RingCarousel old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _unbindController();
      _bindController();
    } else {
      _controller._itemCount = widget.itemCount;
    }
    _rebuildChildren();
    _syncAutoTicker();
  }

  @override
  void dispose() {
    _autoTicker.dispose();
    _anim.dispose();
    _unbindController();
    super.dispose();
  }

  // Auto rotation -----------------------------------------------------------

  void _syncAutoTicker() {
    if (widget.autoRotateSpeed != 0) {
      if (!_autoTicker.isActive) {
        _autoLast = Duration.zero;
        _autoTicker.start();
      }
    } else if (_autoTicker.isActive) {
      _autoTicker.stop();
    }
  }

  void _onAutoTick(Duration elapsed) {
    _autoNow = elapsed;
    final dt = (elapsed - _autoLast).inMicroseconds / 1e6;
    _autoLast = elapsed;
    if (_dragging || _anim.isAnimating) return;
    if (elapsed - _lastInteraction < widget.autoRotateResumeDelay) return;
    _controller._setRotation(
      _controller.rotation + widget.autoRotateSpeed * dt,
    );
  }

  void _markInteraction() => _lastInteraction = _autoNow;

  // Animation ---------------------------------------------------------------

  Future<void> _animateTo(double target, Duration d, Curve c) {
    _markInteraction();
    _anim.stop();
    _anim.value = _controller.rotation;
    return _anim
        .animateTo(target, duration: d, curve: c)
        .orCancel
        .catchError((Object _) {});
  }

  // Gestures ----------------------------------------------------------------

  double _radiusFor(BoxConstraints c) =>
      widget.radius ??
      (c.hasBoundedWidth ? c.maxWidth * 0.4 : widget.itemSize.width * 2);

  double _pxToRad(double px, double radius) {
    final dir = widget.reverseDrag ? -1 : 1;
    return dir * px * widget.dragSensitivity / math.max(radius, 1);
  }

  void _onDragStart(DragStartDetails d) {
    _dragging = true;
    _anim.stop();
    _markInteraction();
  }

  void _onDragUpdate(DragUpdateDetails d, double radius) {
    _controller._setRotation(
      _controller.rotation + _pxToRad(d.delta.dx, radius),
    );
  }

  void _onDragEnd(DragEndDetails d, double radius) {
    _dragging = false;
    _markInteraction();
    final v = _pxToRad(d.velocity.pixelsPerSecond.dx, radius);
    final start = _controller.rotation;
    if (widget.inertia && v.abs() > 0.05) {
      final sim = FrictionSimulation(widget.friction, start, v);
      if (widget.snap && _step > 0) {
        _animateTo(_snapped(sim.finalX), widget.snapDuration, widget.snapCurve);
      } else {
        _anim.value = start;
        _anim.animateWith(sim);
      }
    } else if (widget.snap && _step > 0) {
      _animateTo(_snapped(start), widget.snapDuration, widget.snapCurve);
    }
  }

  double _snapped(double r) => (r / _step).round() * _step;

  // Build -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final radius = _radiusFor(constraints);
        Widget ring = AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => _buildRing(context, radius),
        );
        if (widget.dragEnabled) {
          ring = GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: (d) => _onDragUpdate(d, radius),
            onHorizontalDragEnd: (d) => _onDragEnd(d, radius),
            onHorizontalDragCancel: () => _dragging = false,
            child: ring,
          );
        }
        return ring;
      },
    );
  }

  Widget _buildRing(BuildContext context, double radius) {
    final n = widget.itemCount;
    final rotation = _controller.rotation;
    final entries = <_Entry>[];
    for (var i = 0; i < n; i++) {
      final angle = normalizeAngle(rotation + i * _step);
      final cosA = math.cos(angle);
      final face = ringFaceAngle(
        angle,
        widget.orientation,
        widget.orientationOffset,
      );
      if (!widget.backfaceVisible && math.cos(face) < 0) continue;
      final state = RingItemState(
        index: i,
        angle: angle,
        depth: (1 + cosA) / 2,
      );
      final effect = widget.itemEffect(state);
      if (effect.opacity <= 0) continue;
      entries.add(_Entry(i, cosA, state, effect, face));
    }
    entries.sort((a, b) => a.cosA.compareTo(b.cosA));

    final children = <Widget>[];
    var centerInserted = widget.center == null;
    final centerCos = 2 * widget.centerDepth - 1;
    Widget centerWidget() =>
        Align(alignment: widget.alignment, child: widget.center);
    for (final e in entries) {
      if (!centerInserted && e.cosA >= centerCos) {
        children.add(centerWidget());
        centerInserted = true;
      }
      children.add(_buildItem(e, radius));
    }
    if (!centerInserted) children.add(centerWidget());

    return Stack(
      clipBehavior: widget.clipBehavior,
      fit: StackFit.expand,
      children: children,
    );
  }

  Widget _buildItem(_Entry e, double radius) {
    final m = ringItemMatrix(
      angle: e.state.angle,
      radius: radius,
      perspective: widget.perspective,
      pitch: widget.pitch,
      faceAngle: e.face,
      scale: e.effect.scale,
    );
    Widget child = _children[e.index];
    if (widget.onItemTap != null) {
      child = GestureDetector(
        onTap: () => widget.onItemTap!(e.index),
        child: child,
      );
    }
    if (e.effect.opacity < 1) {
      child = Opacity(opacity: e.effect.opacity.clamp(0.0, 1.0), child: child);
    }
    child = SizedBox.fromSize(size: widget.itemSize, child: child);
    child = Transform(alignment: Alignment.center, transform: m, child: child);
    if (e.effect.offset != Offset.zero) {
      child = Transform.translate(offset: e.effect.offset, child: child);
    }
    return KeyedSubtree(
      key: ValueKey<int>(e.index),
      child: Align(alignment: widget.alignment, child: child),
    );
  }
}

class _Entry {
  _Entry(this.index, this.cosA, this.state, this.effect, this.face);
  final int index;
  final double cosA;
  final RingItemState state;
  final RingItemEffect effect;
  final double face;
}
