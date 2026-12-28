import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/library_preferences.dart';
import 'package:patta/model/Video.dart';
import 'package:patta/model/VideoList.dart';
import 'package:patta/ui/screens/library/video_widgets.dart';

class VideoSearchScreen extends StatefulWidget {
  final VideoList videos;
  const VideoSearchScreen(this.videos, {Key? key}) : super(key: key);

  @override
  State<VideoSearchScreen> createState() => _VideoSearchScreenState();
}

class _VideoSearchScreenState extends State<VideoSearchScreen> {
  static const _MAX_SUGGESTIONS = 6;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final query = text.trim();
    if (query.isEmpty) return;
    RecentSearches.add(query);
    _controller.text = query;
    _focus.unfocus();
    setState(() => _submitted = true);
  }

  void _edit() => setState(() => _submitted = false);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final query = _controller.text.trim();
    final Widget body;
    if (query.isEmpty) {
      body = _buildRecent(scheme);
    } else if (_submitted) {
      body = _buildResults(scheme, query);
    } else {
      body = _buildSuggestions(scheme, query);
    }
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  cursorColor: scheme.inversePrimary,
                  style: TextStyle(fontSize: 16, color: scheme.onSurface),
                  onChanged: (_) => _edit(),
                  onSubmitted: _submit,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: scheme.onBackground.withAlpha(30),
                    hintText: I18n.get("search_videos_hint"),
                    hintStyle: TextStyle(color: scheme.onBackground),
                    prefixIcon: Icon(Icons.search, color: scheme.onBackground),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: I18n.get("clear"),
                            icon: Icon(Icons.cancel, color: scheme.onBackground),
                            onPressed: () {
                              _controller.clear();
                              _focus.requestFocus();
                              _edit();
                            },
                          ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(I18n.get("close"), style: TextStyle(fontSize: 16, color: scheme.inversePrimary)),
              ),
            ]),
          ),
          Divider(height: 1, color: scheme.secondary),
          Expanded(child: body),
        ]),
      ),
    );
  }

  Widget _buildRecent(ColorScheme scheme) {
    final recent = RecentSearches.all;
    if (recent.isEmpty) return const SizedBox.shrink();
    return ListView(children: [
      SectionHeading(I18n.get("recent"),
          actionLabel: I18n.get("clear"), onAction: () => setState(RecentSearches.clear)),
      for (final query in recent) ...[
        Divider(height: 1, indent: 16, endIndent: 16, color: scheme.secondary),
        ListTile(
          title: Text(query, style: TextStyle(color: scheme.onSurface)),
          onTap: () => _submit(query),
        ),
      ],
    ]);
  }

  Widget _buildSuggestions(ColorScheme scheme, String query) {
    final found = widget.videos.search(query);
    return ListView(children: [
      for (final video in found.take(_MAX_SUGGESTIONS))
        ListTile(
          leading: Icon(Icons.smart_display, color: scheme.onSurface),
          title: _highlight(video.title, query, scheme),
          onTap: () {
            RecentSearches.add(query);
            openVideo(context, video, found);
          },
        ),
      ListTile(
        leading: Icon(Icons.search, color: scheme.onSurface),
        title: Text(query, style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onSurface)),
        onTap: () => _submit(query),
      ),
    ]);
  }

  /// Puts the matched part of the title in bold.
  Widget _highlight(String title, String query, ColorScheme scheme) {
    final style = TextStyle(fontSize: 15, color: scheme.onSurface);
    final match = Video.findInTitle(title, query);
    if (match == null) return Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: style);
    final (start, end) = match;
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: title.substring(0, start)),
        TextSpan(text: title.substring(start, end), style: const TextStyle(fontWeight: FontWeight.bold)),
        TextSpan(text: title.substring(end)),
      ]),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildResults(ColorScheme scheme, String query) {
    final found = widget.videos.search(query);
    if (found.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(I18n.get("no_videos_found"), style: TextStyle(color: scheme.onBackground)),
        ),
      );
    }
    return ListView.separated(
      itemCount: found.length + 1,
      separatorBuilder: (_, __) => Divider(height: 1, indent: 16, endIndent: 16, color: scheme.secondary),
      itemBuilder: (context, index) => index == 0
          ? SectionHeading("${I18n.get("videos")} (${found.length})")
          : VideoRow(found[index - 1], onTap: () => openVideo(context, found[index - 1], found)),
    );
  }
}
