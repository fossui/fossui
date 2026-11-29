import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fossui/src/foundation/anchored_overlay.dart';

void main() {
  // A 40x20 trigger centered in an 800x600 viewport, with room on every side.
  const anchor = Rect.fromLTWH(380, 290, 40, 20);
  const viewport = Size(800, 600);
  const child = Size(100, 50);
  const margin = kAnchorViewportMargin;

  Offset position(
    AnchorSide side, {
    AnchorAlign align = AnchorAlign.center,
    double sideOffset = kAnchorSideOffset,
    double alignOffset = 0,
    Rect rect = anchor,
    Size size = viewport,
  }) => AnchoredLayout(
    anchor: rect,
    side: side,
    align: align,
    sideOffset: sideOffset,
    alignOffset: alignOffset,
  ).getPositionForChild(size, child);

  group('AnchoredLayout main axis', () {
    test('bottom sits below the anchor by the side offset', () {
      expect(position(AnchorSide.bottom).dy, anchor.bottom + kAnchorSideOffset);
    });

    test('top sits above the anchor by the side offset', () {
      expect(
        position(AnchorSide.top).dy,
        anchor.top - kAnchorSideOffset - child.height,
      );
    });

    test('right sits past the trailing edge by the side offset', () {
      expect(position(AnchorSide.right).dx, anchor.right + kAnchorSideOffset);
    });

    test('left sits before the leading edge by the side offset', () {
      expect(
        position(AnchorSide.left).dx,
        anchor.left - kAnchorSideOffset - child.width,
      );
    });

    test('a custom side offset widens the gap', () {
      expect(
        position(AnchorSide.bottom, sideOffset: 12).dy,
        anchor.bottom + 12,
      );
    });
  });

  group('AnchoredLayout cross axis align', () {
    test('center aligns the child midpoint to the anchor midpoint', () {
      expect(
        position(AnchorSide.bottom).dx,
        anchor.center.dx - child.width / 2,
      );
    });

    test('start aligns to the leading edge', () {
      expect(
        position(AnchorSide.bottom, align: AnchorAlign.start).dx,
        anchor.left,
      );
    });

    test('end aligns to the trailing edge', () {
      expect(
        position(AnchorSide.bottom, align: AnchorAlign.end).dx,
        anchor.right - child.width,
      );
    });

    test('align offset shifts along the cross axis', () {
      final base = position(AnchorSide.bottom, align: AnchorAlign.start).dx;
      expect(
        position(
          AnchorSide.bottom,
          align: AnchorAlign.start,
          alignOffset: 6,
        ).dx,
        base + 6,
      );
    });

    test('vertical sides align on the y axis', () {
      expect(
        position(AnchorSide.right, align: AnchorAlign.start).dy,
        anchor.top,
      );
      expect(
        position(AnchorSide.right, align: AnchorAlign.end).dy,
        anchor.bottom - child.height,
      );
    });
  });

  group('AnchoredLayout flip', () {
    test('bottom flips to top with no room below', () {
      // Trigger flush to the viewport bottom: below cannot fit, above can.
      const low = Rect.fromLTWH(380, 580, 40, 20);
      expect(
        position(AnchorSide.bottom, rect: low).dy,
        low.top - kAnchorSideOffset - child.height,
      );
    });

    test('right flips to left with no room on the right', () {
      const far = Rect.fromLTWH(740, 290, 40, 20);
      expect(
        position(AnchorSide.right, rect: far).dx,
        far.left - kAnchorSideOffset - child.width,
      );
    });

    test('a tie in room holds the preferred side', () {
      // 278 above and below the centered trigger; the child fills either.
      const tall = Size(100, 278);
      final bottom = AnchoredLayout(anchor: anchor, side: AnchorSide.bottom);
      expect(
        bottom.getPositionForChild(viewport, tall).dy,
        anchor.bottom + kAnchorSideOffset,
      );
      final top = AnchoredLayout(anchor: anchor, side: AnchorSide.top);
      expect(top.getPositionForChild(viewport, tall).dy, margin);
    });

    test('a child too big for the preferred side takes the roomier one', () {
      // 188 above, 368 below: a 300 tall child opens below the trigger
      // instead of holding the top and clamping over it.
      const high = Rect.fromLTWH(380, 200, 40, 20);
      final top = AnchoredLayout(anchor: high, side: AnchorSide.top);
      expect(
        top.getPositionForChild(viewport, const Size(100, 300)).dy,
        high.bottom + kAnchorSideOffset,
      );
    });

    test('the main axis is capped to the roomier side', () {
      const high = Rect.fromLTWH(380, 200, 40, 20);
      final loose = BoxConstraints.loose(viewport);
      // Below the trigger: 600 - 8 - 220 - 4.
      const below = 368.0;
      for (final side in [AnchorSide.top, AnchorSide.bottom]) {
        final constraints = AnchoredLayout(
          anchor: high,
          side: side,
        ).getConstraintsForChild(loose);
        expect(constraints.maxHeight, below);
        expect(constraints.maxWidth, viewport.width - margin * 2);
      }
    });

    test('a capped child never covers the trigger', () {
      const high = Rect.fromLTWH(380, 200, 40, 20);
      final delegate = AnchoredLayout(anchor: high, side: AnchorSide.top);
      final capped = Size(
        100,
        delegate
            .getConstraintsForChild(BoxConstraints.loose(viewport))
            .maxHeight,
      );
      final top = delegate.getPositionForChild(viewport, capped).dy;
      expect(top, greaterThanOrEqualTo(high.bottom));
      expect(top + capped.height, lessThanOrEqualTo(viewport.height - margin));
    });

    test('an anchor that leaves no room is overlapped, not shrunk to', () {
      // A trigger filling the screen height: no room above or below.
      const full = Rect.fromLTWH(380, 16, 40, 568);
      final constraints = AnchoredLayout(
        anchor: full,
        side: AnchorSide.bottom,
      ).getConstraintsForChild(BoxConstraints.loose(viewport));
      expect(constraints.maxHeight, viewport.height - margin * 2);
    });

    test('a horizontal side caps the width to the roomier side', () {
      const far = Rect.fromLTWH(600, 290, 40, 20);
      final constraints = AnchoredLayout(
        anchor: far,
        side: AnchorSide.right,
      ).getConstraintsForChild(BoxConstraints.loose(viewport));
      // Left of the trigger: 600 - 4 - 8.
      expect(constraints.maxWidth, 588);
      expect(constraints.maxHeight, viewport.height - margin * 2);
    });
  });

  group('AnchoredLayout safe area', () {
    const padding = EdgeInsets.only(top: 44, bottom: 34);

    AnchoredLayout inset(Rect rect, AnchorSide side) =>
        AnchoredLayout(anchor: rect, side: side, padding: padding);

    test('flips off the top inset', () {
      // Room above clears the viewport margin but not the status bar.
      const near = Rect.fromLTWH(380, 80, 40, 20);
      expect(
        inset(near, AnchorSide.top).getPositionForChild(viewport, child).dy,
        near.bottom + kAnchorSideOffset,
      );
    });

    test('flips off the bottom inset', () {
      const low = Rect.fromLTWH(380, 500, 40, 20);
      expect(
        inset(low, AnchorSide.bottom).getPositionForChild(viewport, child).dy,
        low.top - kAnchorSideOffset - child.height,
      );
    });

    test('clamps inside the insets', () {
      // A start-aligned child on a trigger tucked under the status bar.
      const top = Rect.fromLTWH(380, 0, 40, 20);
      final dy = inset(
        top,
        AnchorSide.bottom,
      ).getPositionForChild(viewport, const Size(100, 700)).dy;
      expect(dy, greaterThanOrEqualTo(padding.top + margin));
    });

    test('the cap leaves the insets out', () {
      final constraints = inset(
        anchor,
        AnchorSide.bottom,
      ).getConstraintsForChild(BoxConstraints.loose(viewport));
      // Below the centered trigger: 600 - 34 - 8 - 310 - 4.
      expect(constraints.maxHeight, 244);
    });

    testWidgets('overlaySafeArea reads the overlay padding and keyboard', (
      tester,
    ) async {
      late EdgeInsets read;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: viewport,
            padding: EdgeInsets.only(top: 44),
            viewInsets: EdgeInsets.only(bottom: 300),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  // A safe area under the overlay hides the padding from the
                  // caller; the helper still sees the overlay's.
                  builder: (entry) => MediaQuery.removePadding(
                    context: entry,
                    removeTop: true,
                    child: Builder(
                      builder: (context) {
                        read = overlaySafeArea(context);
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(read, const EdgeInsets.only(top: 44, bottom: 300));
    });
  });

  group('AnchoredLayout clamp', () {
    test('keeps the child off the viewport edge', () {
      // An end-aligned child on a near-edge trigger clamps to the margin.
      const edge = Rect.fromLTWH(0, 290, 40, 20);
      final dx = position(
        AnchorSide.bottom,
        align: AnchorAlign.end,
        rect: edge,
      ).dx;
      expect(dx, greaterThanOrEqualTo(margin));
    });

    test('constraints subtract the horizontal margin', () {
      final constraints = AnchoredLayout(
        anchor: anchor,
        side: AnchorSide.bottom,
      ).getConstraintsForChild(BoxConstraints.tight(viewport));
      expect(constraints.maxWidth, viewport.width - margin * 2);
    });

    test('constraints subtract the vertical margin', () {
      // On a horizontal side a tall child is bounded to the viewport height
      // so it shrinks to fit rather than overflowing off-screen.
      final constraints = AnchoredLayout(
        anchor: anchor,
        side: AnchorSide.right,
      ).getConstraintsForChild(BoxConstraints.tight(viewport));
      expect(constraints.maxHeight, viewport.height - margin * 2);
    });
  });

  group('shouldRelayout', () {
    test('true when any field differs', () {
      final base = AnchoredLayout(anchor: anchor, side: AnchorSide.bottom);
      expect(
        base.shouldRelayout(
          AnchoredLayout(anchor: anchor, side: AnchorSide.top),
        ),
        isTrue,
      );
      expect(
        base.shouldRelayout(
          AnchoredLayout(
            anchor: anchor,
            side: AnchorSide.bottom,
            padding: const EdgeInsets.only(top: 1),
          ),
        ),
        isTrue,
      );
      expect(
        base.shouldRelayout(
          AnchoredLayout(anchor: anchor, side: AnchorSide.bottom),
        ),
        isFalse,
      );
    });
  });
}
