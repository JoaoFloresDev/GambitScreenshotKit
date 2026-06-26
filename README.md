# GambitScreenshotKit

Render **premium, App Store–ready marketing screenshots** entirely in code — no Figma, no screen recording, no design tool. A pure-SwiftUI package that runs on macOS, composes a marketing scene (atmospheric backdrop + headline + photoreal iPhone frame + your app UI) and writes a pixel-exact PNG at the dimensions Apple requires.

Built for shipping a lot of apps fast. Drop in a recreation of your app's screen, give it a headline, pick a theme, and get the 5 screenshots your App Store listing needs.

```
 ┌─────────────────────────┐
 │   Lock apps in seconds   │   ← styled headline (gradient + glow + underline)
 │                          │
 │     ╭──────────────╮     │
 │     │  9:41    ▟▙   │     │   ← iOS status bar + Dynamic Island
 │     │              │     │
 │     │   your app   │     │   ← your SwiftUI screen, inside a titanium frame
 │     │     UI       │     │
 │     ╰──────────────╯     │
 │  ◖ atmospheric panorama ◗ │   ← procedural blob backdrop (or your own art)
 └─────────────────────────┘
   1320 × 2868 px  →  01.png
```

---

## Why

App Store screenshots are the single highest-leverage conversion surface for an organic app, and redoing them by hand for every app × every locale × every device size is hours of tedium. GambitScreenshotKit turns that into a `swift run`:

- **Deterministic & scriptable** — same input, same pixels. Re-render 9 locales in seconds.
- **Pixel-exact** — output matches Apple's required sizes exactly (6.5" / 6.7" / 6.9" / iPad 13").
- **Faithful to the real app** — you render a recreation of your actual screen, not an art-directed fake. The only marketing-creative surface is the headline.
- **Panorama backdrops** — backgrounds flow continuously across the 5 slots, so the carousel reads as one scene instead of a repeating pattern.
- **Theme-able per brand/niche** — swap the whole color story with one `MarketingTheme`.

---

## Requirements

- **macOS 15+** (rendering uses `ImageRenderer` + AppKit; this is a macOS command-line / SwiftUI rendering tool, not an iOS dependency)
- **Swift 6.0+ / Xcode 16+**

## Installation

Swift Package Manager. Add it to a macOS executable target that holds your per-app screenshot recreations:

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/JoaoFloresDev/GambitScreenshotKit.git", branch: "main")
],
targets: [
    .executableTarget(
        name: "MyAppScreenshots",
        dependencies: ["GambitScreenshotKit"]
    )
]
```

---

## Quick start

A minimal generator that renders one screenshot:

```swift
import SwiftUI
import GambitScreenshotKit

