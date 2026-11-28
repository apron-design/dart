import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _noop() {}

Widget _app(Widget child, {ApronDesignTheme theme = ApronDesignTheme.light}) {
  return MaterialApp(
    theme: ThemeData(extensions: [theme]),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ApronButton', () {
    testWidgets('renders its label and invokes callback', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          ApronButton(
            onPressed: () => pressed++,
            child: const Text('Continue'),
          ),
        ),
      );

      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.byType(InkWell));
      expect(pressed, 1);
    });

    testWidgets('uses React medium and small heights', (tester) async {
      await tester.pumpWidget(
        _app(const ApronButton(onPressed: null, child: Text('Medium'))),
      );
      expect(tester.getSize(find.byType(ApronButton)).height, 40);

      await tester.pumpWidget(
        _app(
          const ApronButton(
            onPressed: null,
            size: ApronButtonSize.sm,
            child: Text('Small'),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ApronButton)).height, 30);
    });

    testWidgets('buttons wrap their content and can share a row',
        (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 320,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ApronButton(
                  key: ValueKey('first'),
                  onPressed: _noop,
                  child: Text('First'),
                ),
                const SizedBox(width: 12),
                const ApronButton(
                  key: ValueKey('second'),
                  onPressed: _noop,
                  child: Text('Second'),
                ),
              ],
            ),
          ),
        ),
      );

      final first = tester.getSize(find.byKey(const ValueKey('first')));
      final second = tester.getSize(find.byKey(const ValueKey('second')));
      expect(first.width + 12 + second.width, lessThan(320));
      expect(first.width, lessThan(320));
      expect(second.width, lessThan(320));
    });

    testWidgets('text and link variants stay content-sized', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 320,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApronButton(
                  key: ValueKey('text'),
                  variant: ApronButtonVariant.text,
                  onPressed: _noop,
                  child: Text('Text action'),
                ),
                ApronButton(
                  key: ValueKey('link'),
                  variant: ApronButtonVariant.link,
                  onPressed: _noop,
                  child: Text('Link action'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const ValueKey('text'))).width,
        lessThan(320),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('link'))).width,
        lessThan(320),
      );
    });

    testWidgets('block buttons fill the available width', (tester) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 320,
            child: ApronButton(
              block: true,
              onPressed: _noop,
              child: Text('Full width'),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ApronButton)).width, 320);
    });

    testWidgets('uses a contained ripple matching the button variant', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(ApronButton(onPressed: _noop, child: const Text('Ripple'))),
      );

      await tester.tap(find.byType(ApronButton));
      await tester.pump();
      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(inkWell.splashFactory, InkRipple.splashFactory);
      expect(inkWell.splashColor, Colors.white.withValues(alpha: .35));
      expect(find.byType(ApronRipple), findsNothing);
    });

    testWidgets('uses React tint colors for secondary and text ripples', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ApronButton(
            variant: ApronButtonVariant.secondary,
            onPressed: _noop,
            child: Text('Secondary'),
          ),
        ),
      );
      var inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(
          inkWell.splashColor, ApronColors.secondary500.withValues(alpha: .2));

      await tester.pumpWidget(
        _app(
          const ApronButton(
            variant: ApronButtonVariant.text,
            onPressed: _noop,
            child: Text('Text'),
          ),
        ),
      );
      inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(
          inkWell.splashColor, ApronColors.primary500.withValues(alpha: .15));
    });

    testWidgets('is disabled while loading and displays progress', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        _app(
          ApronButton(
            onPressed: () => pressed = true,
            loading: true,
            child: const Text('Saving'),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
      await tester.tap(find.byType(InkWell));
      expect(pressed, isFalse);
    });

    testWidgets('renders leading and trailing icons when not loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ApronButton(
            onPressed: null,
            leadingIcon: Icon(Icons.add, key: ValueKey('leading')),
            trailingIcon: Icon(Icons.arrow_forward, key: ValueKey('trailing')),
            child: Text('Add item'),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('leading')), findsOneWidget);
      expect(find.byKey(const ValueKey('trailing')), findsOneWidget);
    });

    testWidgets('applies dark theme primary button colors', (tester) async {
      await tester.pumpWidget(
        _app(
          ApronButton(onPressed: () {}, child: const Text('Dark')),
          theme: ApronDesignTheme.dark,
        ),
      );

      final ink = tester.widget<Ink>(find.byType(Ink));
      final decoration = ink.decoration! as BoxDecoration;
      expect(decoration.color, ApronColors.primary200);
    });

    testWidgets('supports all button variants and dashed danger styling', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Wrap(
            children: [
              ApronButton(onPressed: null, child: Text('Primary')),
              ApronButton(
                variant: ApronButtonVariant.secondary,
                onPressed: null,
                child: Text('Secondary'),
              ),
              ApronButton(
                variant: ApronButtonVariant.standard,
                onPressed: null,
                child: Text('Standard'),
              ),
              ApronButton(
                variant: ApronButtonVariant.text,
                onPressed: null,
                child: Text('Text'),
              ),
              ApronButton(
                variant: ApronButtonVariant.link,
                onPressed: null,
                child: Text('Link'),
              ),
              ApronButton(
                dashed: true,
                danger: true,
                onPressed: null,
                child: Text('Danger'),
              ),
            ],
          ),
        ),
      );

      for (final label in [
        'Primary',
        'Secondary',
        'Standard',
        'Text',
        'Link',
        'Danger',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });
  });

  group('ApronDesignTheme', () {
    test('exposes React-aligned base tokens', () {
      expect(ApronColors.primary500, const Color(0xFF393939));
      expect(ApronColors.secondary500, const Color(0xFF4C9EEA));
      expect(ApronDesignTheme.light.primary, ApronColors.primary500);
      expect(ApronDesignTheme.dark.primary, ApronColors.primary200);
    });
  });
}
