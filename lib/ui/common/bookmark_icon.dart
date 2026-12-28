import 'package:flutter/material.dart';
import 'package:patta/ui/common/pariyatti_icons.dart';

/// A bookmark with a star in it: outlined until bookmarked, then filled.
class BookmarkIcon extends StatelessWidget {
  final bool isBookmarked;
  final Color color;
  final Color backgroundColor;

  const BookmarkIcon({
    required this.isBookmarked,
    required this.color,
    required this.backgroundColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(PariyattiIcons.get(isBookmarked ? IconName.bookmarkFilled : IconName.bookmark), color: color),
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Icon(Icons.star, size: 9, color: isBookmarked ? backgroundColor : color),
        ),
      ],
    );
  }
}
