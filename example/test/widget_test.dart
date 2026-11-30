import 'package:apron_design_example/main.dart';
import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _launchApp(WidgetTester tester) async {
  await tester.pumpWidget(const ApronExampleApp());
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

    expect(find.byKey(const ValueKey('component_drawer')), findsOneWidget);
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

    expect(find.byKey(const ValueKey('component_drawer')), findsNothing);
    expect(find.text('欢迎使用'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('shows all ready components in the drawer in React order', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();

    final drawer = find.byKey(const ValueKey('component_drawer'));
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
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Link')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('component_drawer')), findsNothing);
    expect(find.text('次要链接'), findsOneWidget);
    expect(find.text('主色链接'), findsOneWidget);
    expect(find.text('常显下划线'), findsOneWidget);
    expect(find.text('禁用链接'), findsOneWidget);
    expect(find.text('悬停显示下划线'), findsNothing);
    await tester.tap(find.text('次要链接'));
    await tester.pumpAndSettle();
    expect(find.text('已点击「次要」链接'), findsOneWidget);
  });

  testWidgets('dark mode uses white headings and light gray descriptions', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('选择显示模式'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('深色模式'));
    await tester.pumpAndSettle();

    final heading = tester.widget<Text>(find.text('按钮 Button'));
    final description = tester.widget<Text>(
      find.text(_buttonDescription),
    );
    expect(heading.style?.color, Colors.white);
    expect(description.style?.color, const Color(0xFFD1D5DB));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('apron_design_theme_mode'), 'dark');

    await tester.pumpWidget(const SizedBox.shrink());
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Button')),
    );
    await tester.pumpAndSettle();
    expect(
        tester.widget<Text>(find.text('按钮 Button')).style?.color, Colors.white);
  });

  testWidgets('closes the component drawer when tapping outside', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('component_drawer')), findsOneWidget);

    await tester.tapAt(const Offset(390, 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('component_drawer')), findsNothing);
  });

  testWidgets('selecting Grid shows the 6-column layout examples', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Grid')),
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

  testWidgets(
      'selecting Badge renders all badge examples without layout errors', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Badge')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ApronBadge), findsNWidgets(9));
    expect(find.text('99+'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecting Space shows its spacing examples', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Space')),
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
      find.descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.text('Avatar')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '用于识别用户、成员或团队。支持文字、图标和图片内容，并提供多种尺寸、形状及头像组展示。',
      ),
      findsOneWidget,
    );
    expect(find.byType(ApronAvatar), findsNWidgets(12));
    expect(find.byType(ApronAvatarGroup), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('图片头像'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byType(ApronAvatar), findsNWidgets(14));
  });

  testWidgets('Tabs can select the fourth item without an index error', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    final tabsMenuItem = find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.text('Tabs'));
    await tester.scrollUntilVisible(
      tabsMenuItem,
      240,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(
      tabsMenuItem,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('热门'));
    await tester.pumpAndSettle();

    expect(find.text('大家都在看'), findsOneWidget);
    expect(find.textContaining('已切换到「热门」'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Timeline examples render custom colored nodes', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    final menuItem = find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.text('Timeline'));
    await tester.scrollUntilVisible(
      menuItem,
      240,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(menuItem);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('为移动端首页完成布局与视觉规范评审'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('自定义节点颜色'), findsOneWidget);
    expect(find.text('为移动端首页完成布局与视觉规范评审'), findsOneWidget);
    expect(find.byType(ApronTimeline), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form login example shows required field errors', (tester) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    final menuItem = find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.text('Form'));
    await tester.scrollUntilVisible(
      menuItem,
      240,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('component_drawer')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(menuItem);
    await tester.pumpAndSettle();

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱'), findsOneWidget);
    expect(find.text('请输入密码'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Modal entries are removed and Popconfirm demo is available', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    expect(find.text('对话框 Modal'), findsNothing);
    expect(find.text('响应式对话框 Responsive Modal'), findsNothing);
    final popconfirm = find.descendant(
      of: find.byKey(const ValueKey('component_drawer')),
      matching: find.text('Popconfirm'),
    );
    final drawerScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('component_drawer')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      popconfirm,
      220,
      scrollable: drawerScrollable,
    );
    await tester.ensureVisible(popconfirm);
    await tester.pumpAndSettle();
    await tester.tap(popconfirm);
    await tester.pumpAndSettle();
    expect(find.text('删除记录'), findsOneWidget);
    expect(find.text('提交确认'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Steps showcase renders all label layouts without crashing', (
    tester,
  ) async {
    await _launchApp(tester);
    await tester.tap(find.byKey(const ValueKey('component_menu_button')));
    await tester.pumpAndSettle();
    final drawer = find.byKey(const ValueKey('component_drawer'));
    final stepsEntry = find.descendant(
      of: drawer,
      matching: find.text('Steps'),
    );
    final drawerScrollable = find
        .descendant(
          of: drawer,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      stepsEntry,
      200,
      scrollable: drawerScrollable,
    );
    await tester.ensureVisible(stepsEntry);
    await tester.pumpAndSettle();
    await tester.tap(stepsEntry);
    await tester.pumpAndSettle();

    expect(find.byType(ApronSteps), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}

const _buttonDescription = '用于触发操作或提交任务。提供实心、描边、文字与链接等样式，并覆盖危险、禁用、加载和整行按钮场景。';
