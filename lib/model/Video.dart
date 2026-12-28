import 'package:patta/extensions/string_ext.dart';

class Video {
  static final Video RECOMMENDED = Video(id: "RECOMMENDED", title: "recommended", thumbnailUrl: "");

  final String id;
  final String title;
  final String thumbnailUrl;
  final String? link;
  final String? language;
  final int? durationSeconds;
  final int? plays;
  final DateTime? releaseTime;

  Video({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    this.link,
    this.language,
    this.durationSeconds,
    this.plays,
    this.releaseTime,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    final embedUrl = json['uri'] as String;
    final videoId = Uri.parse(embedUrl).pathSegments.last;
    return Video(
      id: videoId,
      title: json['name'] as String,
      thumbnailUrl: json['picture_base_link'] as String? ?? "",
      link: json['link'] as String?,
      language: json['language'] as String?,
      durationSeconds: json['duration'] as int?,
      plays: json['play_stats'] as int?,
      releaseTime: DateTime.tryParse(json['release_time'] as String? ?? ""),
    );
  }

  /// The same shape [Video.fromJson] reads, for keeping bookmarks on the device.
  Map<String, dynamic> toJson() => {
        'uri': '/videos/$id',
        'name': title,
        'picture_base_link': thumbnailUrl,
        'link': link,
        'language': language,
        'duration': durationSeconds,
        'play_stats': plays,
        'release_time': releaseTime?.toIso8601String(),
      };

  /// Vimeo serves smaller pictures when a size is added to the base link.
  String thumbnail({required bool large}) {
    if (!thumbnailUrl.contains("vimeocdn.com")) return thumbnailUrl;
    return thumbnailUrl + (large ? "_640x360" : "_295x166");
  }

  String get shareUrl => link ?? "https://vimeo.com/$id";

  /// "28:15" or "1:02:03"; empty when the length is unknown.
  String get duration {
    final total = durationSeconds;
    if (total == null) return "";
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = total ~/ 3600, minutes = total ~/ 60 % 60, seconds = total % 60;
    return hours > 0 ? "$hours:${two(minutes)}:${two(seconds)}" : "$minutes:${two(seconds)}";
  }

  late final String searchKey = toSearchKey(title);

  /// The A-Z section the title belongs in; everything else goes under "#".
  String get section {
    final first = searchKey.isEmpty ? "" : searchKey[0].toUpperCase();
    return RegExp('[A-Z]').hasMatch(first) ? first : "#";
  }

  static const _paliLetters = {
    'ṃ': 'm', 'ṁ': 'm', 'ṅ': 'n', 'ṇ': 'n', 'ṭ': 't', 'ḍ': 'd', 'ḷ': 'l',
  };

  /// Lower case without accents, so "pali" finds "Pāli".
  static String toSearchKey(String text) => text
      .toLowerCase()
      .replaceAllMapped(RegExp('[ṃṁṅṇṭḍḷ]'), (m) => _paliLetters[m.group(0)]!)
      .removeDiacritics()
      .trim();

  /// Where [query] is in [title], as (start, end), or null if it isn't there in one piece.
  static (int, int)? findInTitle(String title, String query) {
    // One letter at a time, so that positions in the key are positions in the title.
    final key = title.split('').map(toSearchKey).map((c) => c.isEmpty ? ' ' : c).toList();
    if (key.any((c) => c.length != 1)) return null;
    final wanted = toSearchKey(query);
    final start = key.join().indexOf(wanted);
    return wanted.isEmpty || start < 0 ? null : (start, start + wanted.length);
  }
}
