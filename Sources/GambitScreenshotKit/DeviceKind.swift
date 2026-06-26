import CoreGraphics

// MARK: - Device Kind
//
// All non-canvas measurements are in **SwiftUI points** — the same coordinate
// system the inner screen content uses. The marketing canvas (canvasSize) is
// in **pixels** because Apple's App Store submission spec is in pixels.
//
// Inner screen content is rendered at `screenPointSize` (matches a real
// iPhone/iPad in points) so a simple `.font(.system(size: 28))` looks the
// same as it would on device. MarketingScreen scales the device frame up to
// fill the canvas via `.scaleEffect(...)`.

public enum DeviceKind: String, CaseIterable, Sendable {
    case iPhone6_5 = "iPhone_6.5"
    case iPhone6_7 = "iPhone_6.7"
    case iPhone6_9 = "iPhone_6.9"
    case iPad13 = "iPad_13"

    // MARK: - Apple App Store Required Image Size (pixels)

    public var canvasSize: CGSize {
        switch self {
        // iPhone XS Max / 11 Pro Max — APP_IPHONE_65, the size Apple's PPO
        // accepts for the Cloak listing (matches existing default product page).
        case .iPhone6_5: return CGSize(width: 1242, height: 2688)
        // iPhone 16 Plus / current 6.7" — Apple's APP_IPHONE_67 spec
        case .iPhone6_7: return CGSize(width: 1290, height: 2796)
        // iPhone 16 Pro Max — newest, default product page submissions
        case .iPhone6_9: return CGSize(width: 1320, height: 2868)
        case .iPad13: return CGSize(width: 2064, height: 2752)
        }
    }

    // MARK: - iPhone/iPad Screen Size (SwiftUI points)

    public var screenPointSize: CGSize {
        switch self {
        // iPhone 11 Pro Max display size in points (1242/3 × 2688/3)
        case .iPhone6_5: return CGSize(width: 414, height: 896)
        case .iPhone6_7: return CGSize(width: 428, height: 926)
        case .iPhone6_9: return CGSize(width: 440, height: 956)
        case .iPad13: return CGSize(width: 1032, height: 1376)
        }
    }

    // MARK: - Bezel (the black border around the screen, in points)

    public var bezelWidth: CGFloat {
        switch self {
        case .iPhone6_5: return 12
        case .iPhone6_7: return 14
        case .iPhone6_9: return 14
        case .iPad13: return 18
        }
    }

    public var screenCornerRadius: CGFloat {
        switch self {
        case .iPhone6_5: return 48
        case .iPhone6_7: return 50
        case .iPhone6_9: return 55
        case .iPad13: return 30
        }
    }
}
