import 'package:patta/model/Video.dart';

class VideoSection {
  final String title;
  final List<Video> videos;
  const VideoSection(this.title, this.videos);
}

/// Sorting, grouping and searching of the videos Kosa sends, done on the device.
class VideoList {
  final List<Video> videos;
  const VideoList(this.videos);

  static final _unknownDate = DateTime.fromMillisecondsSinceEpoch(0);

  List<Video> newest() => [...videos]
    ..sort((a, b) => (b.releaseTime ?? _unknownDate).compareTo(a.releaseTime ?? _unknownDate));

  /// Empty when the server doesn't send play counts.
  List<Video> mostWatched() => videos.where((v) => (v.plays ?? 0) > 0).toList()
    ..sort((a, b) => b.plays!.compareTo(a.plays!));

  /// A to Z, with titles that start with anything else last, under "#".
  List<VideoSection> byTitle() {
    final sorted = [...videos]..sort((a, b) => a.searchKey.compareTo(b.searchKey));
    final sections = _group(sorted, (v) => v.section);
    return [
      ...sections.where((s) => s.title != "#"),
      ...sections.where((s) => s.title == "#"),
    ];
  }

  /// By year, newest first.
  List<VideoSection> byDate() => _group(newest(), (v) => v.releaseTime?.year.toString() ?? "#");

  /// Videos whose title has every word of [query], titles that start with it first.
  List<Video> search(String query) {
    final key = Video.toSearchKey(query);
    if (key.isEmpty) return [];
    final words = key.split(RegExp(r'\s+'));
    final found = videos.where((v) => words.every(v.searchKey.contains));
    return [
      ...found.where((v) => v.searchKey.startsWith(key)),
      ...found.where((v) => !v.searchKey.startsWith(key)),
    ];
  }

  static List<VideoSection> _group(List<Video> sorted, String Function(Video) titleOf) {
    final groups = <String, List<Video>>{};
    for (final video in sorted) {
      groups.putIfAbsent(titleOf(video), () => []).add(video);
    }
    return [for (final e in groups.entries) VideoSection(e.key, e.value)];
  }
}
