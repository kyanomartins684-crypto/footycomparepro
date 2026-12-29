# FootyComparePro icon design

One layered icon, 1024×1024, flat style, no text, no rounded corners baked in,
no shadow, no glass. Layers are stacked back to front.

## Layers

### 1. Background
- Radial gradient, center at (512, 573)
- Inner: navy blue `RGB(20, 48, 120)`
- Outer: near-black blue `RGB(8, 14, 40)`
- Radial falloff reaches full outer color at radius = 72% of canvas

### 2. Mid layer — football (soccer ball)
- Center: (512, 562), radius 300
- Base shading: vertical ramp, brightest at top, darker toward edges and bottom
  - light value `RGB(170, 182, 196)` at center-top
  - 35% darker at the silhouette edge
- Soft highlight at top-left, opacity ~13% white, radial falloff with the ball radius

#### Pentagon panel outlines (line art, not filled)
- Central pentagon, center (512, 562), radius 55, outline `RGB(20, 25, 45)`, width 5
- Central pentagon fill, radius 51, `RGB(30, 35, 60)` at ~25% opacity
- Five surrounding pentagons on a ring of radius 120 around the ball center,
  offset by +0.2 rad, each radius 42, same outline, width 4

### 3. Foreground — gold crown accent
- Center: (512, ball top − 110) = (512, 152)
- Shape: wide gold crown with a band at the base
- Crown body fill: `RGB(210, 170, 40)`
- Crown outline: `RGB(150, 110, 15)`, width 3
- Base band fill: `RGB(180, 140, 30)`
- Base band outline: `RGB(140, 95, 10)`, width 2
- Small highlight on the top tip: `RGB(255, 240, 170)` at ~35% opacity

### 4. Frame ring
- Soft outer ring at canvas center (512, 512), radius 512
- Color `RGB(130, 160, 210)`, ~12% opacity
- Purpose: a very subtle edge presence; keep it subtle so the icon still reads as flat

## Colours and theme

Keep the app's existing theme:
- Blue family for background and ball shading: cool blue accent
- Gold family for the crown: matches `AppTheme.accentGold`
- Dark outline on the ball and crown: deep navy

Light appearance: blue tones stay readable; gold stays warm.
Dark appearance: the same values work because the icon is mostly dark already.

## Icon Composer settings (when you load AppIcon.icon)

- Canvas: 1024×1024
- Build three layers in this order:
  - Background layer: the radial-gradient background
  - Mid layer: the football sphere + panel lines + highlight
  - Foreground layer: the gold crown
- Looks to author:
  - Default look: full color as above
  - Dark look: same artwork, verify the gold and blue still read; keep the same artwork
  - Tinted look: provide a tinted variant where the blue tones shift to a more saturated blue and the gold stays the same; keep the same geometry

If Icon Composer asks for separate files per look, export each look with the same layers and same geometry, only changing colour treatment for the Dark and Tinted variants. Do not change layout.

## Where the source is

- `Resources/IconDesign/icon_1024.png` — the flat 1024×1024 preview PNG
- `Resources/IconDesign/IconDesign.md` — this file

The layered package is at `Resources/AppIcon.icon`, wired into the Mac target through
`INFOPLIST_KEY_CFBundleIconFile: AppIcon.icon`. The old 1024 PNG asset-catalog assets
are still in `Assets.xcassets` and remain the fallback for older macOS releases.

Do not bake rounded corners into the PNG. macOS applies a rounded mask at the system level for the Dock and Finder, so the source should stay square.
