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

  testWidgets('Spin uses the React-style arc indicator and keeps rotating',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(body: ApronSpin(tip: '加载中')),
    ));

    final rotation = tester.widget<RotationTransition>(
      find.byType(RotationTransition).first,
    );
    expect(rotation.child, isA<CustomPaint>());
    expect(
      tester.getSize(find.byKey(const ValueKey('apron_spin_indicator'))),
      const Size(32, 32),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(rotation.turns.value, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skeleton shapes share one synchronized shimmer clock',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: Column(
          children: [
            ApronSkeleton(width: 44, height: 44, circle: true),
            SizedBox(height: 12),
            ApronSkeleton(width: 220, height: 16),
          ],
        ),
      ),
    ));

    final animations = tester
        .widgetList<AnimatedBuilder>(find.byWidgetPredicate(
          (widget) =>
              widget is AnimatedBuilder &&
              widget.animation is ValueNotifier<double>,
        ))
        .map((builder) => builder.animation)
        .toList();
    expect(animations, hasLength(2));
    expect(identical(animations[0], animations[1]), isTrue);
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

  testWidgets('ActionSheet can switch to the card theme', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Builder(
        builder: (builderContext) {
          context = builderContext;
          return Scaffold(
            body: TextButton(
              onPressed: () => ApronActionSheet.show<void>(
                context: context,
                theme: ApronActionSheetTheme.card,
                items: const [ApronActionSheetItem(title: '卡片菜单项')],
              ),
              child: const Text('打开卡片菜单'),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('打开卡片菜单'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('apron_action_sheet_card_group')),
        findsOneWidget);
    expect(find.text('卡片菜单项'), findsOneWidget);
    final cardRect = tester
        .getRect(find.byKey(const ValueKey('apron_action_sheet_card_group')));
    final cancelRect = tester
        .getRect(find.byKey(const ValueKey('apron_action_sheet_card_cancel')));
    expect(cardRect.left, greaterThan(0));
    expect(cardRect.right, lessThan(800));
    expect(cancelRect.bottom,
        closeTo(tester.getSize(find.byType(Scaffold)).height - 10, 1));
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

  testWidgets('Select updates the wheel highlight as the value scrolls',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronSelect<String>(
            value: 'a',
            hint: '选择城市',
            onChanged: (_) {},
            items: const [
              DropdownMenuItem(value: 'a', child: Text('城市甲')),
              DropdownMenuItem(value: 'b', child: Text('城市乙')),
              DropdownMenuItem(value: 'c', child: Text('城市丙')),
            ],
          ),
        ),
      ),
    ));

    await tester.tap(find.text('城市甲'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('城市甲').last, const Offset(0, -48));
    await tester.pumpAndSettle();

    final selectedOpacity = tester.widget<Opacity>(find
        .ancestor(
          of: find.text('城市乙').last,
          matching: find.byType(Opacity),
        )
        .first);
    final adjacentOpacity = tester.widget<Opacity>(find
        .ancestor(
          of: find.text('城市甲').last,
          matching: find.byType(Opacity),
        )
        .first);
    expect(selectedOpacity.opacity, 1);
    expect(adjacentOpacity.opacity, .62);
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

  testWidgets('Popconfirm arrow sits directly against the panel',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronPopconfirm(
            title: '确认操作',
            placement: ApronPopconfirmPlacement.bottom,
            child: ApronButton(onPressed: () {}, child: const Text('触发')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('触发'));
    await tester.pumpAndSettle();

    final arrow = tester.getRect(
      find.byKey(const ValueKey('apron_popconfirm_arrow')),
    );
    final trigger = tester.getRect(find.ancestor(
      of: find.text('触发'),
      matching: find.byType(ApronButton),
    ));
    expect(arrow.top, closeTo(trigger.bottom, 1));
  });
}
