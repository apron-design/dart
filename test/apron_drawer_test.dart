import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keeps scroll position when keepScrollPlace is enabled',
      (tester) async {
    Future<void> openDrawer(BuildContext context) async {
      await ApronDrawer.show<void>(
        context: context,
        keepScrollPlace: true,
        child: ListView(
          primary: true,
          children: [
            for (var index = 0; index < 40; index++)
              SizedBox(
                height: 56,
                child: Text('Drawer item $index'),
              ),
          ],
        ),
      );
    }

    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (builderContext) {
            context = builderContext;
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => openDrawer(context),
                  child: const Text('Open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(200, 500), const Offset(200, 160));
    await tester.pumpAndSettle();
    expect(find.text('Drawer item 8'), findsOneWidget);

    await tester.tapAt(const Offset(350, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Drawer item 8'), findsOneWidget);
  });
}
