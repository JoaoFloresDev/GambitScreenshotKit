---
name: generate-print
description: Render the 5 App Store marketing screenshots for an iOS app and upload them to the default product page via fastlane. Single Treatment A only — no A/B variations. Use for FIRST submission of a new app or refreshing the default product page. Triggered by `/generate-print` or any request to "generate prints / screenshots / capturas / capturas de tela for the App Store".
---

> **Note (public release):** This is the `generate-print` skill from the GambitStudio
> internal toolchain, shared as a reference. Paths like `_GambitStudio/...`, bundle IDs
> (`com.gambitstudio.*`) and the `<YOUR_ASC_*>` placeholders refer to the author's own
> setup — swap them for yours. The skill drives [GambitScreenshotKit](../../README.md)
> to render and upload App Store screenshots via fastlane.

# Generate Print (initial App Store screenshots)

Triggered by the user typing `/generate-print` from the root of an iOS app project.

## Golden rule — be FAITHFUL to the real app

**The point of this skill is to ship App Store screenshots OF THE ACTUAL APP — not a stylised marketing variant of it.** The user installs the app and sees these screens for real. The marketing prints must match.

- **Recreate exactly what the production view renders.** Same components, same grid columns, same tile shape, same nav layout. Open the production `View` files (e.g. `VaultView.swift`, `LockView.swift`, `SettingsView.swift`) and mirror their hierarchy in the `Screens/` recreations.
- **Do NOT invent compact tiles, alternative layouts, or "marketing-friendly" variations** to make content fit. If the production screen has a 3-column folder grid, your recreation has 3 columns — not 4 "because it looks better in print". If the production tile is a square thumbnail with a label below, do not replace it with a horizontal card with a tinted icon.
- **If the content overflows the screen,** show fewer items (e.g. only 2 documents instead of 6), but keep the SAME tile/cell as production. Truncating count is fine; redesigning the cell is not.
- **The only acceptable deviations from production** are technical workarounds for system frameworks that can't render via macOS `ImageRenderer` (PDFKit, MapKit, FamilyActivitySelection, VisionKit camera, WidgetKit live data). For those, build the closest static stand-in that LOOKS like what users see at runtime — not a different design.
- **The headline copy is the only marketing-creative surface.** The screen below it must be the app, not an art-directed version of the app.
- **Mock the DATA, not the UI.** The screenshot tool's job is to populate fake-but-realistic data into the production UI structure — never to redesign elements. If the production folder tile uses `folder.fill` in primary blue with no per-category color, your mock folder uses the same. Only the folder *names* are mocked. Same logic for documents: the tile shape, badge style, favorite indicator, label position all match production exactly — only the thumbnail content underneath is a SwiftUI stand-in for the real PDFKit / UIImage.

When in doubt, open the production `.swift` file and copy its layout structure. Your job is rendering, not redesigning.

## Output

**1 treatment × N locales × 5 screenshots** rendered at iPhone 6.9" (1320×2868) and uploaded to the default App Store product page. No A/B variations — that's `/generate-a-b-test`.

## Decision tree (vs `/generate-a-b-test` and `/generate-a-b-test-based-on-print`)

```
Is the app LIVE on App Store (READY_FOR_SALE)?
├── NO  → /generate-print (THIS SKILL) — single Treatment A, default product page
└── YES → Do you already have device PNGs captured (no SwiftUI recreation needed)?
         ├── YES → /generate-a-b-test-based-on-print — wrap existing PNGs in mockups
         └── NO  → /generate-a-b-test — recreate UI in SwiftUI + PPO experiment
```

All 3 share the same render math + fastlane/ASC upload protocol — only the input source + treatment count differ.

## Step 0a — DO NOT create a separate branch

**Old model (deprecated):** create `poc/screenshots` branch, modify real app FeatureFlags + MockData, never merge back. This caused branch divergence and confusion.

**Current model: stay on whatever branch user is on. All screenshot work happens inside `screenshots-tool/`** — a Swift Package living inside the app folder, which is essentially **a bespoke copy of the app's screens scoped exclusively to screenshot rendering**.

