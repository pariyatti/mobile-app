import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:patta/api/kosa_api.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/model/VideoList.dart';
import 'package:patta/ui/common/pariyatti_icons.dart';
import 'package:patta/ui/screens/library/AllVideosTab.dart';
import 'package:patta/ui/screens/library/VideoSearchScreen.dart';
import 'package:patta/ui/screens/library/video_widgets.dart';
import 'package:patta/app/I18n.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class LibraryScreen extends StatefulWidget {
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  static const _TAB_ALL = 0;
  static const _TAB_VIDEOS = 1;
  static const _TOOLBAR_HEIGHT = 48.0;
  static const _HEADER_HEIGHT = 116.0;

  late final _tabs = TabController(length: 2, vsync: this)..addListener(() => setState(() {}));
  final _carousel = PageController(viewportFraction: 0.88);
  Future<VideoList>? _videos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kept, so that changing tabs doesn't download the list again.
    _videos ??= Provider.of<KosaApi>(context, listen: false).fetchVideos().then(VideoList.new);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _carousel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VideoList>(
      future: _videos,
      builder: (BuildContext context, AsyncSnapshot<VideoList> snapshot) {
        if (snapshot.hasData) {
          if (snapshot.data!.videos.isEmpty) {
            return _buildError(context, new Exception("No Videos Found."), IconName.book);
          }
          return _buildLibrary(context, snapshot.data!);
        } else if (snapshot.hasError) {
          //  TODO: Log the error
          log("Data from snapshot: ${snapshot.data.toString()}");
          return _buildError(context, snapshot.error!, IconName.error);
        } else {
          return _buildLoadingIndicator();
        }
      },
    );
  }

  void _openSearch(VideoList videos) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => VideoSearchScreen(videos)));
  }

  Widget _buildLibrary(BuildContext context, VideoList videos) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [_buildHeader(context, videos)],
      body: _tabs.index == _TAB_ALL
          ? _buildAllTab(context, videos)
          : AllVideosTab(
              videos,
              headerHeight: MediaQuery.of(context).padding.top + _TOOLBAR_HEIGHT + kTextTabBarHeight,
              onSearch: () => _openSearch(videos),
            ),
    );
  }

  /// A large title and search box that shrink to a small title and search icon.
  Widget _buildHeader(BuildContext context, VideoList videos) {
    final scheme = Theme.of(context).colorScheme;
    final statusBar = MediaQuery.of(context).padding.top;
    const range = _HEADER_HEIGHT - _TOOLBAR_HEIGHT;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: scheme.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      toolbarHeight: _TOOLBAR_HEIGHT,
      expandedHeight: _HEADER_HEIGHT + kTextTabBarHeight,
      flexibleSpace: LayoutBuilder(builder: (context, constraints) {
        final height = constraints.maxHeight - statusBar - kTextTabBarHeight;
        final open = ((height - _TOOLBAR_HEIGHT) / range).clamp(0.0, 1.0);
        return Padding(
          padding: EdgeInsets.only(top: statusBar, bottom: kTextTabBarHeight),
          child: ClipRect(
            child: open > 0.4
                ? OverflowBox(
                    alignment: Alignment.bottomCenter,
                    minHeight: _HEADER_HEIGHT,
                    maxHeight: _HEADER_HEIGHT,
                    child: Opacity(opacity: (open - 0.4) / 0.6, child: _buildLargeTitle(scheme, videos)),
                  )
                : Opacity(opacity: 1 - open / 0.4, child: _buildSmallTitle(scheme, videos)),
          ),
        );
      }),
      bottom: TabBar(
        controller: _tabs,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: scheme.onPrimary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        unselectedLabelColor: scheme.onPrimary,
        indicatorColor: scheme.inversePrimary,
        indicatorWeight: 3,
        dividerColor: scheme.secondary,
        tabs: [
          Tab(text: I18n.get("all").toUpperCase()),
          Tab(text: I18n.get("videos").toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildLargeTitle(ColorScheme scheme, VideoList videos) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: FittedBox(
            child: Text(I18n.get("library"),
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: scheme.onPrimary)),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: scheme.onBackground.withAlpha(30),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _openSearch(videos),
            child: SizedBox(
              height: 44,
              child: Row(children: [
                const SizedBox(width: 12),
                Icon(Icons.search, color: scheme.onBackground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(I18n.get("search_videos_hint"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, color: scheme.onBackground)),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildSmallTitle(ColorScheme scheme, VideoList videos) {
    return Stack(alignment: Alignment.center, children: [
      Text(I18n.get("library"),
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: scheme.onPrimary)),
      Align(
        alignment: Alignment.centerRight,
        child: IconButton(
          tooltip: I18n.get("search"),
          icon: Icon(Icons.search, color: scheme.inversePrimary),
          onPressed: () => _openSearch(videos),
        ),
      ),
    ]);
  }

  Widget _buildAllTab(BuildContext context, VideoList videos) {
    final scheme = Theme.of(context).colorScheme;
    final newest = videos.newest();
    final featured = newest.take(5).toList();
    final popular = videos.mostWatched().take(10).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const SizedBox(height: 20),
        AspectRatio(
          // The card is 16:9 inside a page that shows 88% of the width.
          aspectRatio: 16 / 9 / 0.88,
          child: PageView.builder(
            controller: _carousel,
            itemCount: featured.length,
            itemBuilder: (context, index) => _buildFeatured(context, featured[index], newest),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: SmoothPageIndicator(
            controller: _carousel,
            count: featured.length,
            effect: ColorTransitionEffect(
              dotHeight: 7,
              dotWidth: 7,
              activeDotColor: scheme.inversePrimary,
              dotColor: scheme.onBackground.withAlpha(100),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (popular.isNotEmpty) ...[
          Divider(height: 1, color: scheme.secondary),
          SectionHeading(I18n.get("most_watched"),
              actionLabel: I18n.get("see_all"), onAction: () => _tabs.animateTo(_TAB_VIDEOS)),
          VideoShelf(popular),
        ],
        Divider(height: 1, indent: 16, endIndent: 16, color: scheme.secondary),
        SectionHeading(I18n.get("all_resources")),
        ListTile(
          leading: const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xffcfa258),
            child: Icon(Icons.smart_display, color: Colors.white),
          ),
          title: Text(I18n.get("videos"), style: TextStyle(fontSize: 17, color: scheme.onPrimary)),
          subtitle: Text(I18n.get("videos_description"), style: TextStyle(color: scheme.onBackground)),
          onTap: () => _tabs.animateTo(_TAB_VIDEOS),
        ),
      ],
    );
  }

  Widget _buildFeatured(BuildContext context, Video video, List<Video> playlist) {
    const shadow = [Shadow(blurRadius: 4, color: Colors.black54)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () => openVideo(context, video, playlist),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(fit: StackFit.expand, children: [
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(width: 640, child: VideoThumbnail(video, large: true, radius: 0)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.3, 0.75],
                  colors: [Color(0x00000000), Color(0xe6000000)],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white, shadows: shadow)),
                if (video.duration.isNotEmpty)
                  Text(video.duration,
                      style: const TextStyle(fontSize: 13, color: Colors.white70, shadows: shadow)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  // TODO: remove duplication from TodayScreen
  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  // TODO: remove duplication from TodayScreen
  Widget _buildError(BuildContext context, Object error, IconName iconName) {
    var errorMessage = I18n.get("try_again_later")
        + "\n\nError:\n"
        + error.toString()
        + "\n\nException Details:\n"
        + exceptionToString(error);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              PariyattiIcons.get(iconName),
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          Text(
            errorMessage,
            style: TextStyle(
              inherit: true,
              color: Theme.of(context).colorScheme.onError,
              fontSize: 16.0,
            ),
          )
        ],
      ),
    );
  }

  String exceptionToString(Object error) {
    if (error is NoSuchMethodError) {
      return error.toString();
    }
    var exception = (error as Exception);
    if (exception.runtimeType is MissingRequiredKeysException)
    {
      var mrke = (exception as MissingRequiredKeysException);
      var s = mrke.missingKeys.toString() + " from "
          + mrke.message;
      return s;
    } else {
      return exception.toString();
    }
  }
}

