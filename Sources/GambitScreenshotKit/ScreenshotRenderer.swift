import SwiftUI
import AppKit

// MARK: - Screenshot Renderer
//
// Renders any SwiftUI view at exact pixel dimensions and writes it to disk
// as a PNG. Uses ImageRenderer (SwiftUI 4 / macOS 13+) at scale 1.0 so
// 1 SwiftUI point == 1 output pixel — guaranteeing the App Store size.

public enum ScreenshotRenderer {

    public enum RenderError: Error {
        case nilCGImage
        case pngEncodingFailed
    }

    // MARK: - Public API

    @MainActor
    public static func render<V: View>(
        _ view: V,
        size: CGSize,
        to url: URL
    ) throws {
        let sized = view.frame(width: size.width, height: size.height)
        let renderer = ImageRenderer(content: sized)
        renderer.scale = 1.0
        renderer.proposedSize = ProposedViewSize(width: size.width, height: size.height)

        guard let cg = renderer.cgImage else {
            throw RenderError.nilCGImage
        }

        let bitmap = NSBitmapImageRep(cgImage: cg)
        bitmap.size = NSSize(width: size.width, height: size.height)

        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw RenderError.pngEncodingFailed
        }

        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: url)
    }
}
