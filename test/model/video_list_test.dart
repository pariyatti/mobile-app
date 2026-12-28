import 'package:flutter_test/flutter_test.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/model/VideoList.dart';

Video video(String title, {int? plays, String? released, int? seconds}) => Video.fromJson({
      'uri': '/videos/${title.hashCode}',
      'name': title,
      'picture_base_link': null,
      'duration': seconds,
      'play_stats': plays,
      'release_time': released,
    });

void main() {
  final list = VideoList([
    video("Pāli Primer", plays: 5, released: "2022-03-01T00:00:00Z"),
    video("4. Sangha at the Crossroads", released: "2024-03-01T00:00:00Z"),
    video("Anger", plays: 9, released: "2023-03-01T00:00:00Z"),
    video("The Elimination of Anger", plays: 0),
    video("大念住經"),
  ]);
  List<String> titles(List<Video> videos) => videos.map((v) => v.title).toList();

  test('groups titles A to Z with everything else last', () {
    expect(list.byTitle().map((s) => s.title), ["A", "P", "T", "#"]);
    expect(list.byTitle().last.videos.length, 2);
  });

  test('groups by year, newest first, undated last', () {
    expect(list.byDate().map((s) => s.title), ["2024", "2023", "2022", "#"]);
  });

  test('search ignores case and accents and puts titles that start with it first', () {
    expect(titles(list.search("pali")), ["Pāli Primer"]);
    expect(titles(list.search("ANGER")), ["Anger", "The Elimination of Anger"]);
    expect(titles(list.search("anger elimination")), ["The Elimination of Anger"]);
    expect(list.search("  "), isEmpty);
  });

  test('most watched leaves out videos without plays', () {
    expect(titles(list.mostWatched()), ["Anger", "Pāli Primer"]);
  });

  test('formats durations', () {
    expect(video("a", seconds: 65).duration, "1:05");
    expect(video("a", seconds: 3723).duration, "1:02:03");
    expect(video("a").duration, "");
  });

  test('a video survives being saved as a bookmark', () {
    final original = video("Pāli", plays: 3, released: "2022-03-01T00:00:00Z", seconds: 9);
    expect(Video.fromJson(original.toJson()).toJson(), original.toJson());
  });

  test('finds the matching part of a title, also next to unusual letters', () {
    expect(Video.findInTitle("The Pāli Canon", "pali"), (4, 8));
    expect(Video.findInTitle("The Pāli Canon", "canon pali"), null);
    expect(Video.findInTitle("Sati İ", "sati"), (0, 4));
    expect(Video.findInTitle("Sati", " "), null);
  });
}
