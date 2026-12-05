import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('indeterminate checkbox is green and tap area selects all',
      (tester) async {
    var value = false;
    var indeterminate = true;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ApronCheckbox(
            value: value,
            indeterminate: indeterminate,
            onChanged: (next) => setState(() {
              value = next;
              indeterminate = false;
            }),
          ),
        ),
      ),
    ));

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.fillColor!.resolve({}), ApronColors.success);
    expect(find.byIcon(Icons.remove), findsOneWidget);
    final hitArea = tester.getRect(find.byType(InkWell).first);
    expect(hitArea.width, 40);
    await tester.tapAt(Offset(hitArea.right - 1, hitArea.center.dy));
    expect(value, isTrue);
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('radio has an expanded tap area', (tester) async {
    String? selected;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: Scaffold(
        body: ApronRadio<String>(
          value: 'next',
          groupValue: 'current',
          onChanged: (next) => selected = next,
        ),
      ),
    ));

    final hitArea = tester.getRect(find.byType(InkWell).first);
    expect(hitArea.width, 40);
    await tester.tapAt(Offset(hitArea.right - 1, hitArea.center.dy));
    expect(selected, 'next');
  });

  testWidgets('step labels and nodes share the same center line',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: ApronSteps(
          current: 0,
          steps: [ApronStep(title: '第一步'), ApronStep(title: '第二步')],
        ),
      ),
    ));

    final nodeCenter =
        tester.getCenter(find.byKey(const ValueKey('apron_step_node_0'))).dx;
    final labelCenter = tester.getCenter(find.text('第一步')).dx;
    expect(labelCenter, closeTo(nodeCenter, 1));
  });

  testWidgets('step status transition gradients join without color jumps',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: ApronSteps(
          current: 2,
          steps: [
            ApronStep(title: 'A'),
            ApronStep(title: 'B'),
            ApronStep(title: 'C'),
            ApronStep(title: 'D'),
          ],
        ),
      ),
    ));

    final completedSide = tester.widget<Container>(find.byKey(
      const ValueKey('apron_steps_line_1_2_true'),
    ));
    final currentSide = tester.widget<Container>(find.byKey(
      const ValueKey('apron_steps_line_1_2_false'),
    ));
    final completedGradient = (completedSide.decoration! as BoxDecoration)
        .gradient! as LinearGradient;
    final currentGradient =
        (currentSide.decoration! as BoxDecoration).gradient! as LinearGradient;
    expect(completedGradient.colors.last, currentGradient.colors.first);
    expect(completedGradient.colors.first, const Color(0xFF1BBA48));
    expect(currentGradient.colors.last, ApronColors.primary500);
  });
}
