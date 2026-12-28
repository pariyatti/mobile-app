import 'package:flutter/material.dart';

/// A large page title, with an optional small line above it, that scrolls away
/// with the page.
class SliveredView extends StatelessWidget {
  final String title;
  final String? overline;
  final Widget body;
  const SliveredView({
    Key? key,
    required this.title,
    required this.body,
    this.overline,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NotificationListener<OverscrollIndicatorNotification>(
      onNotification: (OverscrollIndicatorNotification overscroll) {
        overscroll.disallowIndicator();
        return false;
      },
      child: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (_, __) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (overline != null)
                        Text(overline!.toUpperCase(),
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: scheme.onBackground)),
                      Text(title,
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimary)),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: body,
        ),
      ),
    );
  }
}
