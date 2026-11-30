import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('autoFocus accepts and displays a complete code', (tester) async {
    String? finished;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronInputOtp(
          length: 4,
          autoFocus: true,
          onFinish: (value) => finished = value,
        ),
      ),
    ));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(finished, '1234');
    for (final digit in ['1', '2', '3', '4']) {
      expect(find.text(digit), findsOneWidget);
    }
  });

  testWidgets('format slots limit entry to the number of asterisks',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(body: ApronInputOtp(format: '**-**')),
    ));
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(find.text('-'), findsOneWidget);
    expect(find.text('5'), findsNothing);
    expect(find.text('6'), findsNothing);
  });

  testWidgets('caret blinks while focused and unfocused slots use idle style',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(body: ApronInputOtp(length: 4)),
    ));
    await tester.tap(find.byKey(const ValueKey('input_otp_area')));
    await tester.pump(const Duration(milliseconds: 260));
    final firstOpacity = tester
        .widget<FadeTransition>(find.byKey(const ValueKey('input_otp_cursor')))
        .opacity
        .value;
    await tester.pump(const Duration(milliseconds: 260));
    final secondOpacity = tester
        .widget<FadeTransition>(find.byKey(const ValueKey('input_otp_cursor')))
        .opacity
        .value;
    expect(firstOpacity, isNot(secondOpacity));

    final textField = tester.widget<TextField>(find.byType(TextField));
    textField.focusNode!.unfocus();
    await tester.pump();
    expect(find.byKey(const ValueKey('input_otp_cursor')), findsNothing);
    final slot = tester
        .widget<Container>(find.byKey(const ValueKey('input_otp_slot_0')));
    expect((slot.decoration! as BoxDecoration).border!.top.color,
        ApronColors.primary50);
  });

  testWidgets('alphanumeric input keeps keyboard focus until all slots fill',
      (tester) async {
    String? finished;
    final controller = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronInputOtp(
          length: 4,
          type: ApronInputType.text,
          controller: controller,
          onFinish: (value) => finished = value,
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('input_otp_area')));
    await tester.pump();
    final focusNode =
        tester.widget<TextField>(find.byType(TextField)).focusNode!;
    expect(focusNode.hasFocus, isTrue);
    expect(
      tester.widget<TextField>(find.byType(TextField)).textInputAction,
      TextInputAction.none,
    );

    await tester.enterText(find.byType(TextField), 'A');
    await tester.pump();
    expect(controller.text, 'A');
    expect(focusNode.hasFocus, isTrue);

    await tester.enterText(find.byType(TextField), 'A!1-b');
    await tester.pump();
    expect(controller.text, 'A1b');
    expect(focusNode.hasFocus, isTrue);
    expect(finished, isNull);

    await tester.enterText(find.byType(TextField), 'A1b2');
    await tester.pump();
    expect(finished, 'A1b2');
    expect(focusNode.hasFocus, isFalse);

    await tester.tap(find.byKey(const ValueKey('input_otp_area')));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    controller.dispose();
  });

  testWidgets('numeric input rejects alphabetic characters', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronInputOtp(length: 4, controller: controller),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'a1B2');
    await tester.pump();
    expect(controller.text, '12');
    controller.dispose();
  });

  testWidgets('tapping outside InputOtp removes focus', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Column(
          children: [
            const ApronInputOtp(length: 4),
            TextButton(onPressed: () {}, child: const Text('外部区域')),
          ],
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('input_otp_area')));
    await tester.pump();
    final focusNode =
        tester.widget<TextField>(find.byType(TextField)).focusNode!;
    expect(focusNode.hasFocus, isTrue);
    await tester.tap(find.text('外部区域'));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);
  });
}
