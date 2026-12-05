import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final month = DateTime(2026, 6);

  Future<void> pumpCalendar(
    WidgetTester tester,
    ApronCalendar calendar,
  ) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(body: Center(child: calendar)),
    ));
  }

  testWidgets('display mode renders the month but does not select dates',
      (tester) async {
    ApronCalendarValue? selected;
    await pumpCalendar(
      tester,
      ApronCalendar(
        month: month,
        onChanged: (value) => selected = value,
      ),
    );

    expect(find.text('2026年 6月'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-16')));
    expect(selected, isNull);
  });

  testWidgets('single mode reports the selected date', (tester) async {
    ApronCalendarValue? selected;
    await pumpCalendar(
      tester,
      ApronCalendar(
        month: month,
        selectionMode: ApronCalendarSelectionMode.single,
        onChanged: (value) => selected = value,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-16')));
    expect(selected, DateTime(2026, 6, 16));
  });

  testWidgets('dark calendar selected date uses a white fill', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.dark]),
      home: Scaffold(
        body: ApronCalendar(
          month: month,
          selectionMode: ApronCalendarSelectionMode.single,
          value: DateTime(2026, 6, 16),
          onChanged: (_) {},
        ),
      ),
    ));

    final day = find.byKey(const ValueKey('calendar-day-2026-06-16'));
    final dayContainer = tester.widget<Container>(
      find.descendant(of: day, matching: find.byType(Container)).last,
    );
    expect((dayContainer.decoration! as BoxDecoration).color, Colors.white);
  });

  testWidgets('range mode reports both endpoints and disallows blocked dates',
      (tester) async {
    ApronCalendarValue? selected;
    await pumpCalendar(
      tester,
      ApronCalendar(
        month: month,
        selectionMode: ApronCalendarSelectionMode.range,
        disabledDates: [
          ApronCalendarDateRange(
              start: DateTime(2026, 6, 17),
              end: DateTime(2026, 6, 17),
              reason: '已约满'),
        ],
        onChanged: (value) => selected = value,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-16')));
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-18')));
    expect(selected, isA<ApronCalendarDateRange>());
    var range = selected! as ApronCalendarDateRange;
    expect(range.start, DateTime(2026, 6, 16));
    expect(range.end, DateTime(2026, 6, 16));

    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-15')));
    expect(selected, isA<ApronCalendarDateRange>());
    range = selected! as ApronCalendarDateRange;
    expect(range.start, DateTime(2026, 6, 15));
    expect(range.end, DateTime(2026, 6, 16));
  });

  testWidgets('DatePicker confirms the calendar selection back to its caller',
      (tester) async {
    ApronCalendarValue? result;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronDatePicker(
            label: '请选择日期',
            value: DateTime(2026, 6, 16),
            onChanged: (value) => result = value,
          ),
        ),
      ),
    ));

    await tester.tap(find.text('2026-06-16'));
    await tester.pumpAndSettle();
    expect(find.text('请选择日期'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('请选择日期')).textAlign,
      TextAlign.center,
    );
    await tester.tap(find.byKey(const ValueKey('calendar-day-2026-06-18')));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2026, 6, 18));
  });

  testWidgets('DatePicker without a value does not select today implicitly',
      (tester) async {
    ApronCalendarValue? result;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronDatePicker(
            onChanged: (value) => result = value,
          ),
        ),
      ),
    ));

    await tester.tap(find.text('选择日期'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.text('选择日期'), findsOneWidget);
  });

  testWidgets(
      'DatePicker only shows a preselected date when defaultValue is set',
      (tester) async {
    final selectedDate = DateTime(2026, 6, 16);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: Center(
          child: ApronDatePicker(
            defaultValue: selectedDate,
            onChanged: (_) {},
          ),
        ),
      ),
    ));
    expect(find.text('2026-06-16'), findsOneWidget);
    await tester.tap(find.text('2026-06-16'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('calendar-day-2026-06-16')), findsOneWidget);
  });
}
