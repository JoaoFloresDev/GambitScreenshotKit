import SwiftUI
import AppKit

// MARK: - App Store Listing Mockup
//
// Recreates the App Store search-result layout — what a user sees when
// searching the app on iPhone (search title, search field, app card with
// icon/name/subtitle/rating/GET button, three thumbnail screenshots, info
// bar, tab bar). Used as a final visual sanity check before publishing.
//
// The three screenshot images are loaded from disk by URL and shown
// scaled down (real App Store search shows 3 thumbs side by side). Pass
// the per-app icon view via `appIcon` so each app can supply its own
// visual identity.

public struct AppStoreListingMockup<Icon: View>: View {
    // MARK: - Properties

    let appName: String
    let subtitle: String
    let searchQuery: String
    let category: String
    let rank: String
    let languages: String
    let screenshotURLs: [URL]   // first 3 are shown
    let appIcon: Icon

    // MARK: - Init

    public init(
        appName: String,
        subtitle: String,
        searchQuery: String,
        category: String = "Utilities",
        rank: String = "#12",
        languages: String = "EN, PT, ES",
        screenshotURLs: [URL],
        @ViewBuilder appIcon: () -> Icon
    ) {
        self.appName = appName
        self.subtitle = subtitle
        self.searchQuery = searchQuery
        self.category = category
        self.rank = rank
        self.languages = languages
        self.screenshotURLs = screenshotURLs
        self.appIcon = appIcon()
    }

    // MARK: - View Body

    public var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.95, blue: 0.97)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                iOSStatusBar()

                searchBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                appCard
                    .padding(.horizontal, 16)

                screenshotsRow
                    .padding(.horizontal, 16)
                    .padding(.top, 14)

                bottomBar
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                Spacer(minLength: 0)

                tabBar
            }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Search")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.black)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.gray)
                Text(searchQuery)
                    .font(.system(size: 16))
                    .foregroundStyle(.black)
                Spacer()
                Image(systemName: "mic.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gray)
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(Color(red: 0.91, green: 0.91, blue: 0.93))
            .cornerRadius(10)
        }
    }

    // MARK: - App Card

    private var appCard: some View {
        HStack(alignment: .top, spacing: 14) {
            appIcon

            VStack(alignment: .leading, spacing: 6) {
                Text(appName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.black)
                    .lineLimit(2)

                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(red: 0.42, green: 0.42, blue: 0.45))
                    .lineLimit(2)

                HStack(spacing: 6) {
                    starsRow
                    Text("(1.2K)")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(red: 0.42, green: 0.42, blue: 0.45))
                }
                .padding(.top, 2)
            }
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 8)

            VStack(spacing: 4) {
                Text("GET")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(red: 0.0, green: 0.48, blue: 1.0))
                    .frame(width: 76, height: 32)
                    .background(Color(red: 0.91, green: 0.91, blue: 0.93))
                    .clipShape(Capsule())
                Text("In-App Purchases")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(red: 0.55, green: 0.55, blue: 0.58))
            }
            .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var starsRow: some View {
        HStack(spacing: 1) {
            ForEach(0..<5) { i in
                Image(systemName: i < 4 ? "star.fill" : "star.leadinghalf.filled")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(red: 0.55, green: 0.55, blue: 0.58))
            }
        }
    }

    // MARK: - Screenshots Row

    private var screenshotsRow: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(Array(screenshotURLs.prefix(3).enumerated()), id: \.offset) { _, url in
                screenshotThumbnail(url: url)
            }
        }
    }

    private func screenshotThumbnail(url: URL) -> some View {
        Group {
            if let image = NSImage(contentsOf: url) {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            } else {
                Color.gray.opacity(0.2)
                    .aspectRatio(1242.0 / 2688.0, contentMode: .fit)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color(red: 0.85, green: 0.85, blue: 0.87), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
    }

    // MARK: - Bottom Info Bar

    private var bottomBar: some View {
        HStack(spacing: 18) {
            HStack(spacing: 6) {
                Image(systemName: "person.fill")
                    .font(.system(size: 13))
                Text(category).font(.system(size: 13))
            }
            HStack(spacing: 6) {
                Image(systemName: "rosette")
                    .font(.system(size: 13))
                Text(rank).font(.system(size: 13))
            }
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.system(size: 13))
                Text(languages).font(.system(size: 13))
            }
        }
        .foregroundStyle(Color(red: 0.42, green: 0.42, blue: 0.45))
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack {
            tabItem(icon: "square.grid.2x2.fill", label: "Today")
            tabItem(icon: "gamecontroller.fill", label: "Games")
            tabItem(icon: "square.stack", label: "Apps")
            tabItem(icon: "play.circle.fill", label: "Arcade")
            tabItem(icon: "magnifyingglass", label: "Search", selected: true)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .padding(.bottom, 30)
        .background(
            Color.white
                .opacity(0.96)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: -2)
        )
    }

    private func tabItem(icon: String, label: String, selected: Bool = false) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 22))
            Text(label)
                .font(.system(size: 10))
        }
        .foregroundStyle(selected ? Color(red: 0.0, green: 0.48, blue: 1.0) : Color.gray)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Default App Icon
//
// A simple SF-Symbol-based app icon for apps that don't ship their own.
// Pass a custom view to `AppStoreListingMockup(appIcon: ...)` to override.

public struct DefaultAppIcon: View {
    let size: CGFloat
    let symbol: String
    let gradientColors: [Color]

    public init(
        size: CGFloat,
        symbol: String = "shield.fill",
        gradientColors: [Color] = [
            Color(red: 0.50, green: 0.38, blue: 0.95),
            Color(red: 0.32, green: 0.22, blue: 0.78)
        ]
    ) {
        self.size = size
        self.symbol = symbol
        self.gradientColors = gradientColors
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.30), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1
                )

            Image(systemName: symbol)
                .font(.system(size: size * 0.50, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.10), radius: 4, x: 0, y: 2)
    }
}
