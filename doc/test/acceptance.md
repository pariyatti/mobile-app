# Acceptance Test

A thorough click-through of the whole app, about 15 minutes per phone.
Run it on a real iPhone and a real Android phone before releasing a larger change
(see [RELEASING.md](../RELEASING.md)).

## Setup

- Install the build you are about to release: TestFlight on iOS, the
  Play Store internal testing track on Android.
- To test a local build instead, build against production:
  `flutter run --release --dart-define=BUILD_ENV=production`.
  Without `BUILD_ENV`, the app points at a local development server.
- Turn the sound on.

## Steps

Each step lists what you should see.

1. **Launch.** Open the app from the home screen.
   The Today tab loads cards within a few seconds, with no error message.
2. **Audio.** On a "Daily Words of the Buddha" card, tap play.
   The recitation plays. Tap again and it pauses.
3. **Info.** Tap the info (i) button on the same card.
   The card expands to show its source, e.g. "Dhammapada 2.25".
4. **Bookmark.** Tap the bookmark button.
   The icon fills in.
5. **Share.** Tap the share button.
   The system share sheet opens with an image of the card. Close it.
6. **Scroll.** Scroll down the Today feed.
   Older days appear with their date headings, including a Pāli Word card.
7. **Library.** Open the Library tab, then the first video, and play it.
   The video plays. Go back and the video stops.
8. **Donate.** Open the Donate tab and tap Donate.
   pariyatti.org opens in the browser. Return to the app.
9. **Bookmarks.** Open Account, then Bookmarks.
   The card you bookmarked is listed. Go back (on Android, with the system
   Back button) and you return to Account.
10. **Settings.** Open Account, then Settings, then each of Language, Feeds
    and Theme.
    Each screen opens. Switch to Light Theme: the app turns cream.
    Switch back to System Default.
11. **Offline.** Turn on airplane mode, force-quit the app and reopen it.
    The Today feed loads from the cache, possibly after a few seconds.
    Turn airplane mode off.

## Reporting

Note the phone model, OS version and app version, and which steps failed.
Attach screenshots of failures to the pull request or issue.

## Automating

Agents can drive an Android phone over `adb`: `input tap` and `input keyevent`
to click, `uiautomator dump` to read the screen's labels, `screencap` to take
screenshots, and `dumpsys audio` to confirm that audio or video is playing.
Check that the app is in front (`dumpsys activity activities`) before each tap,
because a step such as Share or Donate can leave it.
