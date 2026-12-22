import Foundation

/// Read-only snapshot in reverse page order. Each sealed page is stored oldest first.
nonisolated struct CounterArchiveSnapshot: Sendable {
    let recent: [CounterTicket]
    let pages: [Data]

    func newestFirst() -> [CounterTicket] {
        let decoder = JSONDecoder()
        var result = Array(recent.reversed())
        for data in pages {
            if let page = try? decoder.decode([CounterTicket].self, from: data) {
                result.append(contentsOf: page.reversed())
            }
        }
        return result
    }
}

/// Stores the live manifest and independent, immutable pages of completed tickets.
/// The manifest is committed last, so a failed import never exposes half a kitchen.
@MainActor
protocol CounterBookRepository {
    func readBook() -> Data?
    func saveBook(_ data: Data)
    func readArchive(station: String, page: Int, generation: String?) -> Data?
    func saveArchive(_ data: Data, station: String, page: Int, generation: String?)
    func discardArchives(except generation: String?)
}

/// The nil generation reads the original `nori.counter.archive.<station>.<page>` layout.
/// Restoration stages pages under a fresh namespace before swapping the manifest.
@MainActor
struct DefaultsCounterBookRepository: CounterBookRepository {
    let defaults: UserDefaults
    private let manifest = "nori.counter.book.v1"
    private let originalPages = "nori.counter.archive."
    private let stagedPages = "nori.counter.volume."

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func readBook() -> Data? { defaults.data(forKey: manifest) }
    func saveBook(_ data: Data) { defaults.set(data, forKey: manifest) }

    private func archiveKey(station: String, page: Int, generation: String?) -> String {
        let prefix = generation.map { stagedPages + $0 + "." } ?? originalPages
        return "\(prefix)\(station).\(page)"
    }

    func readArchive(station: String, page: Int, generation: String?) -> Data? {
        defaults.data(forKey: archiveKey(station: station, page: page, generation: generation))
    }

    func saveArchive(_ data: Data, station: String, page: Int, generation: String?) {
        defaults.set(data, forKey: archiveKey(station: station, page: page, generation: generation))
    }

    func discardArchives(except generation: String?) {
        let retainedPrefix = generation.map { stagedPages + $0 + "." }
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(originalPages) || key.hasPrefix(stagedPages) {
            if retainedPrefix.map({ key.hasPrefix($0) }) != true { defaults.removeObject(forKey: key) }
        }
    }
}
