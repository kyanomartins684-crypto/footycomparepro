Icon design source for FootyComparePro.

- `icon_1024.png` — 1024×1024 preview of the layered icon
- `IconDesign.md` — layer notes, colours, and Icon Composer settings

This folder is design source. The layered icon is wired into the Mac target
through `Resources/AppIcon.icon` and `INFOPLIST_KEY_CFBundleIconFile`.
The old 1024 PNG asset-catalog assets remain in `Assets.xcassets` as a
fallback for older macOS releases.
