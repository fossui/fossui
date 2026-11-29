import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:fossui/src/theme/colors/foss_colors.dart';

/// The physical side of an anchor a floating overlay opens on, after any RTL
/// resolution. The overlay flips to the opposite side when it would overflow.
enum AnchorSide {
  /// Above the anchor.
  top,

  /// Below the anchor.
  bottom,

  /// The left of the anchor.
  left,

  /// The right of the anchor.
  right,
}

/// How a floating overlay aligns to its anchor along the cross axis of its
/// [AnchorSide]: the horizontal axis for [AnchorSide.top] / [AnchorSide.bottom],
/// the vertical axis for [AnchorSide.left] / [AnchorSide.right].
enum AnchorAlign {
  /// Flush with the anchor's leading edge on the cross axis.
  start,

  /// Centered on the anchor's cross axis.
  center,

  /// Flush with the anchor's trailing edge on the cross axis.
  end,
}

/// Default gap between an anchored overlay and its anchor, in logical pixels.
const double kAnchorSideOffset = 4;

/// Keeps an anchored overlay this far off the viewport edge on overflow.
const double kAnchorViewportMargin = 8;

/// The least room beside an anchor worth shrinking an overlay into. With less
/// on both sides, a tooltip on a full-screen image for instance, the overlay
/// keeps its size and overlaps the anchor rather than collapsing to nothing.
const double kAnchorMinRoom = 48;

/// Positions a floating overlay against [anchor] on the preferred [side] and
/// [align], flipping and clamping so it never overflows the screen or covers
/// its anchor. All values are physical: callers resolve the reading direction
/// before constructing the delegate.
///
/// The overlay stays [kAnchorViewportMargin] inside the area left after
/// [padding], typically [overlaySafeArea]. It keeps [side] while the child
/// fits there and otherwise opens on whichever side has more room. Its extent
/// along the main axis is capped to that larger room, so a child too big for
/// either side shrinks rather than sliding over the anchor, unless that room
/// is under [kAnchorMinRoom].
class AnchoredLayout extends SingleChildLayoutDelegate {
  /// Creates a layout delegate anchored to [anchor].
  AnchoredLayout({
    required this.anchor,
    required this.side,
    this.align = AnchorAlign.center,
    this.sideOffset = kAnchorSideOffset,
    this.alignOffset = 0,
    this.padding = EdgeInsets.zero,
  });

  /// The anchor rectangle in the overlay's coordinate space.
  final Rect anchor;

  /// The preferred side to open on.
  final AnchorSide side;

  /// The cross-axis alignment against the anchor.
  final AnchorAlign align;

  /// The gap from the anchor along the main axis.
  final double sideOffset;

  /// The shift along the cross axis, in the physical direction of [align].
  final double alignOffset;

  /// Insets from the overlay's edges the child never enters, such as the
  /// system bars and the keyboard.
  final EdgeInsets padding;

  /// The area the child may occupy within an overlay of [size].
  Rect _bounds(Size size) =>
      padding.deflateRect(Offset.zero & size).deflate(kAnchorViewportMargin);

  /// The room between the anchor and the edge of [bounds] on [side].
  double _room(Rect bounds, AnchorSide side) => switch (side) {
    AnchorSide.top => anchor.top - sideOffset - bounds.top,
    AnchorSide.bottom => bounds.bottom - anchor.bottom - sideOffset,
    AnchorSide.left => anchor.left - sideOffset - bounds.left,
    AnchorSide.right => bounds.right - anchor.right - sideOffset,
  };

