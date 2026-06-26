import SwiftUI

// MARK: - Marketing Screen
//
// Premium dark-purple App Store marketing layout: deep gradient backdrop,
// brand-tinted radial spotlight behind the device, white heavy headline with
// brand glow, and a layered shadow stack adapted to render correctly against
// the dark canvas.
//
// Inner content (recreation of the app's main screen) is designed at
// `screenPointSize` (iPhone-natural points). The DeviceFrame is scaled up to
// fill ~85% of the canvas width.

/// Color palette controlling the marketing-screen panorama backdrop. Pass
/// a custom theme to override the default deep-purple look for apps with a
/// different brand identity.
public struct MarketingTheme: Sendable {
    public let baseColor: Color
    public let blobBright: Color
    public let blobMid: Color
    public let blobDeep: Color
    public let rayLeft: Color
    public let rayRight: Color
    public let highlightGlow: Color
    public let headlineTop: Color
    public let headlineBottom: Color
    public let headlineDepthShadow: Color
    public let blobBlendMode: BlendMode
    public let vignetteColor: Color
    public let deviceContactShadow: Color

    public init(
        baseColor: Color,
        blobBright: Color,
        blobMid: Color,
        blobDeep: Color,
        rayLeft: Color,
        rayRight: Color,
        highlightGlow: Color,
        headlineTop: Color = .white,
        headlineBottom: Color = Color(red: 0.96, green: 0.94, blue: 1.00),
        headlineDepthShadow: Color = Color.black.opacity(0.30),
        blobBlendMode: BlendMode = .screen,
        vignetteColor: Color = .black,
        deviceContactShadow: Color = Color.black.opacity(0.55)
    ) {
        self.baseColor = baseColor
        self.blobBright = blobBright
        self.blobMid = blobMid
        self.blobDeep = blobDeep
        self.rayLeft = rayLeft
        self.rayRight = rayRight
        self.highlightGlow = highlightGlow
        self.headlineTop = headlineTop
        self.headlineBottom = headlineBottom
        self.headlineDepthShadow = headlineDepthShadow
        self.blobBlendMode = blobBlendMode
        self.vignetteColor = vignetteColor
        self.deviceContactShadow = deviceContactShadow
    }

    /// Default deep-purple "iCloud marketing" look.
    public static let deepPurple = MarketingTheme(
        baseColor: Color(red: 0.09, green: 0.05, blue: 0.22),
        blobBright: Color(red: 0.21, green: 0.13, blue: 0.47),
        blobMid:    Color(red: 0.19, green: 0.12, blue: 0.44),
        blobDeep:   Color(red: 0.17, green: 0.10, blue: 0.40),
        rayLeft:    Color(red: 0.78, green: 0.58, blue: 1.00).opacity(0.18),
        rayRight:   Color(red: 0.55, green: 0.38, blue: 0.95).opacity(0.14),
        highlightGlow: Color(red: 0.62, green: 0.42, blue: 1.00).opacity(0.45)
    )

    /// Soft whitish-green "clinical health" look — all very light, with pure
    /// black headline text. Use for health / wellness / medical apps.
    public static let clinicalGreen = MarketingTheme(
        baseColor: Color(red: 0.96, green: 0.99, blue: 0.96),
        blobBright: Color(red: 0.88, green: 0.96, blue: 0.89),
        blobMid:    Color(red: 0.91, green: 0.97, blue: 0.92),
        blobDeep:   Color(red: 0.85, green: 0.95, blue: 0.87),
        rayLeft:    Color.white.opacity(0.40),
        rayRight:   Color(red: 0.92, green: 0.98, blue: 0.93).opacity(0.55),
        highlightGlow: Color.clear,
        headlineTop: Color.black,
        headlineBottom: Color.black,
        headlineDepthShadow: Color.clear,
        blobBlendMode: .multiply,
        vignetteColor: Color(red: 0.70, green: 0.85, blue: 0.72),
        deviceContactShadow: Color(red: 0.30, green: 0.55, blue: 0.35).opacity(0.22)
    )

