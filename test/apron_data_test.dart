import 'package:apron_design/apron_design.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Primary and Default Tags have matching height', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.light]),
      home: const Scaffold(
        body: Row(
          children: [
            ApronTag(primary: true, child: Text('Primary')),
            ApronTag(child: Text('Default')),
          ],
        ),
      ),
    ));

    expect(tester.getSize(find.byType(ApronTag).first).height, 30);
    expect(tester.getSize(find.byType(ApronTag).last).height, 30);
  });

  testWidgets('Default Tag uses a light border in dark mode', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.dark]),
      home: const Scaffold(body: ApronTag(child: Text('Default'))),
    ));

    final tag = tester.widget<Container>(find.byType(Container).first);
    final decoration = tag.decoration! as BoxDecoration;
    expect(decoration.border!.top.color, ApronColors.neutral600);
  });

  testWidgets('Barcode keeps a white background in dark mode', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [ApronDesignTheme.dark]),
      home: const Scaffold(body: ApronBarcode()),
    ));

    final surface = tester.widget<ColoredBox>(
      find.byKey(const ValueKey('apron_barcode_white_surface')),
    );
    expect(surface.color, Colors.white);
    final barcode = tester.widget<BarcodeWidget>(find.byType(BarcodeWidget));
    expect(barcode.color, Colors.black);
    expect(barcode.backgroundColor, Colors.white);
    expect(barcode.style?.color, Colors.black);
    final whitePadding = tester.widget<Padding>(find.ancestor(
      of: find.byKey(const ValueKey('apron_barcode_white_surface')),
      matching: find.byType(Padding),
    ));
    expect(whitePadding.padding, const EdgeInsets.all(8));
  });
}
