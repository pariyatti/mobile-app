import 'package:flutter/material.dart';

/// The row of actions at the bottom of a card. Each button is an [Expanded]
/// (BookmarkButton, ShareButton...) and they are separated by thin dividers.
class CardFooter extends StatelessWidget {
  final List<Widget> buttons;

  const CardFooter(this.buttons, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final children = <Widget>[];
    for (final button in buttons) {
      if (children.isNotEmpty) {
        children.add(VerticalDivider(width: 1, thickness: 1, color: scheme.onSecondary.withAlpha(60)));
      }
      children.add(button);
    }
    return Container(
      color: scheme.secondary,
      height: 48,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}