The `screenshots-tool/` package contains:
- `Screens/` — recreations of the 5 marketing screens (with mock data injected)
- `MockData.swift` — curated data for the screenshots
- `MockTheme.swift` — copy of the app's `AppTheme` constants
- `Headlines.swift` — Treatment A copy (3-5 headlines × N locales)

**This is the "copy of the app inside itself"** — no need to fork the real app's production code at all. The `screenshots-tool/` is self-contained, lives on the same branch as production, and never touches `Dispensado/` (or whatever the main app source folder is).

**Forbidden:** modifying real app FeatureFlags, MockDataProvider, UserDefaults seeds, or any production source files solely to make a screenshot render. If you need mock data for a render, **put it in `screenshots-tool/Sources/<App>Screenshots/MockData.swift`** — not in production code.

## Step 0b — Scaffold the per-app screenshots tool (if missing)

If `<App>/screenshots-tool/` does not exist, run the scaffold script first:

```bash
bash <path-to>/_GambitStudio/scripts/scaffold/screenshots-tool.sh \
  --app-name "<AppName>" \
  --bundle-id "com.gambitstudio.<appname>" \
  --target-dir "<absolute path to app folder containing fastlane/>"
```

The scaffold copies `templates/screenshots-tool/` into the target with all `__APP_NAME__` placeholders replaced, drops `upload_ppo.py` into `fastlane/`, and injects the `sync_screenshots_initial` lane into the existing `Fastfile`. After it runs, the user still must:
- Replace the placeholder `Screens/` with bespoke recreations of the real app's screens
- Customize `MockTheme.swift` to match the app's `AppTheme`
- Fill `Resources/Logos/` if screens reference brand assets

## Step 0c — Read production view code BEFORE recreating

**Mandatory: open and read the actual production `View` files for the 5 screens you'll be recreating, BEFORE writing any Swift in `screenshots-tool/Screens/`.** This is the #1 cause of back-and-forth: the assistant invents UI elements (per-category folder colors, abstract tile icons, "marketing" headers) that don't exist in the real app, and the user has to push back through multiple iterations.

For each of the 5 chosen screens, open the production `View` and identify:
- **Tile/cell components**: exact shape, corner radius, background color, badge position, label position. Don't infer — read the SwiftUI directly.
- **Grid configuration**: column count, spacing, item shape (square / aspect ratio).
- **Navigation pattern**: large title vs custom header, back-button label, toolbar items.
- **Data model**: what fields exist on each entity (`Folder`, `DocumentItem`, etc.). Mock these exactly — don't add invented fields like `category` if production doesn't have them.
- **Thumbnail source**: PDFKit-rendered first page, UIImage from photos, AVAsset thumbnail, etc. The screenshot recreation must produce a thumbnail that LOOKS like what that real source produces.

