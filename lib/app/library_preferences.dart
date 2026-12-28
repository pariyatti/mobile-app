import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:patta/app/preferences.dart';
import 'package:patta/model/Video.dart';

/// Bookmarked videos, kept on the device.
class VideoBookmarks extends ChangeNotifier {
  static const _KEY = "VIDEO_BOOKMARKS";
  static final instance = VideoBookmarks();

  List<Video> get videos => [
        for (final json in jsonDecode(Preferences.getString(_KEY) ?? "[]")) Video.fromJson(json)
      ];

  bool contains(Video video) => videos.any((v) => v.id == video.id);

  void toggle(Video video) {
    final others = videos.where((v) => v.id != video.id).toList();
    final updated = contains(video) ? others : [video, ...others];
    Preferences.setString(_KEY, jsonEncode(updated));
    notifyListeners();
  }
}

/// The last few searches, newest first.
class RecentSearches {
  static const _KEY = "RECENT_VIDEO_SEARCHES";
  static const _MAX = 8;

  static List<String> get all => List<String>.from(jsonDecode(Preferences.getString(_KEY) ?? "[]"));

  static void add(String query) {
    final updated = [query, ...all.where((q) => q.toLowerCase() != query.toLowerCase())];
    Preferences.setString(_KEY, jsonEncode(updated.take(_MAX).toList()));
  }

  static void clear() => Preferences.setString(_KEY, "[]");
}
