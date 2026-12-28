import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/preferences.dart';
import 'package:patta/model/Language.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/model/VideoList.dart';
import 'package:patta/ui/screens/library/AllVideosTab.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the A-Z letters appear on scrolling and jump to their section', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Preferences.init();
    I18n.set(Language.eng);
    final videos = VideoList([
      for (final letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split(''))
        for (var i = 0; i < 5; i++) Video(id: "$letter$i", title: "${letter}title $i", thumbnailUrl: ""),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [const SliverAppBar(pinned: true, toolbarHeight: 100)],
          body: AllVideosTab(videos, headerHeight: 100, onSearch: () {}),
        ),
      ),
    ));
    final letterM = find.descendant(of: find.byType(FittedBox), matching: find.text("M"));
    expect(letterM, findsNothing);

    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -500));
    await tester.pump();
    expect(letterM, findsOneWidget);

    await tester.tap(letterM);
    await tester.pump();
    // The section starts right under the header, not behind it.
    final heading = find.descendant(of: find.byType(CustomScrollView).last, matching: find.text("M")).first;
    expect(tester.getTopLeft(heading).dy, inInclusiveRange(100, 140));
    expect(find.text("Mtitle 0"), findsOneWidget);

    // Every letter is within reach.
    expect(tester.getTopLeft(find.descendant(of: find.byType(FittedBox), matching: find.text("A"))).dy,
        greaterThanOrEqualTo(100));
  });
}
