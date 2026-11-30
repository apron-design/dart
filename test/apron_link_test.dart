import 'package:apron_design/apron_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ApronDesignTheme theme = ApronDesignTheme.light}) {
  return MaterialApp(
    theme: ThemeData(extensions: [theme]),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('disabled link uses disabled color and has no underline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ApronLink(
          onPressed: null,
          underline: ApronLinkUnderline.always,
          child: Text('禁用链接'),
        ),
      ),
    );

    final style =
        tester.renderObject<RenderParagraph>(find.text('禁用链接')).text.style!;
    expect(style.color, ApronDesignTheme.light.textDisabled);
    expect(style.decoration, TextDecoration.none);
    expect(
      tester
          .widgetList<GestureDetector>(
            find.ancestor(
              of: find.text('禁用链接'),
              matching: find.byType(GestureDetector),
            ),
          )
          .last
          .onTap,
      isNull,
    );
  });

  testWidgets('disabled link follows dark theme disabled color', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ApronLink(onPressed: null, child: Text('禁用链接')),
        theme: ApronDesignTheme.dark,
      ),
    );

    final style =
        tester.renderObject<RenderParagraph>(find.text('禁用链接')).text.style!;
    expect(style.color, ApronDesignTheme.dark.textDisabled);
  });
}