    /// Deep-blue brand variant (e.g. for primary-blue apps).
    public static let deepBlue = MarketingTheme(
        baseColor: Color(red: 0.03, green: 0.07, blue: 0.20),
        blobBright: Color(red: 0.10, green: 0.32, blue: 0.68),
        blobMid:    Color(red: 0.08, green: 0.26, blue: 0.58),
        blobDeep:   Color(red: 0.05, green: 0.18, blue: 0.46),
        rayLeft:    Color(red: 0.55, green: 0.78, blue: 1.00).opacity(0.18),
        rayRight:   Color(red: 0.30, green: 0.55, blue: 1.00).opacity(0.14),
        highlightGlow: Color(red: 0.40, green: 0.65, blue: 1.00).opacity(0.45)
    )
}

public struct MarketingScreen<Content: View>: View {
    // MARK: - Properties

    let device: DeviceKind
    let headline: String
    let highlightWord: String?
    let slotIndex: Int
    let totalSlots: Int
    let theme: MarketingTheme
    let backgroundOverride: AnyView?
    let midground: AnyView?
    let foreground: AnyView?
    let subheadline: String?
    let deviceTilt: Double
    let content: Content

    // MARK: - Init

    public init(
        device: DeviceKind,
        headline: String,
        highlightWord: String? = nil,
        slotIndex: Int = 0,
        totalSlots: Int = 1,
        theme: MarketingTheme = .deepPurple,
        backgroundOverride: AnyView? = nil,
        midground: AnyView? = nil,
        foreground: AnyView? = nil,
        subheadline: String? = nil,
        deviceTilt: Double = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.device = device
        self.headline = headline
        self.highlightWord = highlightWord
        self.slotIndex = slotIndex
        self.totalSlots = totalSlots
        self.theme = theme
        self.backgroundOverride = backgroundOverride
        self.midground = midground
        self.foreground = foreground
        self.subheadline = subheadline
        self.deviceTilt = deviceTilt
        self.content = content()
    }

    // MARK: - View Body

