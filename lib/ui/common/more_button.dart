import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';

class MoreAction {
  final String label;
  final IconData icon;
  final VoidCallback onSelected;

  const MoreAction(this.label, this.icon, this.onSelected);
}

/// The "•••" button in a card footer.
class MoreButton extends StatelessWidget {
  final List<MoreAction> actions;

  const MoreButton(this.actions, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: PopupMenuButton<MoreAction>(
        tooltip: I18n.get("more"),
        icon: Icon(Icons.more_horiz, color: scheme.onSecondary),
        color: scheme.surface,
        onSelected: (action) => action.onSelected(),
        itemBuilder: (context) => [
          for (final action in actions)
            PopupMenuItem(
              value: action,
              child: Row(children: [
                Icon(action.icon, size: 20, color: scheme.onSecondary),
                const SizedBox(width: 12),
                Flexible(child: Text(action.label, style: TextStyle(color: scheme.onSurface))),
              ]),
            ),
        ],
      ),
    );
  }
}
