import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_ring_carousel/flutter_ring_carousel.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _card(int i) => ColoredBox(
  color: HSVColor.fromAHSV(1, (i * 37) % 360.0, 0.6, 0.9).toColor(),
  child: Center(child: Text('$i', textDirection: TextDirection.ltr)),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(child: SizedBox(width: 800, height: 500, child: child)),
);

void main() {
  testWidgets('golden: radial ring with pitch', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('rb'),
        child: ColoredBox(
          color: const Color(0xFFFFF3E8),
          child: _host(
            RingCarousel(
              itemCount: 24,
              itemSize: const Size(110, 150),
              itemBuilder: (c, i) => _card(i),
              orientation: RingOrientation.radial,
              pitch: -0.25,
              radius: 330,
              perspective: 0.0009,
              alignment: const Alignment(0, 0.5),
              center: const Text('Title', textDirection: TextDirection.ltr),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('rb')),
      matchesGoldenFile('goldens/radial.png'),
    );
  });

  testWidgets('golden: outward ring', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('rb'),
        child: ColoredBox(
          color: const Color(0xFFFFF3E8),
          child: _host(
            RingCarousel(
              itemCount: 12,
              itemSize: const Size(110, 150),
              itemBuilder: (c, i) => _card(i),
              radius: 260,
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('rb')),
      matchesGoldenFile('goldens/outward.png'),
    );
  });

  testWidgets('controller animates the chosen item to the front', (
    tester,
  ) async {
    final c = RingCarouselController();
    final focused = <int>[];
    await tester.pumpWidget(
      _host(
        RingCarousel(
          controller: c,
          itemCount: 10,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
          onFocusedIndexChanged: focused.add,
        ),
      ),
    );
    expect(c.focusedIndex, 0);
    c.animateToIndex(3);
    await tester.pumpAndSettle();
    expect(c.focusedIndex, 3);
    expect(c.rotation, closeTo(-3 * 2 * math.pi / 10, 1e-9));
    expect(focused.last, 3);
  });

  testWidgets('shortest path wraps around', (tester) async {
    final c = RingCarouselController();
    await tester.pumpWidget(
      _host(
        RingCarousel(
          controller: c,
          itemCount: 10,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
        ),
      ),
    );
    c.jumpToIndex(9);
    expect(c.rotation, closeTo(2 * math.pi / 10, 1e-9));
    expect(c.focusedIndex, 9);
  });

  testWidgets('initialIndex puts the item at the front', (tester) async {
    final c = RingCarouselController();
    await tester.pumpWidget(
      _host(
        RingCarousel(
          controller: c,
          initialIndex: 4,
          itemCount: 8,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
        ),
      ),
    );
    expect(c.focusedIndex, 4);
  });

  testWidgets('drag rotates and snaps to an item', (tester) async {
    final c = RingCarouselController();
    await tester.pumpWidget(
      _host(
        RingCarousel(
          controller: c,
          itemCount: 10,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
          radius: 200,
          inertia: false,
        ),
      ),
    );
    await tester.drag(find.byType(RingCarousel), const Offset(100, 0));
    await tester.pumpAndSettle();
    final step = 2 * math.pi / 10;
    expect(
      c.rotation / step,
      closeTo((c.rotation / step).roundToDouble(), 1e-6),
    );
    expect(c.focusedIndex, isNot(0));
  });

  testWidgets('tap reports the item index', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _host(
        RingCarousel(
          itemCount: 6,
          itemSize: const Size(100, 100),
          itemBuilder: (ctx, i) => _card(i),
          onItemTap: (i) => tapped = i,
        ),
      ),
    );
    await tester.tap(find.text('0'));
    expect(tapped, 0);
  });

  testWidgets('backfaceVisible false hides items facing away', (tester) async {
    await tester.pumpWidget(
      _host(
        RingCarousel(
          itemCount: 8,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
          backfaceVisible: false,
          itemEffect: (s) => const RingItemEffect(),
        ),
      ),
    );
    // Items on the back half face away from the viewer.
    expect(find.byType(RingCarousel), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('autoRotate advances the ring when idle', (tester) async {
    final c = RingCarouselController();
    await tester.pumpWidget(
      _host(
        RingCarousel(
          controller: c,
          itemCount: 8,
          itemSize: const Size(60, 80),
          itemBuilder: (ctx, i) => _card(i),
          autoRotateSpeed: 1,
          autoRotateResumeDelay: Duration.zero,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(c.rotation, greaterThan(0.5));
  });
}