@main
struct MyAppScreenshots {
    @MainActor
    static func main() throws {
        let device: DeviceKind = .iPhone6_9

        let screen = MarketingScreen(
            device: device,
            headline: "Lock apps in seconds",
            highlightWord: "Lock",
            slotIndex: 0,
            totalSlots: 5,
            theme: .deepPurple
        ) {
            // Your app's real screen, recreated in SwiftUI with mock data.
            VStack(spacing: 0) {
                iOSStatusBar()
                MyHomeScreen()          // ← a faithful recreation of your view
                Spacer(minLength: 0)
            }
        }

        let url = URL(fileURLWithPath: "screenshots/en-US/01.png")
        try ScreenshotRenderer.render(screen, size: device.canvasSize, to: url)
        print("✅ wrote \(url.path)")
    }
}
```

Run it:

```bash
swift run MyAppScreenshots
```

You get `screenshots/en-US/01.png` at exactly **1320 × 2868 px** — ready to upload.

---

## Core concepts

### `DeviceKind`

The device / output spec. Each case carries Apple's required pixel canvas, the iPhone-natural point size the inner content is laid out in, bezel width and corner radius.

| Case | Canvas (px) | Inner screen (pt) | App Store slot |
|------|-------------|-------------------|----------------|
| `.iPhone6_5` | 1242 × 2688 | 414 × 896 | `APP_IPHONE_65` |
| `.iPhone6_7` | 1290 × 2796 | 428 × 926 | `APP_IPHONE_67` |
| `.iPhone6_9` | 1320 × 2868 | 440 × 956 | `APP_IPHONE_69` (new submissions) |
| `.iPad13`    | 2064 × 2752 | 1032 × 1376 | `APP_IPAD_PRO_3GEN_129` |

> Use `.iPhone6_9` for a new app's default product page. Match an existing live listing's display type when uploading a PPO experiment (often `.iPhone6_5`).

### `MarketingScreen`

The composite view. It lays out, top to bottom: a styled headline → the device frame (your content inside) → grounding shadow, all over the themed backdrop. Key parameters:

- `headline` / `highlightWord` — the only marketing copy. The highlight word gets an editorial underline.
- `slotIndex` / `totalSlots` — position in the carousel, used to slice the panorama backdrop so slots flow into each other.
- `theme` — a `MarketingTheme` (see below).
- `subheadline` — optional second line.
- `deviceTilt` — degrees of 3D Y-rotation for a dynamic angled device.
- `backgroundOverride` / `midground` / `foreground` — drop in custom art behind the procedural blobs, a mascot peeking from behind the device, or chips/sparkles in front.

### `MarketingTheme`

Controls the entire color story of the backdrop, headline and shadows. Build your own from brand colors, or start from a preset:

| Preset | Look | Good for |
|--------|------|----------|
| `.deepPurple` | Deep violet "iCloud marketing" glow (default) | Vaults, utilities, premium tools |
| `.deepBlue` | Deep-blue brand variant | Primary-blue apps, finance |
| `.clinicalGreen` | Soft whitish-green, black headline, `.multiply` blobs | Health, wellness, medical |

```swift
// Roll your own from a brand palette:
let theme = MarketingTheme(
    baseColor:     Color(red: 0.05, green: 0.10, blue: 0.22),
    blobBright:    Color(red: 0.15, green: 0.35, blue: 0.70),
    blobMid:       Color(red: 0.12, green: 0.28, blue: 0.60),
    blobDeep:      Color(red: 0.08, green: 0.20, blue: 0.48),
    rayLeft:       Color.white.opacity(0.18),
    rayRight:      Color.blue.opacity(0.14),
    highlightGlow: Color.blue.opacity(0.45)
)
```

For **light** themes, set `blobBlendMode: .multiply` and dark `headlineTop` / `headlineBottom` so text stays legible (see how `.clinicalGreen` is built).

### `DeviceFrame`

A photoreal iPhone mockup wrapping your content: titanium-gradient body, rim highlight, antenna line breaks, side hardware buttons (Action / Volume / Power / Camera Control), inner bezel shadow. Used by `MarketingScreen`, but you can use it standalone.

### `iOSStatusBar`

The status bar to put at the top of your inner content — `9:41`, signal / Wi-Fi / battery, and the Dynamic Island. Time defaults to Apple's marketing `9:41`.

### `ScreenshotRenderer`

`render(_ view:size:to:)` — renders any SwiftUI view at exactly `size` pixels (scale 1.0 → 1 point = 1 pixel) and writes a PNG, creating parent directories as needed.

### `Treatment` & `OutputLayout`

Helpers for A/B testing. A `Treatment` is one set of headlines `[locale: [slot1, slot2, …]]` — all other visuals held constant so the headline is the only variable. `OutputLayout` standardizes the on-disk path (`treatment_X/<locale>/<device>/01.png`) that App Store Connect PPO + fastlane expect.

### `AppStoreListingMockup`

Renders the App Store *search-result* layout (search field, app card, three thumbnails, GET button) — a final sanity check to preview how your screenshots read in context before publishing.

---

## How the panorama works

Backgrounds aren't per-screenshot — they're slices of one wide virtual canvas `canvas.width × totalSlots` across. Each `MarketingScreen` paints only its slice (`slotIndex`), positioning the blurred color blobs in global panorama coordinates. Place the 5 rendered PNGs side by side in the App Store carousel and the glow flows continuously from slot 1 into slot 5 — one scene, not five repeats. Pass the correct `slotIndex` / `totalSlots` and it just works.

---

## The Claude Code skill

This repo ships the [`generate-print`](skill/generate-print/SKILL.md) skill — the workflow that drives the kit end to end: pick the 5 screens, source headlines from the app's ASO keywords, render one locale to validate, then render all locales and upload to the App Store default product page via fastlane.

To use it with [Claude Code](https://claude.com/claude-code), symlink it into your skills directory:

```bash
ln -s "$(pwd)/skill/generate-print" ~/.claude/skills/generate-print
```

Then trigger it with `/generate-print` from an iOS app project. It encodes a lot of hard-won lessons (faithful UI recreation, two-pass render, system-token pitfalls). Paths and IDs inside it are placeholders from the author's setup — swap them for yours.

---

## Hard-won lessons baked in

- **Never `.shadow()` a view containing opaque internal elements** (Dynamic Island, dark shapes). `ImageRenderer` bleeds halo artifacts. Use a sibling blurred `RoundedRectangle` behind the device instead — which is exactly what `MarketingScreen` does.
- **System tokens don't render** through macOS `ImageRenderer` — `FamilyActivitySelection`, `MapKit`, live `WidgetKit`. Recreate those layouts with plain SwiftUI + mock data.
- **Push content to the top** of your inner `VStack` with a trailing `Spacer(minLength: 0)`, or short content auto-centers and the status bar visibly drifts down.
- **Match the display type** when uploading a PPO experiment to a live app — a mismatch returns `IMAGE_INCORRECT_DIMENSIONS`.

---

## License

[MIT](LICENSE) © 2026 João Flores · GambitStudio
