# OS Support and Dependency Pinning

## Context

The app runs on iOS and Android devices of many ages, and is built by volunteers and by CI. Supporting old OS releases costs effort; dropping them strands users. Unpinned toolchains and dependencies have broken release builds without any change to our code.

## Decision

1. **OS support.** Support iOS and Android releases as old as the toolchain allows, but no older:
   - We must support every OS release that [endoflife.date](https://endoflife.date) lists as receiving security updates ([iOS](https://endoflife.date/ios), [Android](https://endoflife.date/android)).
   - We may support older, end-of-life releases while it costs nothing. We will not work around a tool, library or platform to keep an end-of-life release working.
2. **Dependencies.** Newer Flutter releases and up-to-date dependencies are preferred, but every build uses pinned versions and respects those pins:
   - Toolchain versions (Flutter, JDK, Xcode, CocoaPods, Gradle, AGP, Kotlin) are pinned in `mise.toml`, `codemagic.yaml` and the Gradle files.
   - Lock files (such as `pubspec.lock`, `Podfile.lock` and `Package.resolved`) are committed, and CI does not regenerate them.
3. **Upgrades are explicit.** Upgrading dependencies is a deliberate piece of work in its own change, unless an upgrade is required to fix a bug or add a feature.

## Status

Accepted.

## Consequences

1. Minimum OS versions only rise when a security-supported floor or our toolchain forces them up. Each rise is a deliberate change.
2. Builds are reproducible: the same commit builds the same app locally and in CI.
3. Someone must schedule upgrades. Pins do not update themselves, so falling behind is a choice we must revisit.

