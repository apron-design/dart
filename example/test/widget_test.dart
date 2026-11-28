import 'package:apron_design_example/main.dart';
import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _launchApp(WidgetTester tester) async {
  await tester.pumpWidget(const ApronExampleApp());
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows a startup loader followed by the welcome home page', (
    tester,
  ) async {
    await tester.pumpWidget(const ApronExampleApp());
    expect(find.text('3 秒后进入'), findsOneWidget);
    expect(find.byKey(const ValueKey('launch_brand_image')), findsOneWidget);

    expect(find.text('3 秒后进入'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 秒后进入'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1 秒后进入'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Apron Design'), findsNWidgets(2));
    expect(find.text('欢迎使用'), findsOneWidget);
    expect(find.text('Apron Design'), findsNWidgets(2));
    expect(find.text('For Flutter'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('can skip the startup countdown', (tester) async {
    await tester.pumpWidget(const ApronExampleApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('skip_startup')));
    await tester.pumpAndSettle();

    expect(find.text('欢迎使用'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('start button opens the drawer with the component list', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.text('开始使用'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    expect(find.text('欢迎使用'), findsOneWidget);
    expect(find.text('For Flutter'), findsOneWidget);
    expect(find.text('Primary'), findsNothing);
  });

  testWidgets('welcome entry in drawer shows the welcome page', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('welcome_menu_item')));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('欢迎使用'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('shows all ready components in the drawer in React order', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();

    final drawer = find.byType(Drawer);
    final button = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Button')))
        .dy;
    final link = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Link')))
        .dy;
    final divider = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Divider')))
        .dy;
    final grid = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Grid')))
        .dy;
    final space = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Space')))
        .dy;
    final avatar = tester
        .getTopLeft(find.descendant(of: drawer, matching: find.text('Avatar')))
        .dy;
    expect(button, lessThan(link));
    expect(link, lessThan(divider));
    expect(divider, lessThan(grid));
    expect(grid, lessThan(space));
    expect(space, lessThan(avatar));
  });

  testWidgets('selecting a component closes the drawer and shows its page', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Link')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('次要链接'), findsOneWidget);
  });

  testWidgets('closes the component drawer when tapping outside', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);

    await tester.tapAt(const Offset(390, 100));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('selecting Grid shows the 6-column layout examples', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Grid')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '基于 6 栅格组织页面内容。可通过列跨度、间距、偏移和响应式断点组合不同布局。',
      ),
      findsOneWidget,
    );
    expect(find.text('col-2'), findsNWidgets(3));
    await tester.scrollUntilVisible(
      find.text('offset-2'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('offset-2'), findsOneWidget);
  });

  testWidgets('selecting Space shows its spacing examples', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Space')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '统一控制一组元素之间的留白。支持水平或垂直排列、自定义尺寸、自动换行与交叉轴对齐。',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('水平自动换行'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('水平自动换行'), findsOneWidget);
  });

  testWidgets('selecting Avatar shows size, shape, and group examples', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Avatar')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '用于识别用户、成员或团队。支持文字、图标和图片内容，并提供多种尺寸、形状及头像组展示。',
      ),
      findsOneWidget,
    );
    expect(find.byType(ApronAvatar), findsNWidgets(14));
    expect(find.byType(ApronAvatarGroup), findsOneWidget);
  });
}
