# FootyComparePro — working notes

Last update: 2026-12-29

## Done
- Light/dark theme with adaptive colors; FM-style dark cards, stat tiles, panels.
- Team vs Team screen (computed only from bundled clubs.json + players.json).
- Per-90 support: `Player.seasonMinutes/seasonGoals/seasonAssists` (optional) and `Per90Stats`. The bundled data has no minutes, goals or assists, so the panel shows an honest note.
- Compare screen: FM stat tiles, overlay radar chart, comparison chart, stats table, per-90 panel.
- Career mode: seasonal growth (young improve, 31+ decline), overall before/after per season, season history panel.
- Manager mode: season history records, career summary, End Career button.
- Tutorial: added Team vs Team and Per-90 pages (6 pages).
- iOS/iPad target `FootyCompareProiOS` in `project.yml` (deployment 17.0, device family 1,2). Regenerate with `xcodegen generate` after project.yml edits.
- Cross-platform helpers in `Utilities/PlatformCompat.swift`.
- App icon: added iOS 1024 entry to `Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`.

## Build commands
- Mac: `xcodebuild -project FootyComparePro.xcodeproj -scheme FootyComparePro -configuration Debug -destination 'platform=macOS,arch=x86_64' -derivedDataPath /tmp/fcp-dd build`
- iOS: `xcodebuild -project FootyComparePro.xcodeproj -scheme FootyCompareProiOS -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath /tmp/fcp-dd-ios CODE_SIGNING_ALLOWED=NO build`
- Tests: add `test` instead of `build` on the Mac scheme.

## Still open
- Real per-90 numbers need minutes/goals/assists in the player data set.
- iOS/iPad screens were not visually checked on a simulator or device.
- Manager/Career modes are simulated and labelled as such.
