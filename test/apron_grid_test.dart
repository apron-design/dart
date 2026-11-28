import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('ApronGrid', () {
    testWidgets('splits a row into 6-column spans with a gutter', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 320,
            child: ApronGridRow(
              gutter: 16,
              children: [
                ApronGridCol(span: 3, child: SizedBox(key: ValueKey('a'))),
                ApronGridCol(span: 3, child: SizedBox(key: ValueKey('b'))),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const ValueKey('a'))).width, 152);
      expect(tester.getSize(find.byKey(const ValueKey('b'))).width, 152);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('b'))).dx -
            tester.getTopRight(find.byKey(const ValueKey('a'))).dx,
        16,
      );
    });

    testWidgets('applies responsive column spans', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 600,
            child: ApronGridRow(
              children: [
                ApronGridCol(
                  span: 6,
                  sm: 3,
                  child: SizedBox(key: ValueKey('responsive')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
          tester.getSize(find.byKey(const ValueKey('responsive'))).width, 300);
    });

    testWidgets('applies leading column offset', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            key: ValueKey('container'),
            width: 240,
            child: ApronGridRow(
              children: [
                ApronGridCol(
                  span: 3,
                  offset: 3,
                  child: SizedBox(key: ValueKey('offset')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const ValueKey('offset'))).width, 120);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('offset'))).dx -
            tester.getTopLeft(find.byKey(const ValueKey('container'))).dx,
        120,
      );
    });
  });
}
