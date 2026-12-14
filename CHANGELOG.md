## [1.0.0] - 14/12/2026

* Initial release.
* `RingCarousel`: items laid out on a 3D ring that rotates around a vertical axis.
* Geometry: `radius`, `perspective`, `pitch`, `itemSize` and `alignment`.
* `RingOrientation` (`outward`, `inward`, `radial`) and `orientationOffset` to choose how item faces point.
* `itemEffect` to set opacity, scale and offset of each item from its position on the ring.
* `center` widget that does not rotate, drawn between the back and the front items.
* Drag with inertia and snapping, auto rotation, `backfaceVisible`.
* `RingCarouselController` to read the rotation and move to an item with or without animation.
* `onItemTap` and `onFocusedIndexChanged` callbacks.
* Example: ring of photos with a title in the center and sliders for the main parameters, for Android, iOS and web.
