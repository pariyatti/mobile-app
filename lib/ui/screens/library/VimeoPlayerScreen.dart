import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/library_preferences.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/ui/common/bookmark_icon.dart';
import 'package:patta/ui/common/pariyatti_icons.dart';
import 'package:patta/ui/screens/library/video_widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vimeo_player_flutter/vimeo_player_flutter.dart';

class VimeoPlayerScreen extends StatefulWidget {
  final Video video;
  final List<Video> playlist;

  const VimeoPlayerScreen({required this.video, required this.playlist, Key? key}) : super(key: key);

  @override
  State<VimeoPlayerScreen> createState() => _VimeoPlayerScreenState();
}

class _VimeoPlayerScreenState extends State<VimeoPlayerScreen> {
  static const _PLAYLIST_BACKGROUND = Color(0xff222222);
  late Video _video = widget.video;

  @override
  Widget build(BuildContext context) {
    final position = widget.playlist.indexWhere((v) => v.id == _video.id);
    final next = widget.playlist.skip(position + 1).take(20).toList();
    final landscape = MediaQuery.of(context).orientation == Orientation.landscape;
    // The key makes a new player when another video is chosen.
    final player = VimeoPlayer(key: ValueKey(_video.id), videoId: _video.id);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: I18n.get("share_video"),
            icon: Icon(PariyattiIcons.get(IconName.share)),
            onPressed: () => Share.share("${_video.title}\n${_video.shareUrl}", subject: _video.title),
          ),
          ListenableBuilder(
            listenable: VideoBookmarks.instance,
            builder: (context, _) => IconButton(
              tooltip: I18n.get("bookmarks"),
              icon: BookmarkIcon(
                isBookmarked: VideoBookmarks.instance.contains(_video),
                color: Colors.white,
                backgroundColor: Colors.black,
              ),
              onPressed: () => VideoBookmarks.instance.toggle(_video),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: landscape
            ? player
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AspectRatio(aspectRatio: 16 / 9, child: player),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_video.title,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Material(
                    color: _PLAYLIST_BACKGROUND,
                    child: next.isEmpty
                        ? const SizedBox.shrink()
                        : ListView.separated(
                            itemCount: next.length + 1,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xff555555)),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                                  child: Text(I18n.get("next_in_playlist"),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                                );
                              }
                              final video = next[index - 1];
                              return VideoRow(video,
                                  color: Colors.white,
                                  subtitleColor: Colors.white70,
                                  onTap: () => setState(() => _video = video));
                            },
                          ),
                  ),
                ),
              ]),
      ),
    );
  }
}
