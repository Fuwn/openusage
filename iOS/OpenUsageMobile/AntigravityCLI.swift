import Foundation

struct AntigravityCLI: Sendable {
    var root = URL.applicationSupportDirectory
        .appending(path: Bundle.main.bundleIdentifier ?? "com.robinebers.openusage.ios.dev")
        .appending(path: "Antigravity")
    private static let unavailable = ProviderError.unavailable("Antigravity requires the Antigravity CLI on macOS.")

    func create(profile: UUID) throws {
        throw Self.unavailable
    }

    func remove(profile: UUID) throws {}

    func usage(profile: UUID) async throws -> Data {
        throw Self.unavailable
    }

    func signIn(
        profile: UUID, prompt: @Sendable (LoginPrompt) async -> Void, pastedCode: AsyncStream<String>
    ) async throws -> Data {
        throw Self.unavailable
    }
}
