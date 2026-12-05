import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('icon-only Dock centers icons and uses a capsule slider',
      (tester) async {
    var selectedIndex = 0;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: StatefulBuilder(
        builder: (context, setState) => Scaffold(
          body: Center(
            child: ApronDock(
              items: const [
                ApronDockItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home),
                    label: 'Home'),
                ApronDockItem(
                    icon: Icon(Icons.search), label: 'Search', badge: '3'),
                ApronDockItem(icon: Icon(Icons.person_outline), label: 'Me'),
              ],
              currentIndex: selectedIndex,
              fixedToBottom: false,
              showLabels: false,
              onChanged: (value) => setState(() => selectedIndex = value),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final dockCenter = tester.getCenter(find.byKey(
      const ValueKey('apron_dock_glass'),
    ));
    expect(tester.getCenter(find.byIcon(Icons.home)).dy, dockCenter.dy);
    expect(find.byType(BackdropFilter), findsOneWidget);
    final badgeCenter = tester.getCenter(
      find.byKey(const ValueKey('apron_dock_badge_Search')),
    );
    final searchIcon = tester.getRect(find.byIcon(Icons.search));
    expect(badgeCenter.dx, greaterThan(searchIcon.right));
    expect(badgeCenter.dy, lessThan(searchIcon.top));
    final pill = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('apron_dock_active_capsule')),
    );
    expect(
      (pill.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(999),
    );
    final firstX = tester
        .getCenter(
          find.byKey(const ValueKey('apron_dock_active_pill')),
        )
        .dx;

    await tester.tap(find.byKey(const ValueKey('apron_dock_item_Search')));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    expect(selectedIndex, 1);
    final nextX = tester
        .getCenter(
          find.byKey(const ValueKey('apron_dock_active_pill')),
        )
        .dx;
    expect(nextX, greaterThan(firstX));
  });
}
