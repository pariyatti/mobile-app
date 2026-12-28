import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/library_preferences.dart';
import 'package:patta/app/preferences.dart';
import 'package:patta/model/Language.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/model/VideoList.dart';
import 'package:patta/ui/screens/library/VideoSearchScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('suggests matching videos and remembers the search', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Preferences.init();
    I18n.set(Language.eng);
    final videos = VideoList([
      Video(id: "1", title: "The Pāli Canon", thumbnailUrl: ""),
      Video(id: "2", title: "Anger", thumbnailUrl: ""),
    ]);
    await tester.pumpWidget(MaterialApp(home: VideoSearchScreen(videos)));

    await tester.enterText(find.byType(TextField), "pali");
    await tester.pump();
    expect(find.text("The Pāli Canon"), findsOneWidget);
    expect(find.text("Anger"), findsNothing);

    await tester.enterText(find.byType(TextField), "nothing like this");
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text("No videos found"), findsOneWidget);
    expect(RecentSearches.all, ["nothing like this"]);
  });
}
