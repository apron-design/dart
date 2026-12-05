import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('supports edge placement and prevents barrier dismissal',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronDrawer.show<void>(
                context: context,
                placement: ApronDrawerPlacement.right,
                width: 260,
                barrierDismissible: false,
                title: '右侧抽屉',
                child: const Center(child: Text('抽屉内容')),
              ),
              child: const Text('open drawer'),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('open drawer'));
    await tester.pumpAndSettle();
    expect(find.text('右侧抽屉'), findsOneWidget);
    expect(find.text('抽屉内容'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('右侧抽屉')).textAlign,
      TextAlign.left,
    );
    final panel = tester.widget<Material>(find.descendant(
      of: find.byKey(const ValueKey('apron_drawer_surface')),
      matching: find.byType(Material),
    ));
    expect(
      (panel.shape! as RoundedRectangleBorder).borderRadius,
      const BorderRadius.horizontal(left: Radius.circular(20)),
    );
    expect(
        tester
            .getTopLeft(find.byKey(const ValueKey('apron_drawer_surface')))
            .dx,
        closeTo(540, 2));

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('右侧抽屉'), findsOneWidget);
  });

  testWidgets('edge drawer content aligns with its header and has even insets',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronDrawer.show<void>(
                context: context,
                placement: ApronDrawerPlacement.left,
                title: '抽屉标题',
                width: 300,
                child: const SizedBox(
                  key: ValueKey('edge_drawer_content'),
                  height: 40,
                  width: double.infinity,
                ),
              ),
              child: const Text('Open'),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final title = tester.getRect(find.text('抽屉标题'));
    final content =
        tester.getRect(find.byKey(const ValueKey('edge_drawer_content')));
    final surface =
        tester.getRect(find.byKey(const ValueKey('apron_drawer_surface')));
    expect(content.left, closeTo(title.left, 1));
    expect(
        surface.right - content.right, closeTo(content.left - surface.left, 1));
  });

  testWidgets('top and bottom drawers inset content horizontally',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronDrawer.show<void>(
                context: context,
                placement: ApronDrawerPlacement.bottom,
                child: const SizedBox(
                  key: ValueKey('vertical_drawer_content'),
                  height: 40,
                  width: double.infinity,
                ),
              ),
              child: const Text('Open'),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final panel =
        tester.getRect(find.byKey(const ValueKey('apron_drawer_surface')));
    final content =
        tester.getRect(find.byKey(const ValueKey('vertical_drawer_content')));
    expect(content.left - panel.left, closeTo(12, 1));
    expect(panel.right - content.right, closeTo(12, 1));
  });

  testWidgets('vertical drawers separate content from the action header',
      (tester) async {
    late BuildContext context;
    var placement = ApronDrawerPlacement.top;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (builderContext) {
        context = builderContext;
        return Scaffold(
          body: TextButton(
            onPressed: () => ApronDrawer.show<void>(
              context: context,
              placement: placement,
              title: placement == ApronDrawerPlacement.top ? '顶部' : '底部',
              leadingButtonText: '取消',
              trailingButtonText: '完成',
              child: const SizedBox(
                key: ValueKey('vertical_action_content'),
                height: 48,
                child: Text('操作内容'),
              ),
            ),
            child: const Text('Open'),
          ),
        );
      }),
    ));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    var content =
        tester.getRect(find.byKey(const ValueKey('vertical_action_content')));
    var divider = tester.getRect(find.byType(Divider));
    var header = tester.getRect(find.text('顶部'));
    expect(content.bottom, lessThanOrEqualTo(divider.top));
    expect(divider.bottom, lessThanOrEqualTo(header.top));

    await tester.tapAt(const Offset(400, 400));
    await tester.pumpAndSettle();
    placement = ApronDrawerPlacement.bottom;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    content =
        tester.getRect(find.byKey(const ValueKey('vertical_action_content')));
    divider = tester.getRect(find.byType(Divider));
    header = tester.getRect(find.text('底部'));
    expect(header.bottom, lessThanOrEqualTo(divider.top));
    expect(divider.bottom, lessThanOrEqualTo(content.top));
  });

  testWidgets('keeps scroll position when keepScrollPlace is enabled',
      (tester) async {
    Future<void> openDrawer(BuildContext context) async {
      await ApronDrawer.show<void>(
        context: context,
        placement: ApronDrawerPlacement.left,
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

  testWidgets('bottom drawer avoids top safe-area gap and uses default cancel',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronDrawer.show<void>(
                context: context,
                placement: ApronDrawerPlacement.bottom,
                title: '底部抽屉',
                leadingButtonText: '取消',
                onLeadingPressed: (_) {},
                trailingButtonText: '完成',
                onTrailingPressed: (_) {},
                child: const Text('内容'),
              ),
              child: const Text('Open'),
            ),
          );
        },
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final safeArea = tester.widget<SafeArea>(find.descendant(
      of: find.byKey(const ValueKey('apron_drawer_surface')),
      matching: find.byType(SafeArea),
    ));
    expect(safeArea.top, isFalse);
    expect(safeArea.bottom, isTrue);
    final cancelButton = tester.widget<ApronButton>(find.ancestor(
      of: find.text('取消'),
      matching: find.byType(ApronButton),
    ));
    expect(cancelButton.variant, ApronButtonVariant.standard);
  });
}
