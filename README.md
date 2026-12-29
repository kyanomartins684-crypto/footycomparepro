# FootyComparePro

## What it is

FootyComparePro is a native SwiftUI app for football scouting, player comparison and squad planning. It runs on Mac, iPhone and iPad. It works offline. It uses SwiftUI, SwiftData, StoreKit 2 and Swift Charts. All players, clubs and leagues are fictional.

## Features

- **Player database:** 69 bundled players, 15 clubs and 6 leagues. The data comes from JSON files in `Resources/`. There is no fake data.
- **Search and filters:** search by name, filter by position, club, league and rating, sort, and switch between grid and list view.
- **Player profile:** attributes, radar chart and scouting insights.
- **Compare:** Football Manager style stat tiles, overlay radar chart, comparison chart, stats table and player images. You can save comparisons.
- **Per-90 stats:** the app computes per-90 numbers when a player has minutes, goals and assists in the data. The bundled data does not have these fields yet, so the panel shows a note instead of made-up numbers.
- **Team vs Team:** pick two clubs and compare them. All numbers come from the bundled clubs and players.
- **Favorites and Squad Builder:** five formations, chemistry and position warnings.
- **Create My Player career mode:** make your own player, play seasons, and grow or decline with age. A season history shows overall before and after each season. This mode is simulated and labelled as such.
- **Manager mode:** manage a club through seasons. The app keeps a season history, a career summary and a best finish. This mode is simulated and labelled as such.
- **Skeleton loading:** screens show placeholder cards while data loads.
- **Short tutorial:** six pages explain the main screens, shown on first launch.
- **Light and dark theme:** adaptive colors and accent color choice.
- **Custom player editor:** Pro feature.
- **Export:** text and CSV export (Pro).
- **Subscription:** StoreKit 2 paywall with purchase, restore and cached entitlements.
- **Settings:** appearance, accent color, data reset, legal pages and help.

## Free and Pro limits

- Free: 5 comparisons per day, 3 saved comparisons, 1 squad.
- Pro: unlimited comparisons and squads, custom player editor, advanced insights, all exports and no ads.
- In Debug builds, Settings > Subscription has a "Unlock Pro for local testing" switch. It simulates Pro without a purchase. It is not in Release builds.

## Requirements

- macOS 14 Sonoma or newer for the Mac app.
- iOS or iPadOS 17 or newer for the iPhone and iPad app.
- Xcode 15 or newer. Tested with Xcode 26.3.
- XcodeGen (`brew install xcodegen`) only if you change source files or `project.yml`.
- No Apple Developer account is needed to build and run on a simulator. A free or paid Apple account is needed to run on a real iPhone or iPad.
- An Apple Developer account is needed to sign a release and to use real store products.

## Download

There is no download link yet. No signed build is attached to the releases.

1. Go to the [Releases](../../releases) page.
2. If a release has a file, download it.
3. For now, build the app from source. See the next section.

## Build

The Xcode project is generated from `project.yml` with XcodeGen. After you add or remove source files, run `xcodegen generate` in this folder.

### Mac

```bash
cd /path/to/FootyComparePro
xcodebuild -project FootyComparePro.xcodeproj -scheme FootyComparePro \
  -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath /tmp/fcp-dd build
```

Run the tests:

```bash
xcodebuild -project FootyComparePro.xcodeproj -scheme FootyComparePro \
  -destination 'platform=macOS' -derivedDataPath /tmp/fcp-dd test
```

### iPhone and iPad

Build for a device without signing:

```bash
cd /path/to/FootyComparePro
xcodebuild -project FootyComparePro.xcodeproj -scheme FootyCompareProiOS \
  -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/fcp-dd-ios CODE_SIGNING_ALLOWED=NO build
```

To run on a simulator, open the project in Xcode, choose the `FootyCompareProiOS` scheme, pick an iPhone or iPad simulator and press ⌘R. To run on a real device, select your Apple Developer team under Signing & Capabilities.

The app target is `FootyCompareProiOS`. It uses the bundle ID `com.kyanomartins.footycomparepro` and supports iPhone and iPad. Change the bundle ID if it is not available to you.

## Troubleshooting

