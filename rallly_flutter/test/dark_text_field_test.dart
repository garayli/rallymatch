import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

// Kept apart from dark_theme_text_test.dart on purpose: that file's plain
// test() builds RallyTheme, whose google_fonts fetch fails asynchronously in
// the test binding; with a second test in the same file the error lands on it.
// Keep this file to a single test for the same reason.
void main() {
  testWidgets('dark theme TextField renders light input and readable hint',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: RallyTheme.dark,
      home: const Scaffold(
        body: TextField(decoration: InputDecoration(hintText: 'hint here')),
      ),
    ));

    final surface = RallyTheme.dark.scaffoldBackgroundColor;
    final hint = tester.widget<Text>(find.text('hint here'));
    expect(_contrast(hint.style!.color!, surface), greaterThanOrEqualTo(3));

    await tester.enterText(find.byType(TextField), 'typed');
    await tester.pump();
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.style.color!.computeLuminance(), greaterThan(0.5));
  });
}
