import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/model/VideoList.dart';
import 'package:patta/ui/screens/library/video_widgets.dart';

/// Shelves of new and popular videos, then every video by title or by date.
class AllVideosTab extends StatefulWidget {
  final VideoList videos;
  final VoidCallback onSearch;

  /// Height of the collapsed page header, which covers the top of this tab.
  final double headerHeight;

  const AllVideosTab(this.videos, {required this.onSearch, required this.headerHeight, Key? key})
      : super(key: key);

  @override
  State<AllVideosTab> createState() => _AllVideosTabState();
}

class _AllVideosTabState extends State<AllVideosTab> {
  static const _LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ#";
  static const _RAIL_WIDTH = 28.0;

  final _shelvesKey = GlobalKey();
  bool _sortByTitle = true;
  bool _railVisible = false;

  late final _newest = widget.videos.newest().take(10).toList();
  late final _mostWatched = widget.videos.mostWatched().take(10).toList();
  late final _byTitle = widget.videos.byTitle();
  late final _byDate = widget.videos.byDate();

  List<VideoSection> get _sections => _sortByTitle ? _byTitle : _byDate;

  // Rows have a fixed height so the letters can jump straight to a section.
  double get _textScale => MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
  double get _headingHeight => 40 * _textScale;
  double get _rowHeight => 16 + 56 * _textScale;

  double get _listStart {
    final shelves = _shelvesKey.currentContext?.findRenderObject() as RenderSliver?;
    return shelves?.geometry?.scrollExtent ?? 0;
  }

  void _jumpTo(BuildContext context, String letter) {
    var offset = _listStart;
    for (final section in _byTitle) {
      // A letter with no videos goes to the next one that has some.
      if (_LETTERS.indexOf(section.title) >= _LETTERS.indexOf(letter)) break;
      offset += _headingHeight + section.videos.length * _rowHeight;
    }
    final controller = PrimaryScrollController.of(context);
    controller.jumpTo(min(offset - widget.headerHeight, controller.position.maxScrollExtent));
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;
    final visible = notification.metrics.pixels > _listStart - widget.headerHeight - 120;
    if (visible != _railVisible) setState(() => _railVisible = visible);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final playlist = [for (final section in _sections) ...section.videos];
    return Stack(children: [
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          primary: true,
          slivers: [
            SliverToBoxAdapter(key: _shelvesKey, child: _buildShelves(scheme)),
            for (final section in _sections) ...[
              SliverToBoxAdapter(
                child: Container(
                  height: _headingHeight,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(section.title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: scheme.onPrimary)),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(right: _sortByTitle ? _RAIL_WIDTH - 8 : 0),
                sliver: SliverFixedExtentList.builder(
                  itemExtent: _rowHeight,
                  itemCount: section.videos.length,
                  itemBuilder: (context, index) {
                    final video = section.videos[index];
                    return VideoRow(video, onTap: () => openVideo(context, video, playlist));
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      if (_sortByTitle && _railVisible)
        Positioned(right: 0, top: widget.headerHeight + 4, bottom: 4, child: _buildRail(scheme)),
    ]);
  }

  Widget _buildShelves(ColorScheme scheme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeading(I18n.get("recently_added")),
      VideoShelf(_newest),
      if (_mostWatched.isNotEmpty) ...[
        Divider(height: 1, indent: 16, endIndent: 16, color: scheme.secondary),
        SectionHeading(I18n.get("most_watched")),
        VideoShelf(_mostWatched),
      ],
      Divider(height: 1, indent: 16, endIndent: 16, color: scheme.secondary),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
        child: Row(children: [
          Expanded(
              child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(I18n.get("all_videos"),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: scheme.onPrimary)),
            PopupMenuButton<bool>(
              tooltip: I18n.get("sort"),
              color: scheme.surface,
              onSelected: (byTitle) => setState(() => _sortByTitle = byTitle),
              itemBuilder: (_) => [
                for (final byTitle in [true, false])
                  CheckedPopupMenuItem(
                    value: byTitle,
                    checked: byTitle == _sortByTitle,
                    child: Text(I18n.get(byTitle ? "by_title" : "by_date"),
                        style: TextStyle(color: scheme.onSurface)),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.filter_alt, size: 20, color: scheme.inversePrimary),
                  const SizedBox(width: 2),
                  Text(I18n.get(_sortByTitle ? "by_title" : "by_date"),
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: scheme.inversePrimary)),
                ]),
              ),
            ),
          ])),
          IconButton(
            tooltip: I18n.get("search"),
            icon: Icon(Icons.search, color: scheme.inversePrimary),
            onPressed: widget.onSearch,
          ),
        ]),
      ),
    ]);
  }

  Widget _buildRail(ColorScheme scheme) {
    return LayoutBuilder(builder: (context, constraints) {
      final letterHeight = (constraints.maxHeight / _LETTERS.length).clamp(0.0, 18.0);
      void select(Offset position) {
        final index = (position.dy / letterHeight).floor().clamp(0, _LETTERS.length - 1);
        _jumpTo(context, _LETTERS[index]);
      }

      return Align(
        widthFactor: 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => select(details.localPosition),
          onVerticalDragUpdate: (details) => select(details.localPosition),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final letter in _LETTERS.split(''))
              SizedBox(
                width: _RAIL_WIDTH,
                height: letterHeight,
                child: FittedBox(
                  child: Text(letter,
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.inversePrimary)),
                ),
              ),
          ]),
        ),
      );
    });
  }
}