- **`xcodegen: command not found`:** install XcodeGen with `brew install xcodegen`.
- **The project is out of date after adding files:** run `xcodegen generate` in the project folder.
- **Signing error on a device:** select your Apple Developer team under Signing & Capabilities, or add `CODE_SIGNING_ALLOWED=NO` for a build-only check.
- **The build is slow or stops:** close other Xcode jobs. The first build compiles more files.
- **Per-90 panel shows a note instead of numbers:** this is correct. The bundled player data has no minutes, goals or assists.
- **Store products do not load:** the local test setup uses `FootyComparePro.storekit` in the scheme. Real store products need an App Store Connect record. See the list below.
- **Blank screen or wrong layout on iPhone:** screens were not checked on a simulator or device yet. Report what you see.

## What still needs an Apple Developer account or real store products

1. **Signing:** select your Apple Developer team in Xcode under Signing & Capabilities. Set your own bundle ID if `com.kyanomartins.footycomparepro` is not available.
2. **App Store Connect products:** create two auto-renewable subscriptions in the group `pro`:
   - `com.kyanomartins.footycomparepro.monthly`
   - `com.kyanomartins.footycomparepro.yearly`

   Set real prices. The IDs are in `Models/SubscriptionPlan.swift`.
3. **Local StoreKit testing:** the scheme uses `FootyComparePro.storekit` (monthly $4.99, yearly $29.99). You can test buying, cancelling and restoring in Xcode without an Apple Developer account.
4. **App Store Connect record:** add the app record, screenshots, description, privacy details ("Data not collected") and age rating.
5. **Hosted legal pages:** Apple asks for a public privacy policy URL and terms URL. The full text is in the app (Settings > About), but you still need to host those pages and put the URLs in `Utilities/Constants.swift`.
6. **App icon:** a layered `AppIcon.icon` is wired into the Mac target (`Resources/AppIcon.icon`, `INFOPLIST_KEY_CFBundleIconFile: AppIcon.icon`). The old 1024 design in `Resources/IconDesign` and `Assets.xcassets` stays as a fallback for older macOS releases and as the iOS icon. Replace the layers in Icon Composer with final artwork before release.
7. **App Review:** in-app review prompts call StoreKit's review API. They do nothing outside a real App Store build.
8. **Notarization:** for distribution outside the Mac App Store, archive, notarize and staple the app with your Developer ID.

## Project layout

- `App/` app entry, dependency container, app state, main window
- `Models/` player, club, league, comparison, subscription, theme, career and manager models
- `Persistence/` SwiftData records
- `Services/` data loading, comparison scoring, favorites, usage limits, exports, StoreKit, team comparison
- `ViewModels/` observable view models
- `Views/` SwiftUI screens (Home, Compare, Team Compare, Favorites, Squad Builder, Career, Manager, Custom Players, Settings, Paywall, Tutorial)
- `Resources/` JSON database, asset catalog, app icon
- `Tests/` XCTest suite
- `Utilities/` helpers, including cross-platform helpers in `PlatformCompat.swift`
- `project.yml` XcodeGen spec for the Mac target, the iOS target and the tests
- `FootyComparePro.entitlements` App Sandbox and user-selected file read and write
- `FootyComparePro.storekit` local StoreKit test configuration

The old `Package.swift` is only a command-line helper for type checks. The Xcode project is the real app target.

## Credits

- Built by Kyano Martins Guddens.
- App and data: original work by the author. All players, clubs and leagues are fictional.
- Frameworks: SwiftUI, SwiftData, StoreKit 2 and Swift Charts from Apple.
- Project generation: XcodeGen.

## Changelog

### 1.0.0

- First public release.
- Added light and dark theme with adaptive colors.
- Added Football Manager 26 style UI: stat tiles, cards and panels.
- Added Team vs Team screen, computed from bundled clubs and players.
- Added per-90 stat support. Shows an honest note when data is missing.
- Added a new Compare screen with tiles, radar chart, chart, table and per-90 panel.
- Added Create My Player career mode with age growth, decline and season history.
- Added Manager mode with season records, career summary and End Career.
- Added skeleton loading and a six-page tutorial.
- Added iPhone and iPad target `FootyCompareProiOS` (iOS/iPadOS 17 or newer).

## Legal and contact

Kyano Martins Guddens
Hengelo Straat 116, Almere, Netherlands
kyanomartins684@gmail.com
