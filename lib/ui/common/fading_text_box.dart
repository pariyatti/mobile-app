import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/app_themes.dart';

/// Shows [child] up to [collapsedHeight], fading out the rest, until it is
/// tapped. The child is always laid out at its full height, so a
/// RepaintBoundary inside it can still be captured whole for sharing.
///
/// While collapsed, [text] is drawn over the child: the same words without a
/// background, so that they can fade out in front of the quote mark.
class FadingTextBox extends StatefulWidget {
  final Widget child;
  final Widget text;
  final bool expanded;
  final VoidCallback onExpand;
  final double collapsedHeight;

  const FadingTextBox({
    required this.child,
    required this.text,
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
                      Positioned.fill(child: ColoredBox(color: surface)),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AppThemes.quoteBackground(context),
                      ),
                      Positioned.fill(child: _buildFadingText()),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Only for show: the child underneath has the real text, and a tap expands it.
  Widget _buildFadingText() {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.35, 0.95],
            colors: [Colors.black, Colors.transparent],
          ).createShader(bounds),
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minHeight: 0,
              maxHeight: double.infinity,
              child: widget.text,
            ),
          ),
        ),
      ),
    );
  }
}
