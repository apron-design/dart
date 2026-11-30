import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Cell rows use the requested height and right-align trailing data',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: ApronCellGroup(children: [
          ApronCellItem(
            title: '显示设置',
            description: '控制页面显示效果',
            icon: Icon(Icons.settings),
            content: Text('自动'),
          ),
        ]),
      ),
    ));
    expect(tester.getSize(find.byType(ApronCellItem)).height, 56);
    final row = tester.getRect(find.byType(ApronCellItem));
    final trailing = tester.getRect(find.text('自动'));
    expect(trailing.right, lessThanOrEqualTo(row.right - 15));
    expect(tester.takeException(), isNull);
  });
}
