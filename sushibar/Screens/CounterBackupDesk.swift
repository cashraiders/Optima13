import SwiftUI
import UniformTypeIdentifiers

/// FileDocument lets the system choose the destination. Backups never go
/// through the optional reference server.
nonisolated struct CounterBackupDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.json]
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        guard let content = configuration.file.regularFileContents else { throw CounterBackupIssue.unreadable }
        self.data = content
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }

    /// Keep the security scope active through the entire provider read.
    static func load(_ url: URL) throws -> Data {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let input = try FileHandle(forReadingFrom: url)
        defer { try? input.close() }
        var result = Data()
        while let chunk = try input.read(upToCount: 64 * 1024), !chunk.isEmpty {
            guard result.count + chunk.count <= CounterKitchenBackup.maxBytes else { throw CounterBackupIssue.tooLarge }
            result.append(chunk)
        }
        return result
    }
}

struct CounterBackupDesk: View {
    @EnvironmentObject private var kitchen: CounterKitchenContainer
    @State private var export: CounterBackupDocument?
    @State private var showingExport = false
    @State private var showingImport = false
    @State private var importFile: URL?
    @State private var confirmingImport = false
    @State private var confirmingReset = false
    @State private var busy = false
    @State private var status: String?

    var body: some View {
        DeskPage {
            DeskHeading(eyebrow: "On this iPhone", title: "Backups & reset",
                        detail: "Save a JSON copy of every station, recipe, pantry label, ticket and stock edit.")
            DeskPanel {
                Button { prepareExport() } label: {
                    DeskLinkRow(symbol: "square.and.arrow.up", title: "Export backup", accessory: "arrow.up.right")
                }.accessibilityIdentifier("backup.export")
                DeskRule()
                Button { showingImport = true } label: {
                    DeskLinkRow(symbol: "square.and.arrow.down", title: "Import backup")
                }.accessibilityIdentifier("backup.import")
                if busy { ProgressView("Checking kitchen records…") }
                if let status {
                    Text(status).font(.subheadline).foregroundStyle(CounterPalette.muted)
                        .accessibilityIdentifier("backup.status")
                }
            }
            Text("Restoring a backup keeps your current handbook settings. Open tickets resume at the start of their saved prep step.")
                .font(.subheadline).foregroundStyle(CounterPalette.muted)
            DeskSectionLine(title: "Fresh start")
            Button { confirmingReset = true } label: {
                Label("Reset local data", systemImage: "trash")
                    .foregroundStyle(CounterPalette.destructive).frame(minHeight: 44)
            }.accessibilityIdentifier("backup.reset")
        }
        .disabled(busy)
        .buttonStyle(.plain)
        .navigationBarTitleDisplayMode(.inline)
        .fileExporter(isPresented: $showingExport, document: export, contentType: .json, defaultFilename: "Nori Counter Backup") { result in
            defer { export = nil }
            switch result {
            case .success: status = "Kitchen backup saved."
            case .failure(let error): status = error.localizedDescription
            }
        }
        .fileImporter(isPresented: $showingImport, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url):
                importFile = url
                confirmingImport = true
            case .failure(let error): status = error.localizedDescription
            }
        }
        .alert("Replace the kitchen?", isPresented: $confirmingImport) {
            Button("Cancel", role: .cancel) { importFile = nil }
            Button("Restore backup", role: .destructive) { restore() }
        } message: {
            Text("After validation, this file will replace all stations and orders on this iPhone.")
        }
        .alert("Reset this iPhone?", isPresented: $confirmingReset) {
            Button("Cancel", role: .cancel) {}
            Button("Reset kitchen", role: .destructive) { kitchen.resetWorkspace() }
        } message: {
            Text("All local tickets, custom recipes, stock, stations and handbook settings will be erased. The starter kitchen and first-shift guide will return.")
        }
    }

    private func prepareExport() {
        busy = true
        status = nil
        Task {
            defer { busy = false }
            do {
                export = try await CounterBackupDocument(data: kitchen.ledger.exportBackup())
                showingExport = true
            } catch { status = error.localizedDescription }
        }
    }

    private func restore() {
        guard let url = importFile else { return }
        busy = true
        status = nil
        Task {
            defer { busy = false; importFile = nil }
            do {
                let data = try await Task.detached(priority: .userInitiated) { try CounterBackupDocument.load(url) }.value
                try await kitchen.restoreWorkspace(from: data)
            } catch { status = error.localizedDescription }
        }
    }
}
