#if os(macOS)
import AppKit
#else
import UIKit
import UniformTypeIdentifiers
#endif
import SwiftUI

@MainActor
enum ShareCardRenderer {
    static let scale: CGFloat = 4

    static func png<Card: View>(for view: Card) -> Data? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        #if os(macOS)
        guard let cgImage = renderer.cgImage else { return nil }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        rep.size = NSSize(width: CGFloat(cgImage.width) / scale, height: CGFloat(cgImage.height) / scale)
        return rep.representation(using: .png, properties: [:])
        #else
        return renderer.uiImage?.pngData()
        #endif
    }

    @discardableResult
    static func share(
        family: DashboardFamily,
        plans: [String: String],
        appearance: ColorScheme,
        blursAccountNames: Bool
    ) -> Bool {
        copy(ShareCardView(family: family, plans: plans, appearance: appearance, blursAccountNames: blursAccountNames), named: family.id)
    }

    @discardableResult
    static func copy<Card: View>(_ card: Card, named name: String) -> Bool {
        guard let png = png(for: card) else {
            AppLog.error(.lifecycle, "share card: failed to render a PNG for \(name)")
            #if os(macOS)
            NSSound.beep()
            #endif
            return false
        }
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        guard pasteboard.setData(png, forType: .png) else {
            AppLog.error(.lifecycle, "share card: pasteboard rejected the PNG")
            NSSound.beep()
            return false
        }
        #else
        UIPasteboard.general.setData(png, forPasteboardType: UTType.png.identifier)
        #endif
        return true
    }
}
