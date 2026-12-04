import Foundation

@MainActor
struct SignInPage {
    let present: (URL) -> Void
    let dismiss: () -> Void
}

#if os(macOS)
extension SignInPage {
    static func platformDefault(opening open: @escaping (URL) -> Void) -> SignInPage {
        SignInPage(present: open, dismiss: {})
    }
}
#endif
