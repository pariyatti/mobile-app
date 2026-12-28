import 'package:flutter/material.dart';
import 'package:patta/local_database/database.dart';
import 'package:patta/local_database/drift_converters.dart' as drift_converters;
import 'package:patta/ui/common/bookmark_icon.dart';
import 'package:patta/model/CardModel.dart';

class BookmarkButton extends StatelessWidget {
  final CardModel data;
  final PariyattiDatabase database;

  const BookmarkButton(this.data, this.database, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: StreamBuilder<bool>(
        stream: database.isCardBookmarked(data.id),
        builder: (context, snapshot) {
          final isBookmarked = (snapshot.hasData && snapshot.data != null);

          final icon = BookmarkIcon(
            isBookmarked: isBookmarked,
            color: Theme.of(context).colorScheme.onSecondary,
            backgroundColor: Theme.of(context).colorScheme.secondary,
          );
          return MaterialButton(
            padding: EdgeInsets.zero,
            child: icon,
            onPressed: () async {
              if (isBookmarked) {
                database.removeCard(data.id);
              } else {
                database.insertCard(drift_converters.toDatabaseCard(
                  data,
                  DateTime.now(),
                ));
              }
            },
          );
        },
      ),
    );
  }
}
