import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:patta/api/kosa_api.dart';
import 'package:patta/local_database/database.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/ui/widgets/cards/DateCard.dart';
import 'package:patta/ui/widgets/cards/DohaCard.dart';
import 'package:patta/ui/widgets/cards/EmptyCard.dart';
import 'package:patta/ui/widgets/cards/OverlayInspirationCard.dart';
import 'package:patta/ui/widgets/cards/PaliWordCard.dart';
import 'package:patta/ui/widgets/cards/PromoCard.dart';
import 'package:patta/ui/widgets/cards/StackedInspirationCard.dart';
import 'package:patta/ui/widgets/cards/WordsOfBuddhaCard.dart';
import 'package:patta/ui/common/pariyatti_icons.dart';
import 'package:patta/model/CardModel.dart';
import 'package:patta/model/DateCardModel.dart';
import 'package:patta/model/DohaCardModel.dart';
import 'package:patta/model/OverlayInspirationCardModel.dart';
import 'package:patta/model/PaliWordCardModel.dart';
import 'package:patta/model/StackedInspirationCardModel.dart';
import 'package:patta/model/WordsOfBuddhaCardModel.dart';
import 'package:provider/provider.dart';
import '../../../model/NetworkErrorCardModel.dart';
import '../../../model/TodayFeed.dart';

class TodayScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CardModel>>(
      future: Provider.of<KosaApi>(context).fetchToday(),
      builder: (
        BuildContext context,
        AsyncSnapshot<List<CardModel>> snapshot,
      ) {
        if (snapshot.hasData && snapshot.data != null) {
          if (snapshot.data == null || snapshot.data?.length == 0) {
            return _buildError(context, new Exception("No Today Cards Found."), IconName.today);
          }
          var firstCard = snapshot.data![0];
          if (firstCard is NetworkErrorCardModel) {
            return _buildError(context, new Exception(firstCard.errorMsg), IconName.networkError);
          }
          var feed = TodayFeed.from(snapshot.data!).filter().tagDates();
          return _TodayCards(feed);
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

  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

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

/// The feed, with one of the app's own cards after each of the first days.
class _TodayCards extends StatefulWidget {
  final TodayFeed feed;
  const _TodayCards(this.feed);

  @override
  State<_TodayCards> createState() => _TodayCardsState();
}

class _TodayCardsState extends State<_TodayCards> {
  List<Object> _withPromos() {
    // Each promo has its own place, so dismissing one doesn't bring up the next.
    final promos = [...Promo.all];
    final items = <Object>[];
    for (var i = 0; i < widget.feed.length; i++) {
      final card = widget.feed.get(i);
      if (card is DateCardModel && items.isNotEmpty && promos.isNotEmpty) {
        final promo = promos.removeAt(0);
        if (promo.isVisible) items.add(promo);
      }
      items.add(card);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final items = _withPromos();
    final database = Provider.of<PariyattiDatabase>(context);
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildItem(items[index], database),
    );
  }

  // The keys keep each card's state with it when a promo is dismissed.
  Widget _buildItem(Object item, PariyattiDatabase database) {
    if (item is Promo) {
      return PromoCard(item, key: ValueKey(item.key), onDismissed: () => setState(() {}));
    }
    final card = item as CardModel;
    final key = ValueKey(card.id);
    if (card is DateCardModel) {
      return DateCard(card, database, key: key);
    } else if (card is StackedInspirationCardModel) {
      return StackedInspirationCard(card, database, key: key);
    } else if (card is OverlayInspirationCardModel) {
      return OverlayInspirationCard(card, database, key: key);
    } else if (card is PaliWordCardModel) {
      return PaliWordCard(card, database, key: key);
    } else if (card is WordsOfBuddhaCardModel) {
      return WordsOfBuddhaCard(card, database, key: key);
    } else if (card is DohaCardModel) {
      return DohaCard(card, database, key: key);
    }
    return EmptyCard(card, database, key: key);
  }
}
