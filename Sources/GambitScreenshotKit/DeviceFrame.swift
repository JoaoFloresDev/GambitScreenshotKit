import SwiftUI

// MARK: - Device Frame
//
// Premium iPhone/iPad mockup with:
//   • Titanium-style gradient body
//   • Top-edge rim highlight (light catching the bezel)
//   • Antenna line breaks on the side bezel (the small lighter slits real
//     iPhone Pro models have where the antenna passes through the metal)
//   • Inner bezel shadow where the body meets the screen
//   • Screen edge highlight — a thin lighter line at the very edge of the
//     screen suggesting the lit glass surface
//   • Side hardware buttons (Action, Volume up/down, Power, Camera Control)
//
// The Dynamic Island is intentionally NOT drawn here — it belongs to the
// status bar (`iOSStatusBar`) which is part of the inner content, not the
// device hardware.

public struct DeviceFrame<Content: View>: View {
    // MARK: - Properties

    let device: DeviceKind
    let nativeScale: CGFloat
    let content: Content

    // MARK: - Init

    public init(device: DeviceKind, nativeScale: CGFloat = 1.0, @ViewBuilder content: () -> Content) {
        self.device = device
        self.nativeScale = nativeScale
        self.content = content()
    }

    // MARK: - View Body

    public var body: some View {
        let bezel = device.bezelWidth * nativeScale
        let screen = CGSize(
            width: device.screenPointSize.width * nativeScale,
            height: device.screenPointSize.height * nativeScale
        )
        let outerSize = CGSize(
            width: screen.width + bezel * 2,
            height: screen.height + bezel * 2
        )
        let outerCorner = (device.screenCornerRadius + device.bezelWidth * 0.55) * nativeScale

        ZStack {
            // 1. Outer body — titanium gradient
            RoundedRectangle(cornerRadius: outerCorner, style: .continuous)
                .fill(bodyGradient)
                .frame(width: outerSize.width, height: outerSize.height)
                .overlay(alignment: .top) {
                    // 2. Top rim highlight — light catching the bezel.
                    // lineWidth scaled by nativeScale to avoid sub-pixel
                    // aliasing on the curve corners.
                    RoundedRectangle(cornerRadius: outerCorner, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.40),
                                    Color.white.opacity(0.06),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            ),
                            lineWidth: 1.2 * nativeScale
                        )
                        .frame(width: outerSize.width, height: outerSize.height)
                }
                .overlay {
                    // 3. Antenna line breaks (iPhone only)
                    if device == .iPhone6_9 {
                        antennaLines(outerSize: outerSize)
                    }
                }
                .overlay {
                    // 4. Side hardware buttons (iPhone only)
                    if device == .iPhone6_9 {
                        sideButtons(outerSize: outerSize)
                    }
                }

            // 5. Inner bezel ring — subtle dark line where body meets screen
            RoundedRectangle(cornerRadius: device.screenCornerRadius * nativeScale + nativeScale, style: .continuous)
                .strokeBorder(Color.black.opacity(0.55), lineWidth: 1.5 * nativeScale)
                .frame(width: screen.width + 3 * nativeScale, height: screen.height + 3 * nativeScale)
                .blur(radius: 0.6 * nativeScale)

            // 6. Screen content — designed at native iPhone points, then scaled
            // up to fill the (already scaled-up) screen area. Without the
            // scaleEffect the content keeps its native point size and renders
            // tiny inside an enlarged frame.
            content
                .frame(width: device.screenPointSize.width, height: device.screenPointSize.height)
                .scaleEffect(nativeScale, anchor: .center)
                .frame(width: screen.width, height: screen.height)
                .clipShape(
                    RoundedRectangle(cornerRadius: device.screenCornerRadius * nativeScale, style: .continuous)
                )

            // 7. Screen edge highlight — DISABLED: was causing visible
            // white pixel rim against dark screenshots. Lit-glass effect
            // wasn't worth the artifact.
        }
        .frame(width: outerSize.width, height: outerSize.height)
    }

    // MARK: - Body Color

    private var bodyGradient: LinearGradient {
        // Natural-titanium-ish: warm graphite, lighter at top, dim middle,
        // slight rebound at the bottom. 5 stops mimic cylindrical metal.
        LinearGradient(
            colors: [
                Color(red: 0.24, green: 0.24, blue: 0.25),
                Color(red: 0.16, green: 0.16, blue: 0.17),
                Color(red: 0.10, green: 0.10, blue: 0.11),
                Color(red: 0.13, green: 0.13, blue: 0.14),
                Color(red: 0.18, green: 0.18, blue: 0.19)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Antenna Lines (iPhone)
    //
    // Real iPhone Pro models have small lighter "slits" in the metal frame
    // where the antennas pass through. We render two on the top edge (left
    // and right of the dynamic-island region) — small enough to be a sub-
    // conscious detail, present enough to read as authentic.

    @ViewBuilder
    private func antennaLines(outerSize: CGSize) -> some View {
        ZStack(alignment: .top) {
            Color.clear

            HStack {
                antennaLine(width: 14, height: 4)
                    .padding(.leading, 56)
                Spacer()
                antennaLine(width: 14, height: 4)
                    .padding(.trailing, 56)
            }
            .frame(width: outerSize.width)
            .offset(y: 4)
        }
        .frame(width: outerSize.width, height: outerSize.height)
    }

    private func antennaLine(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 1.0, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.34, green: 0.34, blue: 0.35),
                        Color(red: 0.22, green: 0.22, blue: 0.23)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: width, height: height)
    }

    // MARK: - Side Buttons (iPhone)

    @ViewBuilder
    private func sideButtons(outerSize: CGSize) -> some View {
        // Left side: Action button + Volume up + Volume down
        ZStack(alignment: .topLeading) {
            Color.clear
            sideButton(width: 6, height: 32)
                .offset(x: -3, y: 150)
            sideButton(width: 6, height: 70)
                .offset(x: -3, y: 220)
            sideButton(width: 6, height: 70)
                .offset(x: -3, y: 302)
        }
        .frame(width: outerSize.width, height: outerSize.height)

        // Right side: Power button + Camera Control
        ZStack(alignment: .topTrailing) {
            Color.clear
            sideButton(width: 6, height: 104)
                .offset(x: 3, y: 174)
            sideButton(width: 6, height: 36)
                .offset(x: 3, y: 372)
        }
        .frame(width: outerSize.width, height: outerSize.height)
    }

    private func sideButton(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.18, green: 0.18, blue: 0.19),
                        Color(red: 0.08, green: 0.08, blue: 0.09)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: width, height: height)
            .overlay(
                // tiny top highlight on the button face
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 0.5)
                    .frame(width: width, height: height)
            )
    }
}
