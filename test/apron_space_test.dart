import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('ApronSpace', () {
    testWidgets('applies the default middle horizontal gap', (tester) async {
      await tester.pumpWidget(
        _app(
          const ApronSpace(
            children: [
              SizedBox(key: ValueKey('first'), width: 20, height: 20),
              SizedBox(key: ValueKey('second'), width: 20, height: 20),
            ],
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byKey(const ValueKey('second'))).dx -
            tester.getTopRight(find.byKey(const ValueKey('first'))).dx,
        16,
      );
    });

    testWidgets('supports custom vertical spacing', (tester) async {
      await tester.pumpWidget(
        _app(
          const ApronSpace(
            orientation: ApronSpaceOrientation.vertical,
            spacing: 12,
            children: [
              SizedBox(key: ValueKey('first'), width: 20, height: 20),
              SizedBox(key: ValueKey('second'), width: 20, height: 20),
            ],
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byKey(const ValueKey('second'))).dy -
            tester.getBottomLeft(find.byKey(const ValueKey('first'))).dy,
        12,
      );
    });

    testWidgets('wraps horizontal items within available width',
        (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 120,
            child: ApronSpace(
              wrap: true,
              spacing: 10,
              children: [
                SizedBox(key: ValueKey('first'), width: 50, height: 20),
                SizedBox(key: ValueKey('second'), width: 50, height: 20),
                SizedBox(key: ValueKey('third'), width: 50, height: 20),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.byKey(const ValueKey('third'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const ValueKey('first'))).dy),
      );
    });
  });
}
