import 'package:flutter/material.dart';
import 'package:patta/app/I18n.dart';
import 'package:patta/app/app_constants.dart';
import 'package:patta/app/preferences.dart';
import 'package:patta/app/style.dart';
import 'package:patta/app/url_launcher.dart';

/// Cards the app adds to the Today feed itself; nothing here comes from Kosa.
class Promo {
  final String key;
  final Widget? leading;
  final String url;
  final bool dismissible;

  const Promo(this.key, this.url, {this.leading, this.dismissible = true});

  String get _preferenceKey => "PROMO_DISMISSED_$key";
  bool get isVisible => !dismissible || Preferences.getBool(_preferenceKey) != true;
  void dismiss() => Preferences.setBool(_preferenceKey, true);

  static const newsletter = Promo("newsletter", AppConstants.NEWSLETTER_URL);
  static const facebook = Promo("facebook", AppConstants.FACEBOOK_URL,
      leading: Icon(Icons.facebook, size: 56, color: Color(0xff1b5aa6)));
  static const donate = Promo("donate", AppConstants.DONATE_URL,
      leading: _DonateHeart(), dismissible: false);

  /// In feed order: one goes after each of the first days of cards.
  static const all = [newsletter, donate, facebook];
}

class _DonateHeart extends StatelessWidget {
  const _DonateHeart();

  @override
  Widget build(BuildContext context) {
    return const Stack(alignment: Alignment.center, children: [
      Icon(Icons.favorite, size: 56, color: Color(0xffcfa258)),
      Icon(Icons.attach_money, size: 28, color: Colors.white),
    ]);
  }
}

class PromoCard extends StatelessWidget {
  final Promo promo;
  final VoidCallback onDismissed;

  const PromoCard(this.promo, {required this.onDismissed, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = I18n.get("promo_${promo.key}_body");
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Card(
        elevation: 2.0,
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(I18n.get("promo_${promo.key}_header").toUpperCase(),
                      style: sanSerifFont(context: context, fontSize: 14.0, color: scheme.onBackground)),
                ),
              ),
              if (promo.dismissible)
                IconButton(
                  tooltip: I18n.get("dismiss"),
                  icon: Icon(Icons.cancel, color: scheme.onBackground),
                  onPressed: () {
                    promo.dismiss();
                    onDismissed();
                  },
                ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(children: [
                if (promo.leading != null) ...[promo.leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Text(I18n.get("promo_${promo.key}_title"),
                      style: sanSerifFont(context: context, fontSize: 20.0)
                          .copyWith(fontWeight: FontWeight.bold)),
                ),
              ]),
            ),
            if (body != "-")
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                child: Text(body,
                    style: sanSerifFont(context: context, fontSize: 15.0, color: scheme.onBackground)),
              ),
            Material(
              color: scheme.secondary,
              child: InkWell(
                onTap: tryLaunchUrl(promo.url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  child: Text(I18n.get("promo_${promo.key}_action"),
                      textAlign: TextAlign.center,
                      style: sanSerifFont(context: context, fontSize: 15.0, color: scheme.onSecondary)
                          .copyWith(fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
