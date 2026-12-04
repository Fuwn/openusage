import UIKit

enum ScreenCaptureProbe {
    @MainActor private static var changeObserver: NSObjectProtocol?

    @MainActor
    static func isScreenCaptured() -> Bool {
        UIScreen.main.isCaptured
    }

    @MainActor
    static func installChangeNotifications(_ handler: @escaping @Sendable () -> Void) {
        if let changeObserver { NotificationCenter.default.removeObserver(changeObserver) }

        changeObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
        ) { _ in handler() }
    }
}
