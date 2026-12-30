# Smoke Test

A quick check that the app starts and its main screens work, about 2 minutes
per phone. Run it on a real iPhone and a real Android phone before releasing
a minor change (see [RELEASING.md](../RELEASING.md)). Larger changes need the
[acceptance test](acceptance.md) instead.

## Setup

Install the build you are about to release, as described in the
[acceptance test's setup](acceptance.md#setup).

## Steps

Each step lists what you should see.

1. **Today.** Open the app from the home screen.
   The Today tab shows cards, such as "Daily Words of the Buddha", with no
   error message.
2. **Library.** Open the Library tab.
   Videos are listed, with their thumbnails.
3. **Donate.** Open the Donate tab.
   The Donate screen shows its text and a Donate button.
4. **Settings.** Open the Account tab, then Settings.
   The Settings screen opens, listing Language, Feeds and Theme.

If any step fails, report it as described in the
[acceptance test](acceptance.md#reporting).
