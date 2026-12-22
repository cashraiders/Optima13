import Foundation
import Combine

/// The service hosts the handbook and worksheets. The publisher's policy includes Contact Us.
/// A downloaded edition never controls the next request's destination.
nonisolated enum NoriServiceSite {
    static let origin = URL(string: "https://sushi.betterecohabits.app")!
    static let privacyAndContact = URL(string: "https://www.freeprivacypolicy.com/live/70e4d96a-02e4-473a-88a2-1cafebaec10b")!
}

nonisolated enum NoriPrepBench: String, CaseIterable, Codable, Sendable {
    case board = "Board"
    case mat = "Mat"
    case pass = "Pass"

    var symbol: String {
        switch self {
        case .board: "square.split.2x1"
        case .mat: "square.grid.3x2"
        case .pass: "bell"
        }
    }
}

nonisolated struct NoriPrepTechnique: Codable, Identifiable, Sendable {
    let id: String
    let group: NoriPrepBench
    let title: String
    let cue: String
    let steps: [String]
}

nonisolated struct NoriHandbookEdition: Codable, Sendable {
    let schemaVersion: Int
    let techniques: [NoriPrepTechnique]

    func checkContents() throws {
        guard schemaVersion == 1, (1...60).contains(techniques.count),
              Set(techniques.map(\.id)).count == techniques.count else {
            throw NoriHandbookIssue.format
        }
        let slugCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
        for technique in techniques {
            let readable = [technique.title, technique.cue] + technique.steps
            guard (1...72).contains(technique.id.count),
                  technique.id.unicodeScalars.allSatisfy(slugCharacters.contains),
                  technique.title.count <= 100, technique.cue.count <= 300,
                  (1...8).contains(technique.steps.count),
                  readable.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 700 })
            else { throw NoriHandbookIssue.format }
        }
    }
}

nonisolated enum NoriHandbookIssue: LocalizedError {
    case offline, server, format

    var errorDescription: String? {
        switch self {
        case .offline: "The bundled edition is in use. Turn on updates to check a batch online."
        case .server: "The handbook service is unavailable. Try again later."
        case .format: "This site's response is not a supported prep handbook."
        }
    }
}

nonisolated struct NoriHandbookCopy: Codable, Sendable {
    let origin: URL
    let edition: NoriHandbookEdition
    let checked: Date
    let validator: String?
}

private final class NoriHandbookRedirectGuard: NSObject, URLSessionTaskDelegate {
    nonisolated func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}

