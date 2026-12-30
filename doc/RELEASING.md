# Releasing the Pariyatti Mobile App

Codemagic builds the app on every push to `master` and on every tag push (see `codemagic.yaml`). Each build uploads the Android app to the Google Play internal testing track and the iOS app to TestFlight, then emails app-alerts@pariyatti.org. Version numbers are `1.0.<build number>`, where the build number is Codemagic's.

Only internal testers get these builds: the internal testing track on Google Play, and the "Staff and Volunteers" group on TestFlight. To join, ask the [Project Manager/Site Reliability Engineer](https://pariyatti.app/contributors.html), giving the Google Play or Apple App Store email address you want added.

## Before Releasing

Test the build you are about to release (from TestFlight and the internal testing track) on both a real iPhone and a real Android phone:

- **Minor changes**, such as small fixes or text changes: run the [smoke test](test/smoke.md).
- **Larger changes**, such as large bug fixes, new features or dependency upgrades: run the [acceptance test](test/acceptance.md).

Don't promote a build that fails its test.

## Android

### Android Overview

The Google Play Console offers four tracks: internal testing, closed testing, open testing and production. We only use two:

1. Internal Testing
1. Production

Internal testing allows up to 100 testers. Any volunteer who wants to test the app before it reaches production can ask to join the internal testers.

### Android App release steps

1. Log in to the Codemagic console and check that `app-release.aab` was submitted to the internal track for the app version you want to release.
![CodeMagic Android internal track status](img/release/android/android-1-codemagic-publish.png)

1. In the Google Play Console, confirm that the release is in internal testing.
![Play console version confirmation](img/release/android/android-2-google-play-console-1-internal-testing.png)

1. Promote it directly to a production release.
![Play console production release](img/release/android/android-2-google-play-console-6-create-production-release.png)

1. Check the release notes and submit for review. Approval and publication can take from a few hours to 1-2 days.
![Play console review release notes](img/release/android/android-2-google-play-console-7-production-release-notes.png)

1. Follow the review's status in the Production tab.
![Play console follow status of release](img/release/android/android-2-google-play-console-8-release-review.png)

## iOS

### iOS Overview

App Store Connect has two tracks:

1. TestFlight
1. Production Release

Testers need an invitation, and must install the TestFlight app on their iPhone to get TestFlight builds.

### iOS App release steps

1. Log in to App Store Connect.

1. TestFlight: Codemagic adds each build to the "Staff and Volunteers" group automatically. Check that the version you want to release is there; if it isn't, add it to the group by hand. Then let the internal communication thread know the build is ready to test.

![App Store Connect Release TestFlight](img/release/ios/ios-1-appstore-connect-1-testflight.png)

1. To change who is in the group, open it under "Internal Testing". It lists the current members and the version each of them is running.

![App Store Connect TestFlight Groups](img/release/ios/ios-1-appstore-connect-2-grouplist.png)

1. Production release: open the "App Store" tab, click the + (plus) icon beside the iOS app, and enter the version number from Codemagic (`1.0.<build number>`).

![App Store Connect New Production Release](img/release/ios/ios-1-appstore-connect-3-new-release.png)

1. Add the release notes. They are usually the same as Android's, unless the release fixes something on one platform only.

![App Store Connect Production Release Notes](img/release/ios/ios-1-appstore-connect-4-whats-new.png)

1. Select the build in the "Build" section.

![App Store Connect Production Release Select Version](img/release/ios/ios-1-appstore-connect-5-select-build.png)

![App Store Connect Production Release Select Build](img/release/ios/ios-1-appstore-connect-6-add-build.png)

1. Choose automatic release to all users, the simplest option.

![App Store Connect Production Release Automatic](img/release/ios/ios-1-appstore-connect-7-automatic-release.png)

1. Check the release information, then click "Add for Review".

![App Store Connect Production Add to Review Queue](img/release/ios/ios-1-appstore-connect-8-add-for-review.png)

1. Confirm with "Submit to App Review".

![App Store Connect Production Submit Review](img/release/ios/ios-1-appstore-connect-9-confirm-submission.png)

Both stores usually approve a release within a few hours and email us when it is live, so watch for those emails. Thank you!
