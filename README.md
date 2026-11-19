# אבן דרך — אפליקציית כוננים ל-iOS

Native SwiftUI app for Yahpaz responders. Same Supabase backend as [yahpz.com](https://yahpz.com).

## What it does

- Email + password login (Hebrew RTL, רשומה Field/Command)
- **האירועים שלי** — pending / logged inbox, shift grouping
- **השלמת הפרטים שלי** — vehicle, odometers, route, treatment; draft + complete
- **זמינות**
- **פרופיל** + lifetime stats + forced password change
- Live location sharing, compiled out unless `LIVE_TRACKING` is set (see `project.yml`)

## Distribution

The App Store only. The submission pack is in [store-assets/](store-assets/AUDIT.md); archive,
validate and upload run through `scripts/deploy-xtool.sh` (below).

The Ad Hoc / OTA path (self-hosted `itms-services` installs from yahpz.com) was removed on
29 Oct 2026. Builds already installed that way still carry their own OTA update screen.

**Forced updates.** On launch and on every return to the foreground the app reads
`https://yahpz.com/ios/version.json` (web repo `op-yh-26/public/ios/version.json`). If the
installed build is below `minBuild`, the app shows only the update screen, whose button opens
`appStoreUrl`. **Add `"appStoreUrl": "https://apps.apple.com/app/id6802333227"` to that file once
the app is live**; until then the button opens the App Store app. Raise `minBuild` only when
the App Store already serves that build.

**Optional updates.** Same file: when `latestBuild` is above the installed build (and the
installed build still meets `minBuild`), a strip at the top offers עדכון גרסה / לא עכשיו.
`softMessageHe` sets its text. לא עכשיו hides it until a higher `latestBuild` is published.

## Remote config (texts, colors, switches)

Changed without a new build, in the Supabase table editor: table `app_config` (migration
`op-yh-26/supabase/migrations/20261119120000_app_config.sql`). The app reads it while the
launch spinner shows (2 s cap, then the cached copy) and applies it from the **next cold
start**; a change never repaints a screen someone is using.

| kind | key | value |
|---|---|---|
| `text` | The Hebrew text exactly as the app shows it, e.g. `לפינוי צירים` | `"new text"` |
| `color` | `field.<token>` or `command.<token>` from `App/Theme/Theme.swift`, e.g. `field.accent` | `"#1D4E89"` |
| `flag` | `tab.mine`, `tab.my_shifts`, `tab.contacts`, `tab.events`, `tab.shifts`, `tab.map`, `tab.reports`, `tab.users`, `feature.feedback`, `feature.plateScan` | `false` hides it |

`platform` is `all`, `ios` or `android` (Android does not read the table yet). Every flag is
on without a row, so the build App Review sees is the whole app. A bad value is ignored.

Text routing: `Text("...")`, `Text(string)` and `Button("...")` go through `remoteText`
(`App/API/RemoteConfigStore.swift`). Text built from data (a name, a count) only matches its
final wording, and SwiftUI-formatted interpolations (dates) are not overridable.

Apple limits (guideline 2.5.2 and 2.3.1): this changes data that existing screens read and
never downloads code. Use flags to switch off something that shipped, not to reveal a feature
App Review did not see.

## Build

Requires Xcode 16+ / iOS 17+.

```bash
xcodegen generate
swift test
xcodebuild -scheme Yahpaz -destination 'platform=iOS Simulator,name=iPhone 17' -configuration Debug build
```

Command-line dev builds and the App Store pipeline run through `scripts/deploy-xtool.sh`
(xtool for simulator and device, Xcode for archive / validate / upload). See
[docs/xtool-deploy.md](docs/xtool-deploy.md).

```bash
scripts/deploy-xtool.sh doctor
scripts/deploy-xtool.sh sim              # xtool build → simulator
scripts/deploy-xtool.sh archive --dry-run
```

Bundle ID: `com.yahpz.responder`

## Domain tests

```bash
swift test
```