actor NoriHandbookWire: NoriReferenceTransport {
    private let session: URLSession

    init() {
        let options = URLSessionConfiguration.ephemeral
        options.httpCookieStorage = nil
        options.httpShouldSetCookies = false
        options.urlCredentialStorage = nil
        options.urlCache = nil
        options.timeoutIntervalForRequest = 12
        options.timeoutIntervalForResource = 20
        session = URLSession(configuration: options, delegate: NoriHandbookRedirectGuard(), delegateQueue: nil)
    }

    init(session: URLSession) { self.session = session }

    deinit { session.invalidateAndCancel() }

    func retrieve(from origin: URL, prior: NoriHandbookCopy?) async throws -> NoriHandbookCopy {
        let endpoint = origin.appending(path: "api/v1/handbook.json")
        let sameSite = prior?.origin == origin ? prior : nil
        var request = URLRequest(url: endpoint)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("NoriCounter-Handbook", forHTTPHeaderField: "User-Agent")
        if let validator = sameSite?.validator {
            request.setValue(validator, forHTTPHeaderField: "If-None-Match")
        }
        let (bytes, result) = try await session.bytes(for: request)
        guard let http = result as? HTTPURLResponse else { throw NoriHandbookIssue.server }
        if http.statusCode == 304, let sameSite {
            return NoriHandbookCopy(origin: origin, edition: sameSite.edition, checked: Date(), validator: sameSite.validator)
        }
        guard http.statusCode == 200 else { throw NoriHandbookIssue.server }
        let maximumBytes = 192 * 1024
        guard result.mimeType?.lowercased() == "application/json",
              result.expectedContentLength <= maximumBytes else { throw NoriHandbookIssue.format }
        var body = Data()
        for try await byte in bytes {
            guard body.count < maximumBytes else { throw NoriHandbookIssue.format }
            body.append(byte)
        }
        try Task.checkCancellation()
        guard let edition = try? JSONDecoder().decode(NoriHandbookEdition.self, from: body) else {
            throw NoriHandbookIssue.format
        }
        try edition.checkContents()
        let tag = http.value(forHTTPHeaderField: "ETag").flatMap { $0.count <= 256 ? $0 : nil }
        return NoriHandbookCopy(origin: origin, edition: edition, checked: Date(), validator: tag)
    }
    /// A static Netlify Drop exposes the same schedule rows via public GET worksheets.
    func compareBatch(_ input: NoriBatchInput, at origin: URL) async throws -> NoriVerifiedBatch {
        guard input.isValid else { throw NoriBatchIssue.input }
        var request = URLRequest(url: origin.appending(path: "api/v1/batch-plan"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(input)
        do {
            let body = try await planningData(request, limit: 4096)
            let plan = try JSONDecoder().decode(NoriBatchPlan.self, from: body)
            guard plan.fits(input) else { throw NoriBatchIssue.malformed }
            return NoriVerifiedBatch(plan: plan, source: "Server calculation")
        } catch NoriBatchIssue.missingFunction {
            let url = origin.appending(path: "api/v1/plans/" + input.style.rawValue + ".json")
            let body = try await planningData(URLRequest(url: url), limit: 131072)
            let table = try JSONDecoder().decode(NoriWorksheetGrid.self, from: body)
            guard table.schemaVersion == 1, table.plans.count == 192,
                  let match = table.plans.first(where: { $0.fits(input) }) else { throw NoriBatchIssue.malformed }
            return NoriVerifiedBatch(plan: match, source: "Published worksheet")
        }
    }

    private func planningData(_ input: URLRequest, limit: Int) async throws -> Data {
        var request = input
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("NoriCounter-Planner", forHTTPHeaderField: "User-Agent")
        let (bytes, result) = try await session.bytes(for: request)
        guard let http = result as? HTTPURLResponse else { throw NoriHandbookIssue.server }
        if [404, 405, 501].contains(http.statusCode) { throw NoriBatchIssue.missingFunction }
        guard http.statusCode == 200, http.mimeType == "application/json", http.expectedContentLength <= limit
        else { throw NoriBatchIssue.malformed }
        var body = Data()
        for try await byte in bytes {
            guard body.count < limit else { throw NoriBatchIssue.malformed }
            body.append(byte)
        }
        try Task.checkCancellation()
        return body
    }

}

@MainActor
final class NoriHandbookShelfModel: ObservableObject {
    @Published private(set) var copy: NoriHandbookCopy?
    @Published private(set) var isLoading = false
    @Published private(set) var issue: String?
    private let defaults: UserDefaults
    private let wire: any NoriReferenceTransport
    private let listener: any NoriConnectionListening
    @Published private(set) var usesOnlineService: Bool
    private let offlineKey = "NoriCounter.Handbook.BundledOnly.v1"
    private let plannerKey = "NoriCounter.Planner.Input.v1"
    @Published private(set) var batchInput = NoriBatchInput()
    private var foreground = false
    private var connectionEpoch = UUID()
    private var retrievalEpoch = UUID()
    private var automaticRefresh: Task<Void, Never>?
    private var previouslyReachable = false
    private let shelfKey = "NoriCounter.Handbook.SavedCopy.v1"

    var edition: NoriHandbookEdition { copy?.edition ?? .pocketEdition }

    init(defaults: UserDefaults = .standard, wire: any NoriReferenceTransport = NoriHandbookWire(),
         listener: (any NoriConnectionListening)? = nil) {
        self.defaults = defaults
        self.wire = wire
        self.listener = listener ?? NoriPathListener()
        usesOnlineService = !defaults.bool(forKey: offlineKey)
        if let blob = defaults.data(forKey: plannerKey),
           let saved = try? JSONDecoder().decode(NoriBatchInput.self, from: blob), saved.isValid {
            batchInput = saved
        }
        if usesOnlineService, let snapshot = defaults.data(forKey: shelfKey),
           let saved = try? JSONDecoder().decode(NoriHandbookCopy.self, from: snapshot),
           (try? saved.edition.checkContents()) != nil,
           saved.origin == NoriServiceSite.origin {
            copy = saved
        } else {
            // Discard legacy custom-server data, including its conditional request tag.
            defaults.removeObject(forKey: shelfKey)
        }
    }

    func storeWorksheet(_ value: NoriBatchInput) {
        guard value.isValid, let encoded = try? JSONEncoder().encode(value) else { return }
        batchInput = value
        defaults.set(encoded, forKey: plannerKey)
    }

    func compareBatch(_ input: NoriBatchInput) async throws -> NoriVerifiedBatch {
        guard usesOnlineService else { throw NoriHandbookIssue.offline }
        let epoch = connectionEpoch
        let result = try await wire.compareBatch(input, at: NoriServiceSite.origin)
        guard usesOnlineService, epoch == connectionEpoch else { throw CancellationError() }
        return result
    }

    func setForeground(_ active: Bool) {
        guard foreground != active else { return }
        foreground = active
        observeConnection()
    }

    /// The first available path fetches an edition even on a fresh install.
    /// Later callbacks refresh only after a real reconnection or foreground entry.
    private func observeConnection(checkedJustNow: Bool = false) {
        let epoch = UUID()
        connectionEpoch = epoch
        listener.stop()
        automaticRefresh?.cancel()
        automaticRefresh = nil
        previouslyReachable = checkedJustNow
        guard foreground, usesOnlineService else { return }
        listener.start { [weak self] reachable in
            guard let self, self.connectionEpoch == epoch else { return }
            let needsRefresh = reachable && !self.previouslyReachable
            self.previouslyReachable = reachable
            if needsRefresh {
                self.automaticRefresh = Task { [weak self] in
                    guard let self, !Task.isCancelled, self.connectionEpoch == epoch else { return }
                    _ = await self.refresh()
                }
            }
        }
    }

    func restorePocketEdition() {
        clearEdition(online: true)
        defaults.removeObject(forKey: plannerKey)
        batchInput = NoriBatchInput()
    }

    func disconnectReference() {
        clearEdition(online: false)
    }

    private func clearEdition(online: Bool) {
        retrievalEpoch = UUID()
        isLoading = false
        defaults.removeObject(forKey: shelfKey)
        copy = nil
        usesOnlineService = online
        if online { defaults.removeObject(forKey: offlineKey) }
        else { defaults.set(true, forKey: offlineKey) }
        observeConnection()
        issue = nil
    }

    /// Keep the bundled edition or the last validated response available during refresh.
    func refresh() async -> Bool {
        guard !isLoading, !Task.isCancelled else { return false }
        if !usesOnlineService {
            usesOnlineService = true
            defaults.removeObject(forKey: offlineKey)
            observeConnection(checkedJustNow: true)
        }
        issue = nil
        isLoading = true
        let epoch = UUID()
        retrievalEpoch = epoch
        defer { if epoch == retrievalEpoch { isLoading = false } }
        do {
            let saved = try await wire.retrieve(from: NoriServiceSite.origin, prior: copy)
            try Task.checkCancellation()
            guard retrievalEpoch == epoch else { return false }
            guard saved.origin == NoriServiceSite.origin else { throw NoriHandbookIssue.format }
            defaults.set(try JSONEncoder().encode(saved), forKey: shelfKey)
            copy = saved
            return true
        } catch {
            if !Task.isCancelled && epoch == retrievalEpoch {
                let reason = (error as? NoriHandbookIssue)?.errorDescription
                issue = (reason ?? "The handbook could not be downloaded. Check your connection and try again.")
                    + " Your current edition is still available."
            }
            return false
        }
    }
}
