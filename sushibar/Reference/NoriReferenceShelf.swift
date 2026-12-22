import SwiftUI

struct NoriReferenceShelf: View {
    @EnvironmentObject private var shelf: NoriHandbookShelfModel
    @State private var bench: NoriPrepBench?
    @State private var openTechnique: String?
    @State private var showsSource = false

    private var visibleTechniques: [NoriPrepTechnique] {
        shelf.edition.techniques.filter { bench == nil || $0.group == bench }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CounterSpace.s22) {
                VStack(alignment: .leading, spacing: CounterSpace.s8) {
                    Text("Prep handbook")
                        .font(.system(.largeTitle, design: .default, weight: .bold))
                        .foregroundStyle(CounterPalette.ink)
                        .accessibilityAddTraits(.isHeader)
                    HStack(spacing: CounterSpace.s7) {
                        Image(systemName: shelf.copy == nil ? "books.vertical" : "arrow.down.circle")
                        Text(shelf.copy == nil ? "POCKET EDITION" : "SAVED EDITION")
                        Text("·")
                        Text("\(shelf.edition.techniques.count) TECHNIQUES")
                    }
                    .font(.system(.caption, design: .monospaced, weight: .semibold))
                    .foregroundStyle(CounterPalette.orange)
                }
                VStack(alignment: .leading, spacing: CounterSpace.s12) {
                    Picker("Work area", selection: $bench) {
                        Text("All").tag(Optional<NoriPrepBench>.none)
                        ForEach(NoriPrepBench.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(Optional(item))
                        }
                    }
                    .pickerStyle(.segmented)
                    if visibleTechniques.isEmpty {
                        Text("This edition has no techniques for this work area.")
                            .foregroundStyle(CounterPalette.muted)
                            .padding(.vertical, CounterSpace.s16)
                    }
                    ForEach(visibleTechniques) { item in
                        techniqueRow(item)
                        Divider().overlay(CounterPalette.line)
                    }
                }
            }
            .padding(.horizontal, CounterSpace.s22)
            .padding(.top, CounterSpace.s12)
            .padding(.bottom, CounterSpace.s28)
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background { KitchenPaper() }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showsSource = true
                } label: { Label("Source", systemImage: "externaldrive.connected.to.line.below").labelStyle(.titleOnly) }
                .tint(CounterPalette.orange)
            }
        }
        .sheet(isPresented: $showsSource) { NoriHandbookSourcePanel(shelf: shelf) }
    }

    private func techniqueRow(_ item: NoriPrepTechnique) -> some View {
        let expanded = openTechnique == item.id
        return VStack(alignment: .leading, spacing: CounterSpace.s12) {
            Button {
                openTechnique = expanded ? nil : item.id
            } label: {
                HStack(alignment: .center, spacing: CounterSpace.s14) {
                    Image(systemName: item.group.symbol)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(CounterPalette.teal)
                        .frame(width: 38, height: 38)
                        .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r10))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: CounterSpace.s3) {
                        Text(item.group.rawValue.uppercased())
                            .font(.system(.caption2, design: .monospaced, weight: .bold))
                            .tracking(1).foregroundStyle(CounterPalette.muted)
                        Text(verbatim: item.title)
                            .font(.system(.headline, design: .default, weight: .semibold))
                            .foregroundStyle(CounterPalette.ink)
                    }
                    Spacer(minLength: CounterSpace.s4)
                    Image(systemName: expanded ? "minus" : "plus")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(CounterPalette.orange)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            if expanded {
                VStack(alignment: .leading, spacing: CounterSpace.s11) {
                    Text(verbatim: item.cue)
                        .font(.subheadline.weight(.medium)).foregroundStyle(CounterPalette.teal)
                    ForEach(Array(item.steps.enumerated()), id: \.offset) { index, text in
                        HStack(alignment: .firstTextBaseline, spacing: CounterSpace.s10) {
                            Text(String(format: "%02d", index + 1))
                                .font(.system(.caption, design: .monospaced, weight: .bold))
                                .foregroundStyle(CounterPalette.orange)
                            Text(verbatim: text).font(.subheadline).foregroundStyle(CounterPalette.ink)
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(CounterSpace.s14).frame(maxWidth: .infinity, alignment: .leading)
                .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
            }
        }
    }
}

struct NoriHandbookSourcePanel: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var shelf: NoriHandbookShelfModel
    @State private var request: UUID?

    var body: some View {
        NavigationStack {
            DeskPage {
                DeskHeading(eyebrow: "Nori Counter", title: "Handbook source")
                DeskPanel {
                    Label(shelf.copy == nil ? "Pocket edition" : "Saved edition", systemImage: "books.vertical")
                        .font(.headline)
                    if let saved = shelf.copy {
                        Text("Last checked \(saved.checked.formatted(date: .abbreviated, time: .shortened)). This copy is available offline.")
                            .foregroundStyle(CounterPalette.muted)
                    } else {
                        Text("All 12 techniques are available on this iPhone, even without a connection.")
                            .foregroundStyle(CounterPalette.muted)
                    }
                    DeskRule()
                    Link(destination: NoriServiceSite.origin) {
                        DeskLinkRow(symbol: "globe", title: NoriServiceSite.origin.host() ?? "Nori Counter",
                                    detail: "Open the handbook website", accessory: "arrow.up.right")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("handbook.site")
                }
                Text(shelf.usesOnlineService
                     ? "The handbook updates when you open the app or reconnect. Your tickets, recipes and stock stay on this iPhone."
                     : "Automatic updates and online batch checks are off. Connect to get the latest handbook and check batch plans.")
                    .font(.subheadline).foregroundStyle(CounterPalette.muted)
                if let issue = shelf.issue {
                    DeskMessage(text: issue)
                }
                Button { request = UUID() } label: {
                    DeskPrimaryLabel(title: shelf.isLoading ? "Loading handbook…" : (shelf.usesOnlineService ? "Refresh handbook" : "Connect and load"),
                                     symbol: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .disabled(shelf.isLoading)
                .accessibilityIdentifier("handbook.refresh")
                if shelf.usesOnlineService {
                    Button("Use bundled edition") {
                        shelf.disconnectReference()
                        dismiss()
                    }
                    .accessibilityIdentifier("handbook.offline")
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
        .task(id: request) {
            guard request != nil else { return }
            if await shelf.refresh() { dismiss() }
        }
    }
}