  static AnchorSide _opposite(AnchorSide side) => switch (side) {
    AnchorSide.top => AnchorSide.bottom,
    AnchorSide.bottom => AnchorSide.top,
    AnchorSide.left => AnchorSide.right,
    AnchorSide.right => AnchorSide.left,
  };

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final bounds = _bounds(constraints.biggest);
    final room = math.max(
      _room(bounds, side),
      _room(bounds, _opposite(side)),
    );
    final vertical = side == AnchorSide.top || side == AnchorSide.bottom;
    final full = vertical ? bounds.height : bounds.width;
    final main = room < kAnchorMinRoom ? full : room;
    return BoxConstraints(
      maxWidth: math.max(0, vertical ? bounds.width : main),
      maxHeight: math.max(0, vertical ? main : bounds.height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bounds = _bounds(size);
    final position = _place(childSize, _resolveSide(bounds, childSize));
    return Offset(
      _clamp(position.dx, bounds.left, bounds.right - childSize.width),
      _clamp(position.dy, bounds.top, bounds.bottom - childSize.height),
    );
  }

  /// Keeps [value] within `[lo, hi]`, collapsing to [lo] when the child is
  /// larger than the available room.
  static double _clamp(double value, double lo, double hi) =>
      hi < lo ? lo : value.clamp(lo, hi);

  Offset _place(Size child, AnchorSide side) {
    switch (side) {
      case AnchorSide.top:
      case AnchorSide.bottom:
        final dx =
            _crossStart(child.width, anchor.left, anchor.right) + alignOffset;
        final dy = side == AnchorSide.top
            ? anchor.top - sideOffset - child.height
            : anchor.bottom + sideOffset;
        return Offset(dx, dy);
      case AnchorSide.left:
      case AnchorSide.right:
        final dy =
            _crossStart(child.height, anchor.top, anchor.bottom) + alignOffset;
        final dx = side == AnchorSide.left
            ? anchor.left - sideOffset - child.width
            : anchor.right + sideOffset;
        return Offset(dx, dy);
    }
  }

  /// The cross-axis origin for [extent] between the anchor's [lead] and [trail]
  /// edges, resolved against [align].
  double _crossStart(double extent, double lead, double trail) =>
      switch (align) {
        AnchorAlign.start => lead,
        AnchorAlign.center => lead + (trail - lead) / 2 - extent / 2,
        AnchorAlign.end => trail - extent,
      };

  /// Keeps [side] while the child fits there, else takes the roomier side.
  AnchorSide _resolveSide(Rect bounds, Size child) {
    final extent = switch (side) {
      AnchorSide.top || AnchorSide.bottom => child.height,
      AnchorSide.left || AnchorSide.right => child.width,
    };
    final preferred = _room(bounds, side);
    final opposite = _opposite(side);
    return extent <= preferred || preferred >= _room(bounds, opposite)
        ? side
        : opposite;
  }

  @override
  bool shouldRelayout(AnchoredLayout old) =>
      old.anchor != anchor ||
      old.side != side ||
      old.align != align ||
      old.sideOffset != sideOffset ||
      old.alignOffset != alignOffset ||
      old.padding != padding;
}

/// The insets an overlay in the nearest [Overlay] keeps clear: the system
/// padding (status bar, notch, home indicator) and the keyboard.
///
/// Read from the [Overlay]'s own media query rather than the caller's, since a
/// trigger inside a safe area sees that padding already removed while the
/// overlay still spans the full screen. Registers [context] as a dependent, so
/// it rebuilds when the insets change.
EdgeInsets overlaySafeArea(BuildContext context) {
  final element = Overlay.of(
    context,
  ).context.getElementForInheritedWidgetOfExactType<MediaQuery>();
  if (element == null) return EdgeInsets.zero;
  context.dependOnInheritedElement(element);
  return switch (element.widget) {
    MediaQuery(:final data) => data.padding + data.viewInsets,
    _ => EdgeInsets.zero,
  };
}

/// Softens a shadow set to the 5% tint a floating overlay wears, a fainter drop
/// than a surface at the same elevation.
List<BoxShadow> overlaySoftShadow(List<BoxShadow> base) => <BoxShadow>[
  for (final shadow in base)
    shadow.copyWith(color: shadow.color.withValues(alpha: 0.05)),
];

/// The raised-edge highlight inside an overlay surface border: a top line in
/// light mode, a bottom line in dark mode, derived from the foreground role at
/// low alpha. Fill a surface's clipped bounds with it via [Positioned.fill].
class OverlayInnerRing extends StatelessWidget {
  /// Creates the inner highlight ring for [colors].
  const OverlayInnerRing({required this.colors, super.key});

  /// The active color roles, read for the foreground tint and brightness.
  final FossColors colors;

  @override
  Widget build(BuildContext context) {
    final dark = colors.isDark;
    final highlight = colors.foreground.withValues(alpha: dark ? 0.06 : 0.04);
    final edge = BorderSide(color: highlight);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: dark ? BorderSide.none : edge,
          bottom: dark ? edge : BorderSide.none,
        ),
      ),
    );
  }
}