    public var body: some View {
        let canvas = device.canvasSize

        ZStack {
            if let backgroundOverride {
                // Custom full-bleed artwork (e.g. an AI-generated backdrop)
                // replaces the procedural blob panorama. A top-down brand scrim
                // keeps the white headline legible over arbitrary art, and the
                // outer vignette still grounds the composition.
                backgroundOverride

                LinearGradient(
                    colors: [
                        theme.baseColor.opacity(0.55),
                        theme.baseColor.opacity(0.18),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                )

                RadialGradient(
                    colors: [
                        Color.clear,
                        theme.vignetteColor.opacity(0.04),
                        theme.vignetteColor.opacity(0.12)
                    ],
                    center: .center,
                    startRadius: canvas.width * 0.45,
                    endRadius: canvas.width * 1.05
                )
            } else {
                // 1. Dark purple base — the deep anchor underneath the atmospheric
                //    color blobs. Without this the .screen-blended ellipses would
                //    have no canvas to brighten.
                theme.baseColor

                // 2. Atmospheric color blobs — large blurred ellipses in distinct
                //    purple/magenta/indigo tones, additive-blended via .screen.
                //    Each acts like a soft volumetric light source, creating the
                //    "iCloud marketing" organic glow without geometric structure.
                atmosphericBlobs(canvas: canvas)

                // 3. Diagonal light rays from the top corners — extra depth
                atmosphericLightRays(canvas: canvas)

                // 4. Soft outer vignette to ground the composition
                RadialGradient(
                    colors: [
                        Color.clear,
                        theme.vignetteColor.opacity(0.05),
                        theme.vignetteColor.opacity(0.14)
                    ],
                    center: .center,
                    startRadius: canvas.width * 0.45,
                    endRadius: canvas.width * 1.05
                )
            }

            // Midground — brand mascot / artwork peeking from BEHIND the device.
            if let midground { midground }

            VStack(spacing: 0) {
                // Headline — body has subtle white→cool-white vertical gradient.
                // Highlight word (when provided) gets a bolder brand-purple
                // gradient. Text is wrapped in a layered shadow stack: a soft
                // brand-color glow + a tight black depth shadow.
                VStack(spacing: 16) {
                    styledHeadline
                        .font(.system(size: headlineFontSize, weight: .heavy))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .lineSpacing(-12)
                        .tracking(-0.5)
                        .padding(.horizontal, headlineHorizontalPadding)
                        .shadow(color: theme.highlightGlow, radius: 28, x: 0, y: 0)
                        .shadow(color: theme.headlineDepthShadow, radius: 6, x: 0, y: 4)

                    if let subheadline {
                        Text(subheadline)
                            .font(.system(size: subheadlineFontSize, weight: .semibold))
                            .foregroundStyle(theme.headlineTop.opacity(0.80))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .padding(.horizontal, headlineHorizontalPadding + 30)
                            .shadow(color: theme.headlineDepthShadow, radius: 4, x: 0, y: 2)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

                // Device + dark-bg-friendly shadow stack (optionally tilted in 3D)
                ZStack {
                    // Tight contact shadow — black on dark bg still reads as a
                    // subtle darker pool grounding the device.
                    RoundedRectangle(cornerRadius: shadowCornerRadius, style: .continuous)
                        .fill(theme.deviceContactShadow)
                        .frame(
                            width: scaledFrameSize.width * 0.94,
                            height: scaledFrameSize.height
                        )
                        .blur(radius: deviceTilt == 0 ? 18 : 46)
                        .offset(x: deviceTilt == 0 ? 0 : CGFloat(deviceTilt) * -2.2, y: deviceTilt == 0 ? 18 : 40)
                        .opacity(deviceTilt == 0 ? 1 : 0.85)

                    DeviceFrame(device: device, nativeScale: deviceScale) {
                        content
                    }
                    .frame(
                        width: scaledFrameSize.width,
                        height: scaledFrameSize.height
                    )
                }
                .frame(
                    width: scaledFrameSize.width,
                    height: scaledFrameSize.height
                )
                .rotation3DEffect(
                    .degrees(deviceTilt),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.42
                )

                Color.clear.frame(height: bottomMargin)
            }

            // Foreground — drawn ABOVE the device (mascot in front, sparkles,
            // floating feature chips). Positioned by the caller in canvas space.
            if let foreground { foreground }
        }
        .frame(width: canvas.width, height: canvas.height)
    }

    // MARK: - Layout

    private var isPad: Bool { device == .iPad13 }

    private var headlineFontSize: CGFloat {
        isPad ? 168 : 144
    }

    private var subheadlineFontSize: CGFloat {
        isPad ? 64 : 54
    }

    private var headlineHorizontalPadding: CGFloat {
        isPad ? 160 : 80
    }

    private var topZoneHeight: CGFloat {
        isPad ? 460 : 400
    }

    private var bottomMargin: CGFloat {
        isPad ? 60 : 40
    }

    // MARK: - Layout Math

    private var nativeFrameSize: CGSize {
        let screen = device.screenPointSize
        let bezel = device.bezelWidth
        return CGSize(
            width: screen.width + bezel * 2,
            height: screen.height + bezel * 2
        )
    }

    private var deviceScale: CGFloat {
        let canvas = device.canvasSize
        let sideMargin: CGFloat = isPad ? 140 : 80
        let availableHeight = canvas.height - topZoneHeight - bottomMargin
        let availableWidth = canvas.width - sideMargin * 2
        let scaleByWidth = availableWidth / nativeFrameSize.width
        let scaleByHeight = availableHeight / nativeFrameSize.height
        let maxScale = min(scaleByWidth, scaleByHeight)
        return maxScale * 0.97
    }

    private var scaledFrameSize: CGSize {
        CGSize(
            width: nativeFrameSize.width * deviceScale,
            height: nativeFrameSize.height * deviceScale
        )
    }

    private var shadowCornerRadius: CGFloat {
        let bezel = device.bezelWidth
        let nativeCorner = device.screenCornerRadius + bezel * 0.55
        return nativeCorner * deviceScale
    }

    // MARK: - Headline Composition
    //
    // Builds a Text view that splits the headline around `highlightWord` (if
    // provided), painting the highlight with a bolder brand-purple gradient
    // and the rest with a subtle white→cool-white gradient. SwiftUI's `Text +
    // Text` concatenation preserves per-fragment `.foregroundStyle(...)` so
    // we get inline styling without breaking layout.

    private var styledHeadline: Text {
        let bodyStyle = LinearGradient(
            colors: [
                theme.headlineTop,
                theme.headlineBottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        guard
            let highlightWord = highlightWord,
            !highlightWord.isEmpty,
            let range = headline.range(of: highlightWord, options: .caseInsensitive)
        else {
            return Text(headline).foregroundStyle(bodyStyle)
        }

        let before = String(headline[headline.startIndex..<range.lowerBound])
        let match  = String(headline[range])
        let after  = String(headline[range.upperBound..<headline.endIndex])

        // Highlight = same headline color with an underline matching the top tone.
        // Editorial/Notion-style emphasis without introducing a second color.
        return Text(before).foregroundStyle(bodyStyle)
            + Text(match)
                .foregroundStyle(bodyStyle)
                .underline(true, color: theme.headlineTop)
            + Text(after).foregroundStyle(bodyStyle)
    }

    // MARK: - Atmospheric Layers

    /// Large blurred ellipses positioned along a **global panorama** that
    /// spans the full carousel (`canvas.width × totalSlots` wide). Each
    /// screenshot displays only its slice via `.position(x: panoX - slot ×
    /// canvas.width)`. Result: when two screenshots sit side by side in the
    /// App Store carousel the blobs from slot N flow into slot N+1, so the
    /// background reads as one continuous panorama instead of N repeating
    /// patterns.
    @ViewBuilder
    private func atmosphericBlobs(canvas: CGSize) -> some View {
        let bright = theme.blobBright
        let mid    = theme.blobMid
        let deep   = theme.blobDeep

        // Panorama blob specs: (panoramaX_relative_to_canvas, yProgress, widthFactor, heightFactor, blur, color)
        // panoramaX is in CANVAS-WIDTH units along the panorama (so
        // panoramaX=2.5 means halfway through slot 2).
        let specs: [(panoX: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, blur: CGFloat, color: Color)] = [
            (0.30, 0.15, 1.20, 0.50, 140, bright),
            (0.85, 0.42, 1.00, 0.50, 150, mid),
            (1.40, 0.20, 1.20, 0.50, 140, bright),
            (1.95, 0.55, 1.00, 0.50, 130, deep),
            (2.50, 0.30, 1.30, 0.50, 150, bright),
            (3.05, 0.50, 1.00, 0.50, 130, mid),
            (3.60, 0.22, 1.20, 0.50, 140, bright),
            (4.15, 0.48, 1.00, 0.50, 130, deep),
            (4.70, 0.30, 1.30, 0.50, 150, mid)
        ]

        ZStack {
            ForEach(specs.indices, id: \.self) { idx in
                let s = specs[idx]
                let panoX = s.panoX * canvas.width
                let canvasX = panoX - CGFloat(slotIndex) * canvas.width

                Ellipse()
                    .fill(s.color)
                    .frame(width: canvas.width * s.w, height: canvas.height * s.h)
                    .blur(radius: s.blur)
                    .blendMode(theme.blobBlendMode)
                    .position(x: canvasX, y: canvas.height * s.y)
            }
        }
        .frame(width: canvas.width, height: canvas.height)
        .clipped()
    }

    /// Two soft diagonal light rays falling from the top corners, evoking
    /// directional studio light. Brand-tinted and additive-blended so they
    /// brighten without darkening the underlying gradient.
    @ViewBuilder
    private func atmosphericLightRays(canvas: CGSize) -> some View {
        ZStack {
            LinearGradient(
                colors: [theme.rayLeft, Color.clear],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.45, y: 0.55)
            )
            .blendMode(.plusLighter)

            LinearGradient(
                colors: [theme.rayRight, Color.clear],
                startPoint: .topTrailing,
                endPoint: UnitPoint(x: 0.55, y: 0.55)
            )
            .blendMode(.plusLighter)
        }
        .frame(width: canvas.width, height: canvas.height)
    }

}
