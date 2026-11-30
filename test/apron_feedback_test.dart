import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Skeleton supports unconstrained width inside a row',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: Row(children: [
          ApronSkeleton(width: 48, height: 48, circle: true),
          SizedBox(width: 12),
          Expanded(child: ApronSkeleton(height: 14, lines: 3)),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alert closes when closable is enabled', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: ApronAlert(message: '可关闭提示', closable: true),
      ),
    ));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('可关闭提示'), findsNothing);
  });

  testWidgets('closable Alert keeps the same vertical padding as basic Alert',
      (tester) async {
    Future<double> measureHeight(bool closable) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [ApronDesignTheme.light]),
        home: Scaffold(
          body: ApronAlert(message: '一致高度', closable: closable),
        ),
      ));
      await tester.pumpAndSettle();
      return tester.getSize(find.byKey(const ValueKey('alert'))).height;
    }

    final basicHeight = await measureHeight(false);
    final closableHeight = await measureHeight(true);
    expect(closableHeight, basicHeight);
  });

  testWidgets('multiline Alert icon aligns with the first line',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: ApronAlert(
          message: '第一行提示文字\n第二行补充说明',
          type: ApronAlertType.info,
        ),
      ),
    ));
    final iconTop = tester.getTopLeft(find.byIcon(Icons.info)).dy;
    final textTop = tester.getTopLeft(find.text('第一行提示文字\n第二行补充说明')).dy;
    expect(iconTop, closeTo(textTop, 1));
  });

  testWidgets('PullDownRefresh invokes its callback on pull', (tester) async {
    var refreshed = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronPullDownRefresh(
          onRefresh: () async => refreshed = true,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 400, child: Text('可刷新内容'))],
          ),
        ),
      ),
    ));

    await tester.drag(find.text('可刷新内容'), const Offset(0, 360));
    await tester.pumpAndSettle();
    expect(refreshed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ActionSheet groups cancel and runs selected action',
      (tester) async {
    late BuildContext context;
    var selected = false;
    var canceled = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronActionSheet.show<void>(
                context: context,
                items: [
                  ApronActionSheetItem(
                    title: '菜单操作',
                    icon: Icons.copy_outlined,
                    onPressed: () => selected = true,
                  ),
                  const ApronActionSheetItem(
                    title: '打开链接',
                    type: ApronActionSheetItemType.link,
                  ),
                ],
                onCancel: () => canceled = true,
              ),
              child: const Text('打开'),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('菜单操作'), findsOneWidget);
    expect(find.text('打开链接'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(tester.getSize(find.byType(Divider)).width, closeTo(800, 1));
    final menuIcon = tester.getRect(find.byIcon(Icons.copy_outlined));
    final menuTitle = tester.getRect(find.text('菜单操作'));
    expect(menuTitle.left - menuIcon.right, closeTo(8, 1));
    expect((menuIcon.left + menuTitle.right) / 2, closeTo(400, 1));
    final menuTapTarget = tester.getRect(find
        .ancestor(
          of: find.text('菜单操作'),
          matching: find.byType(InkWell),
        )
        .first);
    expect(menuTapTarget.left, closeTo(0, 1));
    expect(menuTapTarget.right, closeTo(800, 1));
    expect(tester.getTopLeft(find.text('取消')).dy,
        greaterThan(tester.getBottomRight(find.text('打开链接')).dy));

    await tester.tap(find.text('菜单操作'));
    await tester.pumpAndSettle();
    expect(selected, isTrue);
    expect(find.text('取消'), findsNothing);

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(canceled, isTrue);
  });

  testWidgets('Popconfirm shows custom labels and calls the selected action',
      (tester) async {
    var confirmed = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronPopconfirm(
          title: '确认提交？',
          placement: ApronPopconfirmPlacement.bottom,
          confirmText: '提交',
          cancelText: '再想想',
          onConfirm: () => confirmed = true,
          child: ApronButton(onPressed: () {}, child: const Text('提交操作')),
        ),
      ),
    ));
    await tester.tap(find.text('提交操作'));
    await tester.pumpAndSettle();
    expect(find.text('提交'), findsOneWidget);
    await tester.tap(find.text('提交'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });

  testWidgets('Select opens a wheel drawer and confirms its selection',
      (tester) async {
    String? selected;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronSelect<String>(
            value: null,
            hint: '选择城市',
            onChanged: (value) => selected = value,
            items: const [
              DropdownMenuItem(value: 'a', child: Text('城市甲')),
              DropdownMenuItem(value: 'b', child: Text('城市乙')),
            ],
          ),
        ),
      ),
    ));
    await tester.tap(find.text('选择城市'));
    await tester.pumpAndSettle();
    expect(find.text('确定'), findsOneWidget);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(selected, 'a');
  });

  testWidgets('Popconfirm stays within viewport near a screen edge',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topRight,
          child: ApronPopconfirm(
            title: '边缘确认',
            content: '确认区域应完整留在屏幕内。',
            child: ApronButton(
              onPressed: () {},
              child: const Text('触发按钮'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('触发按钮'));
    await tester.pumpAndSettle();
    expect(find.text('边缘确认'), findsOneWidget);
    final panel = tester.getRect(find.text('边缘确认'));
    expect(panel.left, greaterThanOrEqualTo(0));
    expect(panel.right, lessThanOrEqualTo(800));
    expect(panel.top, greaterThanOrEqualTo(0));
    expect(panel.bottom, lessThanOrEqualTo(600));
    expect(tester.takeException(), isNull);
  });
}