After reading, write the recreation as a literal mirror. The only acceptable deviations are technical workarounds (PDFKit / MapKit / WidgetKit don't render via macOS `ImageRenderer`).

**Anti-patterns this step prevents** (all observed in past sessions):
- ❌ Inventing per-category colors / icons for folders when production uses one icon for all
- ❌ Replacing real document thumbnails with abstract SF Symbol icons on tinted backgrounds
- ❌ Adding "marketing-friendly" hero sections (giant icon + name + subtitle) when production uses a standard nav title
- ❌ Adding fields to mock entities (`category`, `bodyLabel`, `symbol`) that production doesn't model

## Step 1 — Propose the 5 screen list (USER MUST APPROVE)

**Before writing any Swift, present the proposed 5 marketing screens as a short table and wait for user confirmation.** Apple shows ~3 screenshots above the fold on App Store search results — the choice of which 5 screens to render is conversion-critical.

Present in this format:

```
| Slot | Screen                  | Why                                                |
|------|-------------------------|----------------------------------------------------|
| 1    | <Home / main>           | Hero shot — first thing user sees in search        |
| 2    | <Killer feature 1>      | Differentiator that drives install                 |
| 3    | <Killer feature 2>      | Second-most differentiating feature                |
| 4    | <Reassurance / settings>| Privacy / data ownership / customization           |
| 5    | <Onboarding / brand>    | Identity + soft close                              |
```

Adapt the recommended slots to the actual app. Ask: **"Topa essas 5 telas? Quer trocar alguma?"**

Only proceed after explicit `ok` / `sim` / `topa`. If the user wants a different mix, update the proposal and re-confirm.

## Step 2 — Propose the headlines (USER MUST APPROVE)

### Step 2a — Source the ASO keywords FIRST

Before drafting any headline, **read the app's existing ASO metadata** to know which keywords are already paying for organic discovery. Headlines exist to reinforce the same keywords the user is already ranking for — not to introduce orphan vocabulary.

Read whichever of these exist (one or more — apps vary):
- `fastlane/metadata/<locale>/keywords.txt`
- `fastlane/metadata/<locale>/subtitle.txt`
- `fastlane/metadata/<locale>/name.txt`
- `metadata/<locale>.txt` (older GambitStudio convention)

For each target locale, extract the **3–5 highest-intent keywords** from those files. These are the words the headline must echo (in the locale's native language).

If no metadata exists yet (brand-new app), ask the user for the top 3 keywords per locale before proceeding. Don't invent keywords — guesses produce English-leaked copy.

### Step 2b — Draft Treatment A headlines

Now write **only Treatment A** headlines — 5 headlines × N locales — each one anchored to a real keyword from Step 2a. Present them as a table and wait for confirmation:

```
| Slot | Screen     | en-US (kw: lock,privacy)        | pt-BR (kw: travar,proteger)        | es-ES (kw: bloquear,proteger)  |
|------|------------|---------------------------------|------------------------------------|--------------------------------|
| 1    | Home       | Lock apps in seconds            | Trave apps em segundos             | Bloquea apps en segundos       |
| ...  | ...        | ...                             | ...                                | ...                            |
```

Annotate each locale column with the keywords it had to honor — proves Step 2a happened.

**DO:**
- Be **3–5 words** max (longer text shrinks render size AND hurts conversion)
- Be **verb-led** (Lock, Protect, Track, Save, Trave, Proteja, Bloquea) — verbs win over nouns in ASO impressions
- Anchor each headline to ≥1 keyword that already lives in that locale's `keywords.txt` / `subtitle.txt`
- Use **native** locale copy — write directly in pt-BR / es-ES / etc. as if you were a native speaker. Never translate from English
- Pick a `highlight` word that is the keyword itself, so the underline pulls the eye to the ASO term
- **If the app's positioning recently shifted** (e.g. rebranding from "hide" to "protect"), check recent commits and use the NEW positioning, not whatever the old metadata text uses

**DON'T:**
- ❌ Keyword-stuff lists: "Lock, Protect, Secure" — Apple penalises this in headline impressions and it kills conversion
- ❌ Ship English copy in non-English locales — the #1 friction pattern. If you're tempted, re-read Step 2a
- ❌ Use vocabulary not present in the app's own metadata — orphan keywords have zero ASO value
- ❌ Pad to fill the line: "Lock your apps in just a few seconds" loses to "Lock apps in seconds"
- ❌ Mix locales: pt-BR is **not** pt-PT — use Brazilian forms ("você", "trava") not European ("tu", "tranca")

Ask: **"Topa esses textos? Quer ajustar algum?"**

Only proceed after explicit `ok`. If the user revises any line, update `Headlines.swift` and present the corrected table again before rendering.

## Pre-checks (after both validations passed)

1. `screenshots-tool/Package.swift` exists with valid path to `_GambitStudio/packages/GambitScreenshotKit`
2. `Headlines.swift` Treatment A has all slots × all target locales filled (no `TODO` strings in Treatment A — Treatments B/C can stay as TODO since `/generate-print` doesn't use them)
3. `Screens/` recreates the real app's screens — confirm there are NO references to `FamilyActivitySelection`, `MapKit`, `WidgetKit`, or other system tokens that don't render via macOS `ImageRenderer`
4. `MockTheme.swift` matches the app's `AppTheme` colors exactly (verify by reading both)
5. `Resources/Logos/` has any PNG assets the screens reference
6. Required env vars are set: `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_KEY_PATH`
7. **Production-fidelity audit**: read each `Screens/<ScreenName>.swift` side-by-side with its production counterpart. Confirm tile shape, grid columns, badge position, nav style match. Flag any deviation — invented elements are the #1 cause of rework.

If any pre-check fails, stop and tell the user what's missing — do NOT try to render with broken inputs.

## Step 3 — TWO-PASS RENDER (one locale → all locales)

**Mandatory: render and validate ONE locale before rendering all 9.** Re-rendering 9 locales after the user catches a layout issue in en-US wastes 30+ seconds per pass and produces 45 throwaway PNGs. The two-pass pattern is non-negotiable.

### Pass 1 — Single-locale validation render

```swift
// In screenshots-tool/Sources/<App>Screenshots/main.swift, temporarily limit:
let locales = ["en-US"]
// Comment includes: "Temporarily limited to en-US for visual validation —
// restore the full list once the design is approved."
```

```bash
cd "<App>/screenshots-tool"
swift run <App>Screenshots initial
```

Then **show ALL 5 prints to the user** (Read tool on each PNG — display them inline). Don't show 1 and ask if it's OK; show all 5. Each screen has its own potential overflow / layout issue and the user needs to see them all together to give meaningful approval.

Ask: **"Topa esses prints en-US, ou quer ajustar antes de gerar os outros 8 idiomas?"**

Common issues caught at this stage:
- Document tiles with abstract icons instead of realistic content (build doc preview library — see "Document apps" below)
- Per-category folder colors / icons that don't exist in production
- Tile labels truncated by device frame bottom edge (overflow — fix by reducing padding or showing fewer items)
- Headline copy that contradicts the app's current positioning (re-read recent commits)
- ZStack `aspectRatio` not constraining the parent (see HARD-WON LESSONS)

### Pass 2 — Restore full locale set + render

Once the user explicitly approves the en-US pass:

```swift
// Restore in main.swift:
let locales = ["en-US", "pt-BR", "es-ES", "es-MX", "fr-FR", "it", "ja", "ko", "de-DE"]
```

```bash
swift run <App>Screenshots initial
```

Then show 1–2 prints per locale (rotation: en-US, pt-BR, es-ES, ja, de-DE) to confirm localisation rendered correctly — Japanese / Korean character widths can break layouts that are tight in Latin scripts.

Ask one final time: **"Topa subir os 45 PNGs (9 locales × 5 telas) pra App Store Connect?"**

Only after that explicit "topa" → upload.

## Step 4 — Upload to App Store Connect

```bash
LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 \
APP_STORE_CONNECT_KEY_ID="<YOUR_ASC_KEY_ID>" \
APP_STORE_CONNECT_ISSUER_ID="<YOUR_ASC_ISSUER_ID>" \
APP_STORE_CONNECT_KEY_PATH="$HOME/path/to/AuthKey_XXXXXXXXXX.p8" \
fastlane sync_screenshots_initial
```

**Run the upload in the background** (`run_in_background: true` on the Bash tool) — uploads can take 3-8 minutes for 45 PNGs.

## After upload

The screenshots land on the **in-progress version** of the app. The user must:

1. Open App Store Connect → My Apps → [App] → App Store tab
2. Verify the new screenshots are attached to the in-progress version
3. **Verify all ASC review-blocking fields are populated** (see next section — screenshots alone don't unblock review)
4. Submit the version for review when ready

## Sibling concern — ASC review-blocking fields are NOT screenshots

Uploading screenshots gets the visual story onto the listing, but Apple separately blocks review submission until **all of these are populated**. Always remind the user after a successful screenshot upload — and when the app is brand-new, **check these BEFORE running this skill** so the dev doesn't ship into a wall of "Submit for Review" errors:

| Field                              | Where to fill                                     | Automatable?               |
|------------------------------------|---------------------------------------------------|----------------------------|
| Copyright                          | `fastlane/metadata/copyright.txt`                 | ✅ via `fastlane sync_metadata` |
| Primary category                   | `fastlane/metadata/primary_category.txt`          | ✅ via `fastlane sync_metadata` |
| Secondary category                 | `fastlane/metadata/secondary_category.txt`        | ✅ via `fastlane sync_metadata` |
| Age rating                         | `fastlane/metadata/itunes_rating_config.json`     | ✅ via `fastlane sync_metadata` |
| Content rights (third-party)       | ASC web UI → App Information                      | ❌ web UI                  |
| Pricing tier                       | ASC web UI → Pricing and Availability             | ❌ web UI                  |
| App Privacy questionnaire          | ASC web UI → App Privacy                          | ❌ web UI                  |
| iPad 13" screenshots (if iPad app) | Separate render at 2064×2752 (this skill = iPhone only) | ⚠️ if `TARGETED_DEVICE_FAMILY="1,2"` |

**Pre-flight check the assistant should run before any first-submission render**: read `fastlane/metadata/copyright.txt`, `fastlane/metadata/primary_category.txt`, `fastlane/metadata/itunes_rating_config.json`. If any missing, create them from the templates in master CLAUDE.md → "ASC review-blocking fields" section, then run `fastlane sync_metadata` once before this skill's screenshot upload.

**iPad-only edge case**: if `project.yml` has `TARGETED_DEVICE_FAMILY: "1,2"`, ASC will block review without iPad 13" screenshots. This skill renders iPhone 6.9" only — it does NOT cover iPad. Either:
- (Recommended) flip the project to iPhone-only (`TARGETED_DEVICE_FAMILY: "1"`) before submission, OR
- Render iPad 13" separately (modify `main.swift` to also iterate `DeviceKind.iPad13`, output to `fastlane/screenshots/initial/<locale>/06_*.png` at 2064×2752)

**End-of-skill reminder block** (always print after upload):

```
✅ 45 screenshots uploaded to ASC default product page

⚠️ Manual ASC web UI actions still required before submission:
   - [ ] Pricing and Availability → set price tier
   - [ ] App Privacy → complete data collection questionnaire
   - [ ] App Information → confirm content rights checkbox
```

## Document/vault apps — build a DocPreview library

For apps where the main screen is a list/grid of user-stored documents (CalcDocs, AppLock files vault, etc.), tile thumbnails MUST look like real document scans, not abstract SF Symbol icons. Build a `DocumentPreviews.swift` file with high-fidelity SwiftUI mocks of the doc types users actually store:

| Kind                | Layout          | Visual cues                                                              |
|---------------------|-----------------|--------------------------------------------------------------------------|
| Driver's license    | Landscape card  | Blue/red header stripe, photo placeholder, NAME/DOB/LIC#/EXP fields, signature, 1D barcode |
| Passport bio page   | Landscape pages | Cream paper, country crest, photo, MRZ machine-readable lines             |
| Insurance card      | Landscape card  | Carrier logo + colored stripe, MEMBER/ID/GROUP/PLAN fields                |
| Invoice / boleto    | Portrait page   | Letterhead, INVOICE banner, BILL TO + DATE/DUE, line items table, total   |
| Lab results         | Portrait page   | Hospital logo, PATIENT/DOB/DATE, results table with values + reference ranges |
| Tax form            | Portrait page   | Form number (1040 / DIRPF / 730), tax year, numbered line entries with $ amounts |
| Contract            | Portrait page   | Centered title, dense paragraphs of typeset text, signature lines bottom  |
| Prescription        | Portrait pad    | Doctor letterhead + CRM, patient + date, ℞ symbol, medication list, signature |

Each preview should:
- Render at any aspect ratio (the wrapper canvas controls landscape vs portrait crop)
- Be **fully localised** — every label and field localizes to the locale's language and conventions (date formats, currency, document numbers)
- Use realistic typography (`.system(size: N, design: .monospaced)` for ID numbers, MRZ lines, line items)
- Use a `Snell Roundhand` script font for signatures (`.font(.custom("Snell Roundhand", size: ...))`)
- Avoid downloaded images — privacy/copyright concerns AND macOS `ImageRenderer` is faster with pure SwiftUI primitives

The `DocumentTileView` then composes: `surfaceElevated` background + `DocPreview(kind:locale:)` clipped to corner radius + favorite badge top-left + type badge top-right (production layout exactly).

## HARD-WON LESSONS (Bugs we hit — NEVER repeat)

- **`aspectRatio` on a ZStack child does NOT constrain the parent.** A `RoundedRectangle.aspectRatio(1.0, .fit)` inside a ZStack only sizes that one shape; the ZStack stretches to its parent's height (often producing tile content with badges floating above the visible card). **Fix**: apply `.aspectRatio(1.0, .fit)` on the OUTER wrapper view (or move the content into a separate `tileSquare` subview that has `aspectRatio` on the ZStack itself).
- **VStack content shorter than canvas auto-centers vertically** — push to top with `Spacer(minLength: 0)` at the end of the VStack. Without it, status bar visibly shifts down.
- **Slot 1 (Vault Home) is the most overflow-prone screen** because folders + recent docs + FAB all compete for vertical space. Use compact paddings (4–8pt between sections, not 16–22pt) and verify the tile titles are inside the device frame bottom edge.
- **`fastlane deliver` `sync_screenshots: true` is beta-gated** behind `FASTLANE_ENABLE_BETA_DELIVER_SYNC_SCREENSHOTS=1`. Use `overwrite_screenshots: true` alone — sync_screenshots is not needed for initial uploads.
- **Don't invent UI elements** that the production app doesn't have. Folders without per-category colors stay without per-category colors. Documents without category metadata don't gain `category.color` and `category.symbol` fields. The mock structure must match production's data model.
- **Render `aspectRatio(0.707)` for portrait PDF pages** (A4 / Letter) and `aspectRatio(1.58)` for landscape ID/passport cards — these are the standard real-world ratios and give the tile content the right cropping.
- **The 5 chosen screens cluster around document content** for vault apps — don't waste a slot on Settings if the killer feature is "the vault has REAL documents you'd actually scan". Slot allocation: home (vault hero) → folder organization → document detail → security/lock → settings.
- **NEVER ship to ASC without showing the user 5 PNGs first.** Even after the en-US validation pass, run a mini-rotation showing pt-BR / ja / de-DE before the full upload — these are the locales most likely to break Latin-tuned layouts.

## If `fastlane sync_screenshots_initial` fails

- **"Could not find a version to edit"** → no in-progress version exists. User needs to create a new version in ASC first (via web UI or `fastlane sync_metadata`)
- **`IMAGE_INCORRECT_DIMENSIONS`** → the renderer output doesn't match the display type Apple expects. Verify `swift run <App>Screenshots initial` produced PNGs at exactly 1320×2868 px (`file path/to/01.png` should report PNG image data, 1320 x 2868)
- **Auth errors** → check the env vars resolve to a valid `.p8` key file (`ls -la $APP_STORE_CONNECT_KEY_PATH`)
- **`FASTLANE_ENABLE_BETA_DELIVER_SYNC_SCREENSHOTS` warning** → the Fastfile lane has `sync_screenshots: true`. Remove that line — `overwrite_screenshots: true` is enough.

## DO NOT

- Don't skip the screen-list approval step — picking the wrong 5 screens wastes hours of rendering
- Don't skip the headline approval step — re-rendering after the user rejects copy is wasteful
- Don't skip the **single-locale validation pass** — rendering 9 locales before any human review is the #1 cause of wasted compute
- Don't render Treatments B/C in this flow — that's `/generate-a-b-test`
- Don't run this if the app has an active PPO experiment — it would target the default page underneath the experiment, potentially breaking the test
- Don't manually edit the rendered PNGs — re-render after fixing the cause in code (`Headlines.swift`, `Screens/`, etc.)
- Don't skip the visual verification step — Apple rejects screenshots that violate guidelines and the rejection is per-locale
- Don't invent UI elements — read the production view code and mirror it. Mock the DATA, never the structure.