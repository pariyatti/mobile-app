import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/theme_provider.dart';
import 'package:patta/app/preferences.dart';
import 'package:patta/model/Language.dart';
import 'package:patta/ui/common/fading_text_box.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  I18n.set(Language.eng);
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Preferences.init();
  });

  Widget box(double height, {required bool expanded, VoidCallback? onExpand}) => ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: FadingTextBox(
                expanded: expanded,
                onExpand: onExpand ?? () {},
                text: SizedBox(key: const Key("fading"), width: 100, height: height),
                child: SizedBox(key: const Key("text"), width: 100, height: height),
              ),
            ),
          ),
        ),
      );
  Finder overlay() => find.bySemanticsLabel("Show all");

  testWidgets('long text is cut short until tapped, but keeps its full size for sharing', (tester) async {
    var taps = 0;
    await tester.pumpWidget(box(400, expanded: false, onExpand: () => taps++));
    await tester.pump();
    expect(tester.getSize(find.byType(FadingTextBox)).height, 220);
    expect(tester.getSize(find.byKey(const Key("text"))).height, 400);
    await tester.tap(overlay());
    expect(taps, 1);

    await tester.pumpWidget(box(400, expanded: true));
    await tester.pump();
    expect(tester.getSize(find.byType(FadingTextBox)).height, 400);
    expect(overlay(), findsNothing);
  });

  testWidgets('the quote mark is behind the fading text, not over it', (tester) async {
    await tester.pumpWidget(box(400, expanded: false));
    await tester.pump();
    // Later children of a Stack are painted over earlier ones.
    final layers = tester
        .widgetList(find.descendant(
          of: find.byType(FadingTextBox),
          matching: find.byWidgetPredicate((w) => w is Image || w.key == const Key("fading")),
        ))
        .toList();
    expect(layers.length, 2);
    expect(layers.first, isA<Image>());
    expect(layers.last.key, const Key("fading"));
  });

  testWidgets('short text is shown whole', (tester) async {
    await tester.pumpWidget(box(100, expanded: false));
    await tester.pump();
    expect(tester.getSize(find.byType(FadingTextBox)).height, 100);
    expect(overlay(), findsNothing);
  });
}
