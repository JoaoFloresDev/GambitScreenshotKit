import SwiftUI

// MARK: - iOS Status Bar
//
// Recreates the iOS status bar visible at the top of every iPhone screen,
// including the Dynamic Island for devices that have one. Sized in points
// to match the real iPhone 6.9" / 6.7" safe area.
//
// Use this as the topmost element inside the inner screen content of any
// marketing view. Apple's marketing convention is to display the time as
// "9:41" — keep it that way unless explicitly overridden.

public struct iOSStatusBar: View {
    // MARK: - Properties

    let showsDynamicIsland: Bool
    let time: String
    let foreground: Color

    // MARK: - Init

    public init(
        showsDynamicIsland: Bool = true,
        time: String = "9:41",
        foreground: Color = .black
    ) {
        self.showsDynamicIsland = showsDynamicIsland
        self.time = time
        self.foreground = foreground
    }

    // MARK: - View Body

    public var body: some View {
        ZStack {
            // Left: time
            HStack {
                Text(time)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(foreground)
                    .padding(.leading, 32)
                Spacer()
            }

            // Right: signal / wifi / battery
            HStack {
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "cellularbars")
                        .font(.system(size: 17, weight: .semibold))
                    Image(systemName: "wifi")
                        .font(.system(size: 16, weight: .semibold))
                    BatteryIcon(level: 1.0, foreground: foreground)
                }
                .foregroundStyle(foreground)
                .padding(.trailing, 28)
            }

            // Center: Dynamic Island
            if showsDynamicIsland {
                Capsule()
                    .fill(Color.black)
                    .frame(width: 125, height: 37)
            }
        }
        .frame(height: 54)
        .padding(.top, 12)
    }
}

// MARK: - Battery Icon
//
// SF Symbols ship a `battery.100` family but the proportions look wonky next
// to wifi/cellular at small sizes. Drawing it manually keeps the row visually
// balanced.

struct BatteryIcon: View {
    let level: CGFloat   // 0.0 ... 1.0
    let foreground: Color

    var body: some View {
        HStack(spacing: 1.5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .stroke(foreground.opacity(0.35), lineWidth: 1)
                    .frame(width: 25, height: 12)

                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(foreground)
                    .frame(width: max(0, 25 * level - 3), height: 8)
                    .padding(.leading, 1.5)
            }
            RoundedRectangle(cornerRadius: 0.7)
                .fill(foreground.opacity(0.35))
                .frame(width: 1.5, height: 5)
        }
    }
}
