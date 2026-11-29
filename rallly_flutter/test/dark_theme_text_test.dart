import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Regression: in dark mode the TextField input text (bodyLarge) inherited the
  // light theme's near-black colour and was invisible on the dark surface.
  test('dark theme body text is light, light theme body text is dark', () {
    final dark = RallyTheme.dark.textTheme.bodyLarge!.color!;
    final light = RallyTheme.light.textTheme.bodyLarge!.color!;

    expect(dark, RallyColors.darkText);
    expect(light, RallyColors.textPrimary);
    expect(dark.computeLuminance(), greaterThan(0.5));
    expect(light.computeLuminance(), lessThan(0.5));
  });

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
