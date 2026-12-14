part of 'ring_carousel.dart';

/// Controls and observes the rotation of a `RingCarousel`.
///
/// The rotation is in radians. A rotation of `-index * 2 * pi / itemCount`
/// brings item `index` to the front of the ring.
class RingCarouselController extends ChangeNotifier {
  /// Creates a controller with an optional [initialRotation] in radians.
  RingCarouselController({double initialRotation = 0})
    : _rotation = initialRotation;

  double _rotation;
  int _itemCount = 0;
  Future<void> Function(double, Duration, Curve)? _animator;

  /// Current rotation of the ring in radians.
  double get rotation => _rotation;

  /// Whether a carousel is using this controller.
  bool get isAttached => _animator != null;

  /// Index of the item at the front of the ring, or null before attach.
  int? get focusedIndex {
    if (_itemCount == 0) return null;
    final step = 2 * math.pi / _itemCount;
    return _wrap((-_rotation / step).round(), _itemCount);
  }

  /// Rotation that brings [index] to the front by the shortest way.
  double rotationForIndex(int index) {
    assert(_itemCount > 0, 'Controller is not attached to a carousel.');
    final step = 2 * math.pi / _itemCount;
    final target = -index * step;
    final turns = ((_rotation - target) / (2 * math.pi)).round();
    return target + turns * 2 * math.pi;
  }

  /// Sets the rotation immediately.
  void jumpTo(double radians) => _setRotation(radians);

  /// Brings [index] to the front immediately.
  void jumpToIndex(int index) => _setRotation(rotationForIndex(index));

  /// Animates the rotation to [radians].
  Future<void> animateTo(
    double radians, {
    Duration duration = const Duration(milliseconds: 600),
    Curve curve = Curves.easeOutCubic,
  }) {
    final animator = _animator;
    if (animator == null) {
      _setRotation(radians);
      return Future.value();
    }
    return animator(radians, duration, curve);
  }

  /// Animates item [index] to the front by the shortest way.
  Future<void> animateToIndex(
    int index, {
    Duration duration = const Duration(milliseconds: 600),
    Curve curve = Curves.easeOutCubic,
  }) {
    return animateTo(rotationForIndex(index), duration: duration, curve: curve);
  }

  /// Animates to the next item.
  Future<void> next({
    Duration duration = const Duration(milliseconds: 600),
    Curve curve = Curves.easeOutCubic,
  }) {
    final i = focusedIndex ?? 0;
    return animateToIndex(i + 1, duration: duration, curve: curve);
  }

  /// Animates to the previous item.
  Future<void> previous({
    Duration duration = const Duration(milliseconds: 600),
    Curve curve = Curves.easeOutCubic,
  }) {
    final i = focusedIndex ?? 0;
    return animateToIndex(i - 1, duration: duration, curve: curve);
  }

  void _setRotation(double radians) {
    if (radians == _rotation) return;
    _rotation = radians;
    notifyListeners();
  }

  void _attach(
    int itemCount,
    Future<void> Function(double, Duration, Curve) animator,
  ) {
    _itemCount = itemCount;
    _animator = animator;
  }

  void _detach() {
    _animator = null;
    _itemCount = 0;
  }

  static int _wrap(int i, int n) => ((i % n) + n) % n;
}
