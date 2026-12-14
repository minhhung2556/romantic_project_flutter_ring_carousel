# Romantic Project - Flutter Ring Carousel

A ring of items that rotates in 3D. Drag it, fling it, let it snap, and shape it with the radius, perspective, camera pitch, item facing and per-depth effects.

## Demo

![demo](https://raw.githubusercontent.com/minhhung2556/romantic_project_flutter_ring_carousel/main/demo.gif)

## Features

- One widget, `RingCarousel`, for one job: items placed evenly on a circle that turns around a vertical axis.
- Any widget can be an item: images, cards, buttons.
- Three item facings: `outward` (like posters on a drum), `inward`, and `radial` (front items are seen edge-on, side items show their faces). `orientationOffset` adds any extra angle.
- Camera `pitch` to look at the ring from above or below, and `perspective` to set the depth.
- `itemEffect` gives each item an opacity, scale and offset computed from its place on the ring, for example to fade the back of the ring.
- `center` widget that does not rotate. Items behind it are drawn under it, items in front are drawn over it.
- Drag with inertia, snapping to an item, and optional auto rotation that resumes after a pause.
- `RingCarouselController` to read the rotation and to move to an item, by the shortest way, with or without animation.
- Items are built once, not on every frame, so heavy children such as network images stay cheap.
- No dependency other than Flutter.

## Platform setup

No setup is needed. The package works on Android, iOS, web and desktop.

## Usage samples

A ring of photos with a title in the middle:

```dart
RingCarousel(
  itemCount: photos.length,
  itemSize: const Size(110, 150),
  itemBuilder: (context, index) => Image.network(photos[index], fit: BoxFit.cover),
  orientation: RingOrientation.radial,
  pitch: 0.22,
  center: const Text('Festival'),
)
```

Control it from code:

```dart
final controller = RingCarouselController();

RingCarousel(
  controller: controller,
  itemCount: 12,
  itemSize: const Size(120, 160),
  itemBuilder: (context, index) => MyCard(index),
  onFocusedIndexChanged: (index) => debugPrint('front: $index'),
  onItemTap: controller.animateToIndex,
);

controller.next();
```

Choose how items fade with depth:

```dart
RingCarousel(
  // ...
  itemEffect: (state) => RingItemEffect(
    opacity: state.depth,          // 1 at the front, 0 at the back
    scale: 0.8 + 0.2 * state.depth,
  ),
)
```

## Customization

### RingCarousel

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `itemCount` | `int` | required | Number of items on the ring. |
| `itemBuilder` | `IndexedWidgetBuilder` | required | Builds an item. Called when the configuration changes, not on every frame. |
| `itemSize` | `Size` | required | Size of every item before the 3D transform. |
| `controller` | `RingCarouselController?` | `null` | Reads and drives the rotation. |
| `initialIndex` | `int` | `0` | Item at the front at start. |
| `radius` | `double?` | 40% of the width | Radius of the ring in logical pixels. |
| `perspective` | `double` | `0.0008` | Perspective strength. `0` is flat. |
| `pitch` | `double` | `0` | Camera pitch in radians. Positive looks from above. |
| `orientation` | `RingOrientation` | `outward` | Which way item faces point. |
| `orientationOffset` | `double` | `0` | Extra rotation of item faces in radians. |
| `itemEffect` | `RingItemEffectBuilder` | `defaultRingItemEffect` | Opacity, scale and offset of each item from its place on the ring. |
| `backfaceVisible` | `bool` | `true` | Whether items turned away from the viewer are drawn. |
| `alignment` | `AlignmentGeometry` | `Alignment.center` | Where the ring center sits in the available area. |
| `center` | `Widget?` | `null` | Widget that does not rotate. |
| `centerDepth` | `double` | `0.5` | Depth, from 0 (back) to 1 (front), at which `center` is inserted. |
| `dragEnabled` | `bool` | `true` | Whether dragging rotates the ring. |
| `dragSensitivity` | `double` | `1` | Multiplier on the drag distance. |
| `reverseDrag` | `bool` | `false` | Flips the drag direction. |
| `inertia` | `bool` | `true` | Keep spinning after a fling. |
| `friction` | `double` | `0.05` | Friction of the fling. Lower spins longer. |
| `snap` | `bool` | `true` | Settle with an item at the front. |
| `snapDuration` | `Duration` | `600 ms` | Duration of the settle animation. |
| `snapCurve` | `Curve` | `Curves.easeOutCubic` | Curve of the settle animation. |
| `autoRotateSpeed` | `double` | `0` | Idle spin speed in radians per second. `0` turns it off. |
| `autoRotateResumeDelay` | `Duration` | `2 s` | Idle time after an interaction before auto rotation resumes. |
| `onFocusedIndexChanged` | `ValueChanged<int>?` | `null` | Called when another item reaches the front. |
| `onItemTap` | `ValueChanged<int>?` | `null` | Called when an item is tapped. |
| `clipBehavior` | `Clip` | `Clip.none` | Clip applied to the ring area. |

The widget fills the space it is given, so give it a bounded height.

### RingOrientation

| Value | Description |
| --- | --- |
| `outward` | The face points away from the ring center. |
| `inward` | The face points toward the ring center. |
| `radial` | Front items are seen edge-on and side items show their faces. |

### RingItemState and RingItemEffect

| Member | Type | Description |
| --- | --- | --- |
| `RingItemState.index` | `int` | Index of the item. |
| `RingItemState.angle` | `double` | Angle on the ring in radians, `0` at the front, in (-pi, pi]. |
| `RingItemState.depth` | `double` | `1` at the front of the ring, `0` at the back. |
| `RingItemEffect.opacity` | `double` | Opacity from 0 to 1. Items at 0 are not drawn. |
| `RingItemEffect.scale` | `double` | Extra scale of the item. |
| `RingItemEffect.offset` | `Offset` | Extra screen-space translation of the item. |

### RingCarouselController

| Member | Description |
| --- | --- |
| `rotation` | Current rotation in radians. |
| `focusedIndex` | Index of the item at the front, or `null` before it is attached. |
| `jumpTo(radians)`, `jumpToIndex(index)` | Move at once. |
| `animateTo(radians)`, `animateToIndex(index)` | Animate, by the shortest way for an index. |
| `next()`, `previous()` | Animate to the next or previous item. |

## Credits

The look of the ring is inspired by the design [Music Festival Website Animation Interaction](https://dribbble.com/shots/27418434-Music-Festival-Website-Animation-Interaction) on Dribbble. Thanks to its designer for the idea. This package is an independent implementation and does not include any asset from that design.

## Development environment

- Flutter >=3.47.0 and Dart ^3.13.0.
- The example uses `material_ui`.
- Run `flutter analyze` and `flutter test` in the package folder.
