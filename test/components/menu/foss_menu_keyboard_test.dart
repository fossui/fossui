import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fossui/fossui.dart';

import 'host.dart';

/// The fill behind the highlighted row, read off the row's decoration, so the
/// tests assert what the user sees rather than a private index.
Color? _fillOf(WidgetTester tester, String label) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
        .first,
  );
  return (box.decoration as ShapeDecoration).color;
}

bool _highlighted(WidgetTester tester, String label) =>
    _fillOf(tester, label) != null;

void main() {
  const highlight = FossThemeData.light;

  group('FossMenu keyboard', () {
    Future<void> open(
      WidgetTester tester, {
      List<FossMenuItem>? items,
      void Function(String label)? onSelected,
    }) async {
      await tester.pumpWidget(
        host(
          FossMenu(
            items:
                items ??
                [
                  FossMenuItem(
                    label: 'First',
                    onSelected: () => onSelected?.call('First'),
                  ),
                  FossMenuItem(
                    label: 'Second',
                    onSelected: () => onSelected?.call('Second'),
                  ),
                  FossMenuItem(
                    label: 'Third',
                    onSelected: () => onSelected?.call('Third'),
                  ),
                ],
            child: menuTrigger,
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    testWidgets('the panel opens with no row highlighted', (tester) async {
      await open(tester);

      expect(_highlighted(tester, 'First'), isFalse);
      expect(_highlighted(tester, 'Second'), isFalse);
    });

    testWidgets('ArrowDown lands on the first row, then walks down', (
      tester,
    ) async {
      await open(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_fillOf(tester, 'First'), highlight.colors.accent);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'First'), isFalse);
      expect(_highlighted(tester, 'Second'), isTrue);
    });

    testWidgets('ArrowUp lands on the last row from nothing', (tester) async {
      await open(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();

      expect(_highlighted(tester, 'Third'), isTrue);
    });

    testWidgets('the walk wraps at both ends', (tester) async {
      await open(tester);

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pump();
      expect(_highlighted(tester, 'Third'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'First'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_highlighted(tester, 'Third'), isTrue);
    });

    testWidgets('the walk skips disabled rows and keeps inert ones', (
      tester,
    ) async {
      await open(
        tester,
        items: const [
          FossMenuItem(label: 'First'),
          FossMenuItem(label: 'Blocked', enabled: false),
          FossMenuItem(label: 'Third'),
        ],
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'First'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'Blocked'), isFalse);
      expect(_highlighted(tester, 'Third'), isTrue);
    });

    testWidgets('the walk skips separators and headings', (tester) async {
      await open(
        tester,
        items: const [
          FossMenuItem.label('Actions'),
          FossMenuItem(label: 'First'),
          FossMenuItem.separator(),
          FossMenuItem(label: 'Third'),
        ],
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'First'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester, 'Third'), isTrue);
    });

    testWidgets('Enter selects the highlighted row', (tester) async {
      final picked = <String>[];
      await open(tester, onSelected: picked.add);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked, ['Second']);
      expect(find.text('Second'), findsNothing);
    });

    testWidgets('Space selects the highlighted row', (tester) async {
      final picked = <String>[];
      await open(tester, onSelected: picked.add);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(picked, ['First']);
    });

    testWidgets('Enter with nothing highlighted selects nothing', (
      tester,
    ) async {
      final picked = <String>[];
      await open(tester, onSelected: picked.add);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked, isEmpty);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('Escape closes the panel', (tester) async {
      await open(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('First'), findsNothing);
    });

    testWidgets('a hover moves the highlight', (tester) async {
      await open(tester);

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.text('Second'))),
      );
      await tester.pump();

      expect(_highlighted(tester, 'Second'), isTrue);
      expect(_highlighted(tester, 'First'), isFalse);
    });

    testWidgets('a hover does not highlight a disabled row', (tester) async {
      await open(
        tester,
        items: const [
          FossMenuItem(label: 'First'),
          FossMenuItem(label: 'Blocked', enabled: false),
        ],
      );

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.text('Blocked'))),
      );
      await tester.pump();

      expect(_highlighted(tester, 'Blocked'), isFalse);
    });

    testWidgets('a key over a list with nothing selectable does nothing', (
      tester,
    ) async {
      await open(
        tester,
        items: const [
          FossMenuItem.label('Actions'),
          FossMenuItem.separator(),
        ],
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('Actions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the walk scrolls the highlight into view', (tester) async {
      await open(
        tester,
        items: [
          for (var i = 0; i < 40; i++)
            FossMenuItem(label: 'Row $i', onSelected: () {}),
        ],
      );
      final viewport = tester.getRect(find.byType(SingleChildScrollView));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();

      expect(_highlighted(tester, 'Row 39'), isTrue);
      final last = tester.getRect(find.text('Row 39'));
      expect(last.top, greaterThanOrEqualTo(viewport.top));
      expect(last.bottom, lessThanOrEqualTo(viewport.bottom));

      // Wrapping back to the top scrolls the other way.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(_highlighted(tester, 'Row 0'), isTrue);
      final first = tester.getRect(find.text('Row 0'));
      expect(first.top, greaterThanOrEqualTo(viewport.top));
      expect(first.bottom, lessThanOrEqualTo(viewport.bottom));
    });
  });

  group('FossMenu trigger keyboard', () {
    final items = [FossMenuItem(label: 'New file', onSelected: () {})];

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on a focused bare trigger opens the panel', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(FossMenu(items: items, child: menuTrigger)),
        );
        Focus.of(tester.element(find.text('Open'))).requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.text('New file'), findsOneWidget);
      });
    }

    testWidgets('a focused button trigger opens once, not twice', (
      tester,
    ) async {
      final controller = FossMenuController();

      await tester.pumpWidget(
        rebuildableHost(
          FossMenu(
            items: items,
            controller: controller,
            child: FossButton(
              onPressed: controller.toggle,
              child: const Text('Open'),
            ),
          ),
        ),
      );
      // The nearest focus node above the label is the button's own.
      Focus.of(tester.element(find.text('Open'))).requestFocus();
      await tester.pump();

      // The button activates on Enter and toggles once; the trigger must not
      // toggle a second time and close what the button just opened.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(find.text('New file'), findsOneWidget);
    });

    testWidgets('a button trigger is one Tab stop and takes focus back', (
      tester,
    ) async {
      final controller = FossMenuController();
      await tester.pumpWidget(
        rebuildableHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FossButton(onPressed: () {}, child: const Text('Before')),
              FossMenu(
                items: items,
                controller: controller,
                child: FossButton(
                  onPressed: controller.toggle,
                  child: const Text('Open'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      final button = Focus.of(tester.element(find.text('Open')));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(button.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(button.hasPrimaryFocus, isTrue);
    });

    testWidgets('a bare trigger is one Tab stop that opens on Enter', (
      tester,
    ) async {
      await tester.pumpWidget(
        rebuildableHost(FossMenu(items: items, child: menuTrigger)),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final trigger = Focus.of(tester.element(find.text('Open')));
      expect(trigger.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('New file'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(trigger.hasPrimaryFocus, isTrue);
    });
  });
}
