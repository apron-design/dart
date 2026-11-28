import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ApronDesignTheme theme = ApronDesignTheme.light}) =>
    MaterialApp(
      theme: ThemeData(extensions: [theme]),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('ApronAvatar', () {
    testWidgets('uses the expected sizes and circular shape', (tester) async {
      await tester.pumpWidget(
        _app(
          const ApronAvatar(
            size: ApronAvatarSize.large,
            child: Text('A'),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ApronAvatar)), const Size(64, 64));
      final container = tester.widget<Container>(find
          .descendant(
            of: find.byType(ApronAvatar),
            matching: find.byType(Container),
          )
          .first);
      expect((container.decoration! as BoxDecoration).borderRadius,
          BorderRadius.circular(999));
    });

    testWidgets('supports a square avatar with icon fallback', (tester) async {
      await tester.pumpWidget(
        _app(const ApronAvatar(square: true, child: Icon(Icons.person))),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);
      final container = tester.widget<Container>(find
          .descendant(
            of: find.byType(ApronAvatar),
            matching: find.byType(Container),
          )
          .first);
      expect((container.decoration! as BoxDecoration).borderRadius,
          BorderRadius.circular(8));
    });

    testWidgets('renders overlapping avatar groups', (tester) async {
      await tester.pumpWidget(
        _app(
          const ApronAvatarGroup(
            children: [
              ApronAvatar(child: Text('A')),
              ApronAvatar(child: Text('B')),
              ApronAvatar(child: Text('C')),
            ],
          ),
        ),
      );

      expect(find.byType(ApronAvatar), findsNWidgets(3));
      expect(find.byType(Positioned), findsNWidgets(3));
    });
  });
}
