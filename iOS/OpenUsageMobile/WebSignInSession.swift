import AuthenticationServices
import UIKit

/// Shows a provider's sign-in page in an in-app browser session, so the app stays in the foreground
/// while the page redirects to the loopback server that is listening for the code. Safari would
/// suspend the app, and with it the listener.
///
/// The redirect goes to `127.0.0.1`, which a session cannot hand back, so the session never completes
/// by itself. The caller dismisses it once the sign-in is done or cancelled.
@MainActor
final class WebSignInSession: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var session: ASWebAuthenticationSession?
    private var sessionNumber = 0

    func present(_ url: URL) {
        dismiss()

        sessionNumber += 1

        // The handler runs when the person closes the sheet (never after `cancel()`) and hops to the main
        // actor, so it clears only the session it was made for in case a newer one started first.
        let presentedSessionNumber = sessionNumber
        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: nil) { [weak self] _, _ in
            Task { @MainActor in
                guard let self, self.sessionNumber == presentedSessionNumber else { return }

                self.session = nil
            }
        }

        session.presentationContextProvider = self
        self.session = session

        if !session.start() {
            AppLog.error(.auth, "the in-app sign-in session could not start")

            self.session = nil

            ExternalURL.open(url)
        }
    }

    func dismiss() {
        session?.cancel()
        session = nil
    }

    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first

            return scene?.keyWindow ?? scene?.windows.first ?? ASPresentationAnchor()
        }
    }
}

extension SignInPage {
    static func platformDefault(opening _: @escaping (URL) -> Void) -> SignInPage {
        let session = WebSignInSession()

        return SignInPage(present: { session.present($0) }, dismiss: { session.dismiss() })
    }
}
