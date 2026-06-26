import Foundation

// MARK: - Treatment
//
// A treatment is one variant in a Product Page Optimization test:
// a complete set of headlines, one per (locale × screen slot).
// All other visual parameters (gradient, frame, layout) are kept constant
// across treatments so the headline is the only variable being tested.

public struct Treatment: Sendable {
    // MARK: - Properties

    public let id: String                                  // "A" | "B" | "C"
    public let label: String                               // human-readable, for logs
    public let headlines: [String: [String]]               // [locale: [slot1, slot2, slot3, slot4]]

    // MARK: - Init

    public init(id: String, label: String, headlines: [String: [String]]) {
        self.id = id
        self.label = label
        self.headlines = headlines
    }

    // MARK: - Lookup

    public func headline(locale: String, slot: Int) -> String {
        guard let perLocale = headlines[locale], slot >= 0, slot < perLocale.count else {
            return ""
        }
        return perLocale[slot]
    }
}

// MARK: - Output Layout
//
// Where the rendered PNGs end up on disk. Standardized so any Gambit app
// emits the same structure that ASC PPO + Fastlane sync_screenshots can read.

public struct OutputLayout: Sendable {
    public let baseDirectory: URL

    public init(baseDirectory: URL) {
        self.baseDirectory = baseDirectory
    }

    public func url(treatment: String, locale: String, device: DeviceKind, slot: Int) -> URL {
        baseDirectory
            .appendingPathComponent("treatment_\(treatment)")
            .appendingPathComponent(locale)
            .appendingPathComponent(device.rawValue)
            .appendingPathComponent(String(format: "%02d.png", slot + 1))
    }
}
