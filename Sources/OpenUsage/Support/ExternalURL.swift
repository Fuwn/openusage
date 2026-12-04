import Foundation

#if os(macOS)
import AppKit
#else
import UIKit
#endif

enum ExternalURL {
    static func open(_ url: URL) {
        #if os(macOS)
        NSWorkspace.shared.open(url)
        #else
        Task { @MainActor in
            await UIApplication.shared.open(url)
        }
        #endif
    }
}
