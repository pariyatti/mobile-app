import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/app_themes.dart';

/// Shows [child] up to [collapsedHeight], fading out the rest, until it is
/// tapped. The child is always laid out at its full height, so a
/// RepaintBoundary inside it can still be captured whole for sharing.
class FadingTextBox extends StatefulWidget {
  final Widget child;
  final bool expanded;
  final VoidCallback onExpand;
  final double collapsedHeight;

  const FadingTextBox({
    required this.child,
    required this.expanded,
    required this.onExpand,
    this.collapsedHeight = 220,
    Key? key,
  }) : super(key: key);

  @override
  State<FadingTextBox> createState() => _FadingTextBoxState();
}

class _FadingTextBoxState extends State<FadingTextBox> {
  bool _overflows = false;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final collapsed = !widget.expanded && _overflows;
    return Stack(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: widget.expanded ? double.infinity : widget.collapsedHeight),
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              final overflows = notification.metrics.maxScrollExtent > 0;
              if (!widget.expanded && overflows != _overflows) {
                setState(() => _overflows = overflows);
              }
              return true;
            },
            child: SingleChildScrollView(
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              child: widget.child,
            ),
          ),
        ),
        if (collapsed)
          Positioned.fill(
            child: Semantics(
              button: true,
              label: I18n.get("show_all"),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onExpand,
                child: ClipRect(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.35, 0.95],
                              colors: [surface.withAlpha(0), surface],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AppThemes.quoteBackground(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
