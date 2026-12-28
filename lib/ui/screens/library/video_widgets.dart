import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/ui/screens/library/VimeoPlayerScreen.dart';

void openVideo(BuildContext context, Video video, List<Video> playlist) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => VimeoPlayerScreen(video: video, playlist: playlist)),
  );
}

class VideoThumbnail extends StatelessWidget {
  final Video video;
  final bool large;
  final double radius;

  const VideoThumbnail(this.video, {this.large = false, this.radius = 4, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: Theme.of(context).colorScheme.secondary);
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          imageUrl: video.thumbnail(large: large),
          fit: BoxFit.cover,
          placeholder: (_, __) => placeholder,
          errorWidget: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeading(this.title, {this.actionLabel, this.onAction, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: [
          Expanded(
            child: Text(title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: scheme.onPrimary)),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!, style: TextStyle(fontSize: 15, color: scheme.inversePrimary)),
            ),
        ]),
      ),
    );
  }
}

/// A sideways-scrolling row of videos.
class VideoShelf extends StatelessWidget {
  final List<Video> videos;
  const VideoShelf(this.videos, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textHeight = MediaQuery.textScalerOf(context).scale(44);
    return SizedBox(
      height: 112 + 8 + textHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: videos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final video = videos[index];
          return SizedBox(
            width: 112 * 16 / 9,
            child: InkWell(
              onTap: () => openVideo(context, video, videos),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                VideoThumbnail(video, large: true),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14, height: 1.3, color: Theme.of(context).colorScheme.onPrimary)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// One line in a list of videos.
class VideoRow extends StatelessWidget {
  final Video video;
  final VoidCallback onTap;
  final Color? color;
  final Color? subtitleColor;

  const VideoRow(this.video, {required this.onTap, this.color, this.subtitleColor, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          SizedBox(width: 92, child: VideoThumbnail(video)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, height: 1.25, color: color ?? scheme.onPrimary)),
                if (video.duration.isNotEmpty)
                  Text(video.duration,
                      style: TextStyle(fontSize: 12, height: 1.4, color: subtitleColor ?? scheme.onBackground)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
