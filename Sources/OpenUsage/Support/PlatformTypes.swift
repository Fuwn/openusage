import SwiftUI

#if os(macOS)
import AppKit

typealias PlatformColor = NSColor
typealias PlatformImage = NSImage
typealias PlatformFont = NSFont

extension Color {
    init(platformColor: PlatformColor) {
        self.init(nsColor: platformColor)
    }
}

extension Image {
    init(platformImage: PlatformImage) {
        self.init(nsImage: platformImage)
    }
}
#else
import UIKit

typealias PlatformColor = UIColor
typealias PlatformImage = UIImage
typealias PlatformFont = UIFont

extension Color {
    init(platformColor: PlatformColor) {
        self.init(uiColor: platformColor)
    }
}

extension Image {
    init(platformImage: PlatformImage) {
        self.init(uiImage: platformImage)
    }
}
#endif

extension View {
    @ViewBuilder
    func scrollingOnIOS() -> some View {
        #if os(macOS)
        self
        #else
        ScrollView { self }
        #endif
    }
}
