import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('multi-character badge stays anchored to child top-right', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: Align(
              alignment: Alignment.topLeft,
              child: ApronBadge(
                content: '128',
                child: Container(
                  key: const ValueKey('badge-child'),
                  width: 38,
                  height: 38,
                  color: Colors.black12,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final childRect = tester.getRect(find.byKey(const ValueKey('badge-child')));
    final badgeRect = tester.getRect(find.text('128'));
    expect(badgeRect.right, lessThanOrEqualTo(childRect.right));
    expect(childRect.right - badgeRect.right, lessThan(12));
    expect(badgeRect.left, lessThan(childRect.right));
    expect(badgeRect.right, lessThan(100));
  });
}
