import SwiftUI
import StoreKit

/// StoreKit chooses whether a sheet is appropriate. The button also gives
/// visible feedback when system settings or a distribution build suppress it.
@MainActor
enum CounterReviewRequest {
    static func send(in scene: UIWindowScene) {
        if #available(iOS 18.0, *) {
            AppStore.requestReview(in: scene)
        } else {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}

struct CounterSettingsScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @State private var reviewStatus: String?

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "Nori Counter", title: "Settings")
            DeskSectionLine(title: "Service")
            DeskPanel {
                NavigationLink { StationSetupScreen() } label: {
                    DeskLinkRow(symbol: "storefront", title: "Station setup", detail: ledger.activeStation.name)
                }.accessibilityIdentifier("settings.stations")
                DeskRule()
                NavigationLink { CounterServiceReportScreen() } label: {
                    DeskLinkRow(symbol: "chart.bar.xaxis", title: "Shift report", detail: "Compare tickets and rolls by day")
                }.accessibilityIdentifier("settings.report")
                DeskRule()
                NavigationLink { NoriBatchPlannerScreen() } label: {
                    DeskLinkRow(symbol: "timer", title: "Batch planner", detail: "Plan the mat count and prep time")
                }.accessibilityIdentifier("settings.planner")
                DeskRule()
                NavigationLink { NoriReferenceShelf() } label: {
                    DeskLinkRow(symbol: "book.closed", title: "Prep handbook", detail: "Techniques and offline access")
                }.accessibilityIdentifier("settings.handbook")
            }.buttonStyle(.plain)
            DeskSectionLine(title: "Workspace")
            DeskPanel {
                NavigationLink { CounterBackupDesk() } label: {
                    DeskLinkRow(symbol: "externaldrive", title: "Backups & reset", detail: "Export or restore your kitchen")
                }.accessibilityIdentifier("settings.backups")
            }.buttonStyle(.plain)
            DeskSectionLine(title: "About & privacy")
            DeskPanel {
                NavigationLink { CounterImprintScreen() } label: {
                    DeskLinkRow(symbol: "info.circle", title: "About Nori Counter", detail: "App details and local data policy")
                }.accessibilityIdentifier("settings.about")
                DeskRule()
                Button {
                    if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
                        .first(where: { $0.activationState == .foregroundActive && $0.keyWindow != nil }) {
                        CounterReviewRequest.send(in: scene)
                        reviewStatus = "Review requested. iOS controls when the rating sheet appears."
                    } else {
                        reviewStatus = "Return to the app to request a review."
                    }
                } label: {
                    DeskLinkRow(symbol: "star", title: "Rate App", detail: reviewStatus, accessory: "arrow.up.right")
                }.accessibilityIdentifier("settings.rate")
                DeskRule()
                Link(destination: NoriServiceSite.privacyAndContact) {
                    DeskLinkRow(symbol: "hand.raised", title: "Privacy Policy", accessory: "arrow.up.right")
                }.accessibilityIdentifier("settings.privacy")
                DeskRule()
                Link(destination: NoriServiceSite.privacyAndContact) {
                    DeskLinkRow(symbol: "envelope", title: "Contact Us", detail: "Email details at the end of the policy", accessory: "arrow.up.right")
                }.accessibilityIdentifier("settings.contact")
            }.buttonStyle(.plain)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StationSetupScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @State private var adding = false

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "Kitchen setup", title: "Stations",
                        detail: "Choose the location you’re working from.")
            DeskSectionLine(title: "Service locations", detail: "\(ledger.stations.count)")
            DeskPanel {
                ForEach(ledger.stations) { station in
                    if station.id != ledger.stations.first?.id { DeskRule() }
                    Button {
                        ledger.selectStation(id: station.id)
                    } label: {
                        HStack(spacing: CounterSpace.s12) {
                            Image(systemName: "storefront")
                                .foregroundStyle(CounterPalette.teal)
                            Text(station.name)
                                .font(.body.weight(.medium))
                                .multilineTextAlignment(.leading)
                            Spacer()
                            if station.id == ledger.selectedStationID {
                                Label("Active", systemImage: "checkmark.circle.fill")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(CounterPalette.teal)
                            }
                        }
                        .contentShape(Rectangle())
                        .frame(minHeight: 40)
                    }
                    .buttonStyle(.plain)
                }
                DeskRule()
                Button { adding = true } label: {
                    DeskTextButton(title: "Add location", symbol: "plus")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("station.add")
            }
            DeskSectionLine(title: "Equipment", detail: ledger.activeStation.name)
            DeskPanel {
                ForEach(NoriLedger.equipmentOptions, id: \.self) { name in
                    if name != NoriLedger.equipmentOptions.first { DeskRule() }
                    Toggle(isOn: Binding(get: { ledger.activeStation.equipment.contains(name) }, set: { enabled in
                        if enabled != ledger.activeStation.equipment.contains(name) {
                            ledger.toggleEquipment(name)
                        }
                    })) {
                        VStack(alignment: .leading, spacing: CounterSpace.s4) {
                            Text(name).font(.body.weight(.medium))
                            Text(NoriLedger.equipmentEffect(name))
                                .font(.caption).foregroundStyle(CounterPalette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .tint(CounterPalette.teal)
                    .frame(minHeight: 40)
                }
            }
        }
        .sheet(isPresented: $adding) {
            NavigationStack { NewStationScreen() }
                .presentationDragIndicator(.visible)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct NewStationScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var problem: String?
    @FocusState private var typing: Bool

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "Service locations", title: "New station")
            DeskPanel {
                DeskCaption(text: "Station name")
                TextField("e.g. Market Counter", text: $name, prompt: Text("e.g. Market Counter").foregroundStyle(CounterPalette.muted))
                    .font(.headline)
                    .focused($typing)
                    .submitLabel(.done)
                    .onChange(of: name) { _, value in
                        if value.count > 40 { name = String(value.prefix(40)) }
                        problem = nil
                    }
            }
            if let problem { DeskMessage(text: problem) }
            Button {
                typing = false
                if let issue = ledger.addStation(name: name) { problem = issue }
                else { dismiss() }
            } label: {
                DeskPrimaryLabel(title: "Open station", symbol: "arrow.right")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("station.save")
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CounterImprintScreen: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "About   /   Version " + version, title: "Nori Counter")
            Text("A working notebook for a sushi counter. Write a ticket, portion the ingredients, follow the roll through prep, and record service at the pass.")
                .font(.body)
            DeskSectionLine(title: "Local data policy")
            DeskPanel {
                Label("Your shift stays on this device", systemImage: "lock")
                    .font(.headline).foregroundStyle(CounterPalette.teal)
                Text("Nori Counter stores tickets, pantry labels, station settings and recipes on this device. Your shift report is calculated on this device. The developer collects no personal records.")
                    .font(.subheadline)
                Text("The app checks for handbook updates when you open it or reconnect. Select Use bundled edition in Prep handbook to turn off updates. Checking a batch plan shares the roll style, roll count and mat count. Tickets and recipes stay local unless you export a backup. External links open in your browser.")
                    .font(.subheadline)
            }
            DeskSectionLine(title: "Working a shift")
            VStack(alignment: .leading, spacing: CounterSpace.s16) {
                RecipeMethodBlurb(name: "Set up", text: "Choose a station, check the batch labels in Pantry, then choose the recipes on your Menu.")
                RecipeMethodBlurb(name: "Prepare", text: "Open a ticket on the Station tab and record each step as the kitchen completes it.")
                RecipeMethodBlurb(name: "Close a ticket", text: "Mark the plated order as served to move it to service history.")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct RecipeMethodBlurb: View {
    var name: String
    var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s4) {
            Text(name).font(.headline)
            Text(text).font(.subheadline).foregroundStyle(CounterPalette.muted)
        }
    }
}
