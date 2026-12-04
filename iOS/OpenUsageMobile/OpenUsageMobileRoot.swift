import SwiftUI

struct OpenUsageMobileRoot: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var wasBackgrounded = false
    @AppStorage(AppearanceSetting.key) private var appearance = AppearanceSetting.system
    private let container = MobileSession.container

    var body: some View {
        DashboardView()
            .reduceAnimationsWhenRequested()
            .environment(container)
            .environment(container.layout)
            .environment(container.dataStore)
            .environment(container.renaming)
            .environment(container.popover)
            .preferredColorScheme(appearance.colorScheme)
            .task {
                container.popover.show(dashboardTab: .preferred())
            }
            .onChange(of: scenePhase) { _, phase in
                switch phase {
                case .active where wasBackgrounded:
                    wasBackgrounded = false

                    Task {
                        await container.hubs.syncDue()
                        await container.dataStore.refreshAll()
                    }
                case .background:
                    wasBackgrounded = true
                default:
                    break
                }
            }
    }
}

@MainActor
private enum MobileSession {
    static let container = makeLaunchedContainer()

    private static func makeLaunchedContainer() -> AppContainer {
        AppLog.bootstrap()

        URLCache.shared = URLCache(memoryCapacity: 0, diskCapacity: 0)

        let container = AppContainer(telemetry: DiscardingTelemetrySink(), telemetryDefaults: TelemetryRecorder.suite)

        container.startRefreshing()
        AppNotifications.shared.registerAsDelegate {
            container.popover.screen = .dashboard
            container.popover.dashboardTab = .allUsage
        }

        return container
    }
}

@MainActor
private final class DiscardingTelemetrySink: TelemetrySink {
    func capture(_ event: String, _ properties: [String: Any]) {}
    func flush() {}
}

private extension AppearanceSetting {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
