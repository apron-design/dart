import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ApronInput uses a capsule border and places its label above',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: Center(
          child: ApronInput(
            label: '邮箱',
            required: true,
            hintText: '请输入邮箱',
          ),
        ),
      ),
    ));

    expect(find.text('邮箱 *'), findsOneWidget);
    final input = tester.widget<InputDecorator>(find.byType(InputDecorator));
    final border = input.decoration.border! as OutlineInputBorder;
    expect(border.borderRadius, BorderRadius.circular(20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ApronInput shows its helper and validation message',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: Center(
          child: ApronInput(
            label: '邮箱',
            hintText: 'name@example.com',
            helperText: '用于账户通知',
            errorText: '请输入有效的邮箱地址',
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('请输入有效的邮箱地址'), findsOneWidget);
    expect(find.text('用于账户通知'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping outside Input removes its focus', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Column(
          children: [
            const ApronInput(label: '账号', hintText: '请输入账号'),
            TextButton(onPressed: () {}, child: const Text('页面空白处')),
          ],
        ),
      ),
    ));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    final focusNode =
        tester.widget<EditableText>(find.byType(EditableText)).focusNode;
    expect(focusNode.hasFocus, isTrue);
    await tester.tap(find.text('页面空白处'));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);
  });
}
