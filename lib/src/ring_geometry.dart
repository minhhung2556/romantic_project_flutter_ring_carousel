import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Which way the face of an item points relative to the ring.
enum RingOrientation {
  /// The face points away from the ring center, like posters on a drum.
  outward,

  /// The face points toward the ring center.
  inward,

  /// The face points along the direction of travel, so items at the front of
  /// the ring are seen edge-on and items at the sides show their faces.
  radial,
}

/// Where an item currently is on the ring.
@immutable
class RingItemState {
  /// Creates the state of one item.
  const RingItemState({
    required this.index,
    required this.angle,
    required this.depth,
  });

  /// Index of the item in the list.
  final int index;

  /// Angle on the ring in radians, normalized to (-pi, pi]. 0 is the front.
  final double angle;

  /// 1 at the front of the ring, 0 at the back.
  final double depth;
}

/// Visual adjustments applied on top of an item's position on the ring.
@immutable
class RingItemEffect {
  /// Creates an effect. The defaults leave the item untouched.
  const RingItemEffect({
    this.opacity = 1,
    this.scale = 1,
    this.offset = Offset.zero,
  });

  /// Opacity from 0 to 1.
  final double opacity;

  /// Extra scale applied to the item.
  final double scale;

  /// Extra screen-space translation applied to the item.
  final Offset offset;
}

/// Computes the [RingItemEffect] of an item from its [RingItemState].
typedef RingItemEffectBuilder = RingItemEffect Function(RingItemState state);

/// Default effect: items fade out toward the back of the ring.
RingItemEffect defaultRingItemEffect(RingItemState state) {
  return RingItemEffect(opacity: Curves.easeIn.transform(state.depth));
}

/// Normalizes [angle] to (-pi, pi].
double normalizeAngle(double angle) {
  const twoPi = 2 * math.pi;
  var a = angle % twoPi;
  if (a > math.pi) a -= twoPi;
  if (a <= -math.pi) a += twoPi;
  return a;
}

/// Angle in radians of the face of an item sitting at [angle] on the ring.
double ringFaceAngle(
  double angle,
  RingOrientation orientation,
  double orientationOffset,
) {
  final base = switch (orientation) {
    RingOrientation.outward => -angle,
    RingOrientation.inward => -angle + math.pi,
    RingOrientation.radial => -angle + math.pi / 2,
  };
  return base + orientationOffset;
}

/// Builds the transform of one item. The item must be laid out at the ring
/// center and use the center as the transform origin, so that the vanishing
/// point of the perspective is the ring center.
Matrix4 ringItemMatrix({
  required double angle,
  required double radius,
  required double perspective,
  required double pitch,
  required double faceAngle,
  double scale = 1,
}) {
  final m = Matrix4.identity()
    ..setEntry(3, 2, perspective)
    // The ring center sits one radius behind the front of the ring.
    ..translateByDouble(0, 0, radius, 1)
    ..rotateX(pitch)
    ..translateByDouble(
      radius * math.sin(angle),
      0,
      -radius * math.cos(angle),
      1,
    )
    ..rotateY(faceAngle);
  if (scale != 1) m.scaleByDouble(scale, scale, 1, 1);
  return m;
}
