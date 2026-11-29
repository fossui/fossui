import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fossui/fossui.dart';
import 'package:fossui/src/foundation/anchored_overlay.dart';

import 'host.dart';

/// Every side and align the public API offers, each resolved through the
/// directional-to-physical mapping and its right-to-left mirror. The panel
/// rectangle is read off the inner ring, which fills the surface.
void main() {
  final items = [FossMenuItem(label: 'New file', onSelected: () {})];

  Future<Rect> open(
    WidgetTester tester, {
    FossMenuSide side = FossMenuSide.bottom,
    FossMenuAlign align = FossMenuAlign.start,
    TextDirection direction = TextDirection.ltr,
    Alignment alignment = Alignment.center,
  }) async {
    await tester.pumpWidget(
      host(
        FossMenu(
          items: items,
          side: side,
          align: align,
          child: menuTrigger,
        ),
        direction: direction,
        alignment: alignment,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return tester.getRect(find.byType(OverlayInnerRing));
  }

  group('FossMenu placement', () {
    testWidgets('the top side opens above the trigger', (tester) async {
      final panel = await open(tester, side: FossMenuSide.top);
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.bottom, lessThanOrEqualTo(trigger.top));
    });

    testWidgets('the left side opens before the trigger', (tester) async {
      final panel = await open(tester, side: FossMenuSide.left);
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.right, lessThanOrEqualTo(trigger.left));
    });

    testWidgets('the right side opens after the trigger', (tester) async {
      final panel = await open(tester, side: FossMenuSide.right);
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.left, greaterThanOrEqualTo(trigger.right));
    });

    testWidgets('the left side mirrors to the right under RTL', (tester) async {
      final panel = await open(
        tester,
        side: FossMenuSide.left,
        direction: TextDirection.rtl,
      );
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.left, greaterThanOrEqualTo(trigger.right));
    });

    testWidgets('the right side mirrors to the left under RTL', (
      tester,
    ) async {
      final panel = await open(
        tester,
        side: FossMenuSide.right,
        direction: TextDirection.rtl,
      );
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.right, lessThanOrEqualTo(trigger.left));
    });

    testWidgets('the center align centers the panel on the trigger', (
      tester,
    ) async {
      final panel = await open(tester, align: FossMenuAlign.center);
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.center.dx, closeTo(trigger.center.dx, 0.5));
    });

    testWidgets('the end align hangs the panel off the trigger end', (
      tester,
    ) async {
      final panel = await open(tester, align: FossMenuAlign.end);
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.right, closeTo(trigger.right, 0.5));
    });

    testWidgets('the end align mirrors to the start edge under RTL', (
      tester,
    ) async {
      final panel = await open(
        tester,
        align: FossMenuAlign.end,
        direction: TextDirection.rtl,
      );
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.left, closeTo(trigger.left, 0.5));
    });

    testWidgets('the center align is unmirrored under RTL', (tester) async {
      final panel = await open(
        tester,
        align: FossMenuAlign.center,
        direction: TextDirection.rtl,
      );
      final trigger = tester.getRect(find.text('Open'));

      expect(panel.center.dx, closeTo(trigger.center.dx, 0.5));
    });
  });

  group('FossMenu dismissal', () {
    testWidgets('reduced motion closes the panel on the same frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          FossMenu(items: items, child: menuTrigger),
          reduceMotion: true,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(find.text('New file'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(find.text('New file'), findsNothing);
    });

    // The barrier covers the page while the panel is open, so a touch drag
    // never reaches the list underneath. What this guards is a scroll the app
    // drives itself, or one already in flight when the panel opened.
    testWidgets('a scroll under the open panel closes it', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        host(
          ListView(
            controller: controller,
            children: [
              const SizedBox(height: 40),
              FossMenu(items: items, child: menuTrigger),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsOneWidget);

      controller.jumpTo(80);
      await tester.pumpAndSettle();

      expect(find.text('New file'), findsNothing);
    });

    testWidgets('a closed menu leaves no scroll listener behind', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        host(
          ListView(
            controller: controller,
            children: [
              FossMenu(items: items, child: menuTrigger),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // The listener comes off on close, so a later scroll is inert rather
      // than a second close against a panel that is already gone.
      controller.jumpTo(80);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('a scroll during a build closes the panel after the frame', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final jump = ValueNotifier<bool>(false);
      addTearDown(jump.dispose);

      await tester.pumpWidget(
        host(
          SizedBox(
            height: 400,
            child: Column(
              children: [
                // Moves the page from inside a build, which is where a
                // listener must not rebuild anything.
                ValueListenableBuilder<bool>(
                  valueListenable: jump,
                  builder: (_, value, _) {
                    if (value) controller.jumpTo(80);
                    return const SizedBox.shrink();
                  },
                ),
                Expanded(
                  child: ListView(
                    controller: controller,
                    children: [
                      FossMenu(items: items, child: menuTrigger),
                      const SizedBox(height: 2000),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      jump.value = true;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('New file'), findsNothing);
    });

    testWidgets('a resize moves the open panel with its trigger', (
      tester,
    ) async {
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        host(
          FossMenu(items: items, child: menuTrigger),
          alignment: Alignment.center,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // A rotation: the centered trigger lands somewhere else.
      tester.view.physicalSize =
          const Size(600, 800) * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();

      final trigger = tester.getRect(find.text('Open'));
      final panel = tester.getRect(find.byType(OverlayInnerRing));
      expect(panel.left, moreOrLessEquals(trigger.left));
      expect(panel.top, moreOrLessEquals(trigger.bottom + kAnchorSideOffset));
    });

    testWidgets('a flipped panel grows from the edge nearest the trigger', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          FossMenu(items: items, child: menuTrigger),
          alignment: Alignment.bottomLeft,
        ),
      );
      final trigger = tester.getRect(find.text('Open'));

      await tester.tap(find.text('Open'));
      await tester.pump();
      final opening = tester.getRect(find.byType(OverlayInnerRing));
      await tester.pumpAndSettle();
      final open = tester.getRect(find.byType(OverlayInnerRing));

      // Still scaled down on the first frame, yet the edge that faces the
      // trigger already sits where it settles.
      expect(opening.height, lessThan(open.height));
      expect(open.bottom, lessThanOrEqualTo(trigger.top));
      expect(opening.bottom, moreOrLessEquals(open.bottom, epsilon: 0.5));
    });

    testWidgets('the panel keeps out of the status bar', (tester) async {
      // The trigger sits inside a safe area, which hides the padding from it;
      // the panel still has to clear the status bar of the full-screen overlay.
      const padding = EdgeInsets.only(top: 44);
      await tester.pumpWidget(
        FossTheme(
          data: FossThemeData.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(800, 600),
                padding: padding,
              ),
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) => SafeArea(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: FossMenu(
                            items: items,
                            side: FossMenuSide.top,
                            child: menuTrigger,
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
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final trigger = tester.getRect(find.text('Open'));
      final panel = tester.getRect(find.byType(OverlayInnerRing));
      // Above, the panel would fit the margin but land under the status bar.
      expect(
        trigger.top - kAnchorSideOffset - kAnchorViewportMargin,
        greaterThan(panel.height),
      );
      expect(panel.top, greaterThanOrEqualTo(padding.top));
      expect(panel.top, moreOrLessEquals(trigger.bottom + kAnchorSideOffset));
    });

    testWidgets('a panel too tall for either side never covers the trigger', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          FossMenu(
            items: [
              for (var i = 0; i < 40; i++)
                FossMenuItem(label: 'Row $i', onSelected: () {}),
            ],
            child: menuTrigger,
          ),
          alignment: Alignment.center,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final trigger = tester.getRect(find.text('Open'));
      final panel = tester.getRect(find.byType(OverlayInnerRing));
      expect(panel.overlaps(trigger), isFalse);
      expect(panel.top, moreOrLessEquals(trigger.bottom + kAnchorSideOffset));
      expect(panel.bottom, lessThanOrEqualTo(600 - kAnchorViewportMargin));
    });

    testWidgets('a shorter list drops a highlight past its end', (
      tester,
    ) async {
      final long = [
        for (var i = 0; i < 3; i++)
          FossMenuItem(label: 'Row $i', onSelected: () {}),
      ];
      final short = [long.first];

      Widget build(List<FossMenuItem> rows) => rebuildableHost(
        FossMenu(items: rows, child: menuTrigger),
      );

      await tester.pumpWidget(build(long));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();

      await tester.pumpWidget(build(short));
      await tester.pumpAndSettle();

      expect(find.text('Row 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('FossMenuController', () {
    testWidgets('a trigger that eats the tap still opens through toggle', (
      tester,
    ) async {
      final controller = FossMenuController();

      var taps = 0;

      await tester.pumpWidget(
        host(
          FossMenu(
            items: items,
            controller: controller,
            child: _Trigger(onTap: () => taps++),
          ),
        ),
      );

      // The trigger consumes the gesture, so the menu's own detector never
      // sees it and nothing opens. That is the case the controller exists for.
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(find.text('New file'), findsNothing);
      expect(controller.isOpen, isFalse);

      controller.toggle();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsOneWidget);
      expect(controller.isOpen, isTrue);

      controller.toggle();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsNothing);
    });

    testWidgets('open and close are idempotent', (tester) async {
      final controller = FossMenuController();

      await tester.pumpWidget(
        host(
          FossMenu(items: items, controller: controller, child: menuTrigger),
        ),
      );

      controller.close();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);

      controller
        ..open()
        ..open();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsOneWidget);

      controller.close();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsNothing);
    });

    testWidgets('a detached controller is inert', (tester) async {
      final controller = FossMenuController();

      await tester.pumpWidget(
        rebuildableHost(
          FossMenu(items: items, controller: controller, child: menuTrigger),
        ),
      );
      await tester.pumpWidget(
        rebuildableHost(FossMenu(items: items, child: menuTrigger)),
      );
      await tester.pumpAndSettle();

      controller.open();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.text('New file'), findsNothing);
    });

    testWidgets('swapping controllers moves the handle', (tester) async {
      final first = FossMenuController();
      final second = FossMenuController();

      Widget build(FossMenuController controller) => rebuildableHost(
        FossMenu(items: items, controller: controller, child: menuTrigger),
      );

      await tester.pumpWidget(build(first));
      await tester.pumpWidget(build(second));
      await tester.pumpAndSettle();

      first.open();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsNothing);

      second.open();
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsOneWidget);
    });
  });
}

/// A trigger that handles its own tap, the shape a `FossButton` with an
/// `onPressed` takes: the gesture never reaches the menu.
class _Trigger extends StatelessWidget {
  const _Trigger({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: const Text('Open'),
  );
}
