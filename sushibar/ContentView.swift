import SwiftUI
import Combine

enum CounterTab: Hashable {
    case station, pantry, menu, settings
}

enum CounterDestination: Hashable {
    case ticket(String), composer, archive(served: Bool), stations, batchWatch, report
}

/// Owns the service stack. A restored workspace gets fresh navigation roots,
/// including stacks in tabs that were offscreen during the restore.
@MainActor
final class CounterCoordinator: ObservableObject {
    @Published var tab: CounterTab = .station
    @Published var stationPath: [CounterDestination] = []
    @Published private(set) var workspaceID = UUID()

    func openTicket(_ id: String) {
        stationPath.append(.ticket(id))
    }

    func composeTicket() {
        stationPath.append(.composer)
    }

    func openArchive(served: Bool = false) {
        stationPath.append(.archive(served: served))
    }

    func configureStation() {
        stationPath.append(.stations)
    }

    func switchDesk(_ desk: CounterTab) {
        tab = desk
    }

    func reloadWorkspace() {
        stationPath.removeAll()
        tab = .station
        workspaceID = UUID()
    }
}

extension EnvironmentValues {
    @Entry var counterPreferences: UserDefaults = .standard
}

/// The composition root supplies the same preferences domain to the ledger,
/// network cache, prep controller and first-run state.
@MainActor
final class CounterKitchenContainer: ObservableObject {
    static let tourKey = "nori.introduction.completed.v1"
    let defaults: UserDefaults
    let ledger: NoriLedger
    let handbook: NoriHandbookShelfModel
    let coordinator = CounterCoordinator()
    @Published private(set) var toured: Bool

    init(defaults: UserDefaults) {
        self.defaults = defaults
        ledger = NoriLedger(repository: DefaultsCounterBookRepository(defaults: defaults))
        handbook = NoriHandbookShelfModel(defaults: defaults)
        toured = defaults.bool(forKey: Self.tourKey)
    }

    static func launch() -> CounterKitchenContainer {
        #if DEBUG
        // Every UI test owns a separate preferences suite, including destructive reset tests.
        if let suite = ProcessInfo.processInfo.environment["NORI_XCTEST_SUITE"],
           let id = UUID(uuidString: suite), let isolated = UserDefaults(suiteName: "NoriTests." + id.uuidString) {
            return CounterKitchenContainer(defaults: isolated)
        }
        #endif
        return CounterKitchenContainer(defaults: .standard)
    }

    func finishIntroduction() {
        defaults.set(true, forKey: Self.tourKey)
        toured = true
    }

    func resetWorkspace() {
        handbook.restorePocketEdition()
        ledger.resetCounter()
        defaults.removeObject(forKey: Self.tourKey)
        toured = false
        clearPrepAndNavigation()
    }

    func restoreWorkspace(from data: Data) async throws {
        try await ledger.importBackup(data)
        clearPrepAndNavigation()
    }

    private func clearPrepAndNavigation() {
        defaults.removeObject(forKey: MakiBenchNotebook.key)
        coordinator.reloadWorkspace()
    }
}

struct ContentView: View {
    @StateObject private var kitchen = CounterKitchenContainer.launch()
    @State private var preparing = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if preparing {
                CounterOpeningScreen()
            } else if !kitchen.toured {
                CounterIntroductionScreen {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
                        kitchen.finishIntroduction()
                    }
                }
            } else {
                CounterDesks(coordinator: kitchen.coordinator)
            }
        }
        .task {
            guard preparing else { return }
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 250 : 1150))
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { preparing = false }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            kitchen.ledger.objectWillChange.send()
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            kitchen.handbook.setForeground(phase == .active)
            if phase == .active { kitchen.ledger.objectWillChange.send() }
        }
        .environmentObject(kitchen)
        .environmentObject(kitchen.handbook)
        .environmentObject(kitchen.ledger)
        .environmentObject(kitchen.coordinator)
        .environment(\.counterPreferences, kitchen.defaults)
        .environment(\.locale, Locale(identifier: "en_US"))
        .tint(CounterPalette.orange)
        .preferredColorScheme(.dark)
    }
}

private struct CounterDesks: View {
    @ObservedObject var coordinator: CounterCoordinator

    var body: some View {
        TabView(selection: $coordinator.tab) {
            NavigationStack(path: $coordinator.stationPath) {
                CounterStationBoard()
                    .navigationDestination(for: CounterDestination.self) { place in
                        switch place {
                        case .ticket(let id): TicketWorkbenchScreen(ticketID: id)
                        case .composer: TicketComposerScreen()
                        case .archive(let served): CounterArchiveScreen(showingServed: served)
                        case .stations: StationSetupScreen()
                        case .batchWatch: PantryDeskScreen(checkDatesFirst: true)
                        case .report: CounterServiceReportScreen()
                        }
                    }
            }
            .tag(CounterTab.station)
            .tabItem { Label("Station", systemImage: "square.grid.2x2.fill") }

            NavigationStack { PantryDeskScreen() }
                .tag(CounterTab.pantry)
                .tabItem { Label("Pantry", systemImage: "shippingbox") }

            NavigationStack { RecipeDeskScreen() }
                .tag(CounterTab.menu)
                .tabItem { Label("Menu", systemImage: "book.pages") }

            NavigationStack { CounterSettingsScreen() }
                .tag(CounterTab.settings)
                .tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
        }
        .id(coordinator.workspaceID)
        .toolbarColorScheme(.dark, for: .tabBar)
    }
}
