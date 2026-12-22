import Foundation
import XCTest
@testable import sushibar

@MainActor
private final class SimulatedCounterRoute: NoriConnectionListening {
    private var send: (@MainActor @Sendable (Bool) -> Void)?
    func start(onChange: @escaping @MainActor @Sendable (Bool) -> Void) { send = onChange }
    func stop() { send = nil }
    func reachability(_ value: Bool) { send?(value) }
}

private actor RecordedCounterRequests: NoriReferenceTransport {
    private(set) var handbookOrigins: [URL] = []
    private(set) var priorOrigins: [URL?] = []
    private(set) var planOrigins: [URL] = []
    private var fail = false

    func setOffline() { fail = true }

    func retrieve(from origin: URL, prior: NoriHandbookCopy?) async throws -> NoriHandbookCopy {
        handbookOrigins.append(origin)
        priorOrigins.append(prior?.origin)
        if fail { throw URLError(.notConnectedToInternet) }
        return NoriHandbookCopy(origin: origin, edition: .pocketEdition, checked: Date(), validator: "edition")
    }

    func compareBatch(_ input: NoriBatchInput, at origin: URL) async throws -> NoriVerifiedBatch {
        planOrigins.append(origin)
        if fail { throw URLError(.notConnectedToInternet) }
        return NoriVerifiedBatch(plan: try NoriBatchCadence.calculate(input), source: "Server calculation")
    }
}

private actor SuspendedHandbookResponse: NoriReferenceTransport {
    private var gate: CheckedContinuation<Void, Never>?
    var pending: Bool { gate != nil }

    func retrieve(from origin: URL, prior: NoriHandbookCopy?) async throws -> NoriHandbookCopy {
        await withCheckedContinuation { gate = $0 }
        return NoriHandbookCopy(origin: origin, edition: .pocketEdition, checked: Date(), validator: nil)
    }

    func release() { gate?.resume(); gate = nil }

    func compareBatch(_ input: NoriBatchInput, at origin: URL) async throws -> NoriVerifiedBatch {
        throw NoriBatchIssue.missingFunction
    }
}

/// Each session installs its own response scenario. No request leaves URLProtocol.
private class KitchenWorksheetProtocol: URLProtocol, @unchecked Sendable {
    enum PlanReply { case live, staticOnly, malformed }
    class var planReply: PlanReply { .live }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        guard let url = request.url, url.scheme == NoriServiceSite.origin.scheme,
              url.host == NoriServiceSite.origin.host, url.port == nil else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        var status = 200
        var data = Data()
        var headers = ["Content-Type": "application/json"]
        switch url.path {
        case "/api/v1/batch-plan":
            switch type(of: self).planReply {
            case .staticOnly: status = 405
            case .malformed: data = Data("{}".utf8)
            case .live:
                let plan = try! NoriBatchCadence.calculate(NoriBatchInput())
                data = try! JSONEncoder().encode(plan)
            }
        case "/api/v1/plans/maki.json":
            let plans = (1...48).flatMap { rolls in (1...4).map { mats in
                try! NoriBatchCadence.calculate(NoriBatchInput(style: .maki, rolls: rolls, mats: mats))
            }}
            let encoded = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(plans))
            data = try! JSONSerialization.data(withJSONObject: ["schemaVersion": 1, "plans": encoded])
        case "/api/v1/handbook.json":
            if request.value(forHTTPHeaderField: "If-None-Match") == "\"a\"" {
                status = 304
            } else {
                headers["ETag"] = "\"a\""
                data = Data(#"{"schemaVersion":1,"techniques":[{"id":"seam","group":"Mat","title":"Set the seam","cue":"Close the roll.","steps":["Set the seam down."]}]}"#.utf8)
            }
        default: status = 404
        }
        let http = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        if !data.isEmpty { client?.urlProtocol(self, didLoad: data) }
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

private final class StaticWorksheetProtocol: KitchenWorksheetProtocol, @unchecked Sendable {
    override class var planReply: PlanReply { .staticOnly }
}

private final class MalformedWorksheetProtocol: KitchenWorksheetProtocol, @unchecked Sendable {
    override class var planReply: PlanReply { .malformed }
}

@MainActor
final class CounterNetworkTests: XCTestCase {
    private func transport(_ response: KitchenWorksheetProtocol.Type = KitchenWorksheetProtocol.self) -> NoriHandbookWire {
        let options = URLSessionConfiguration.ephemeral
        options.protocolClasses = [response]
        return NoriHandbookWire(session: URLSession(configuration: options))
    }

    func testCadenceTracksParallelMatsAndPass() throws {
        let solo = try NoriBatchCadence.calculate(.init(style: .maki, rolls: 12, mats: 1))
        let duo = try NoriBatchCadence.calculate(.init(style: .maki, rolls: 12, mats: 2))
        XCTAssertEqual(duo.riceGrams, 1080)
        XCTAssertEqual(duo.noriHalfSheets, 24)
        XCTAssertEqual(duo.firstPlateSeconds, 108)
        XCTAssertEqual(duo.readySeconds, 462)
        XCTAssertLessThan(duo.readySeconds, solo.readySeconds)
        for style in NoriWrapStyle.allCases {
            for rolls in 1...48 {
                for mats in 1...4 {
                    let input = NoriBatchInput(style: style, rolls: rolls, mats: mats)
                    XCTAssertTrue(try NoriBatchCadence.calculate(input).fits(input))
                }
            }
        }
        XCTAssertThrowsError(try NoriBatchCadence.calculate(.init(style: .temaki, rolls: -1, mats: 2)))
    }

    func testProductionServiceAndSharedPolicyContactPage() {
        XCTAssertEqual(NoriServiceSite.origin.absoluteString, "https://sushi.betterecohabits.app")
        XCTAssertEqual(NoriServiceSite.privacyAndContact.absoluteString, "https://www.freeprivacypolicy.com/live/70e4d96a-02e4-473a-88a2-1cafebaec10b")
    }

    func testMalformedHandbookSchemaIsRejected() {
        XCTAssertThrowsError(try NoriHandbookEdition(schemaVersion: 1, techniques: []).checkContents())
        let first = NoriHandbookEdition.pocketEdition.techniques[0]
        XCTAssertThrowsError(try NoriHandbookEdition(schemaVersion: 1, techniques: [first,first]).checkContents())
    }

    func testConditionalHandbookRevalidation() async throws {
        let wire = transport()
        let origin = NoriServiceSite.origin
        let initial = try await wire.retrieve(from: origin, prior: nil)
        let next = try await wire.retrieve(from: origin, prior: initial)
        XCTAssertEqual(next.edition.techniques.first?.id, "seam")
        XCTAssertEqual(next.validator, "\"a\"")
        XCTAssertGreaterThanOrEqual(next.checked, initial.checked)
    }

    func testFunctionAndStaticFallbackReturnEquivalentSchedules() async throws {
        let origin = NoriServiceSite.origin
        let direct = try await transport().compareBatch(.init(), at: origin)
        let fallback = try await transport(StaticWorksheetProtocol.self).compareBatch(.init(), at: origin)
        XCTAssertEqual(direct.plan, fallback.plan)
        XCTAssertEqual(fallback.source, "Published worksheet")
        do {
            _ = try await transport(MalformedWorksheetProtocol.self).compareBatch(.init(), at: origin)
            XCTFail("An invalid server plan passed validation")
        } catch { XCTAssertTrue(error is DecodingError) }
    }

    func testResetDuringDownloadDiscardsStaleResponseAndRestoresOnlineDefault() async throws {
        let suite = "NoriResetRace." + UUID().uuidString
        let db = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { db.removePersistentDomain(forName: suite) }
        let transport = SuspendedHandbookResponse()
        let shelf = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        let flight = Task { await shelf.refresh() }
        for _ in 0..<100 {
            if await transport.pending { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        let pending = await transport.pending
        XCTAssertTrue(pending)
        guard pending else { flight.cancel(); return }
        shelf.restorePocketEdition()
        await transport.release()
        let accepted = await flight.value
        XCTAssertFalse(accepted)
        XCTAssertNil(shelf.copy)
        XCTAssertFalse(shelf.isLoading)
        XCTAssertNil(shelf.issue)
        let restarted = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        XCTAssertNil(restarted.copy)
        XCTAssertTrue(restarted.usesOnlineService)
    }

    func testFirstForegroundReachabilityFetchesProductionHandbookThenReconnects() async throws {
        let name = "NoriFirstForeground." + UUID().uuidString
        let db = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { db.removePersistentDomain(forName: name) }
        let observer = SimulatedCounterRoute()
        let transport = RecordedCounterRequests()
        let shelf = NoriHandbookShelfModel(defaults: db, wire: transport, listener: observer)
        XCTAssertTrue(shelf.usesOnlineService)
        XCTAssertNil(shelf.copy)
        shelf.setForeground(true)
        observer.reachability(false)
        observer.reachability(true)
        for _ in 0..<200 where shelf.copy == nil { try await Task.sleep(for: .milliseconds(5)) }
        XCTAssertEqual(shelf.copy?.origin, NoriServiceSite.origin)
        shelf.storeWorksheet(.init(style: .temaki, rolls: 4, mats: 1))
        observer.reachability(true)
        await transport.setOffline()
        observer.reachability(false)
        observer.reachability(true)
        for _ in 0..<200 where shelf.issue == nil { try await Task.sleep(for: .milliseconds(5)) }
        XCTAssertNotNil(shelf.issue)
        XCTAssertEqual(shelf.copy?.origin, NoriServiceSite.origin)
        let calls = await transport.handbookOrigins
        let priors = await transport.priorOrigins
        XCTAssertEqual(calls, [NoriServiceSite.origin, NoriServiceSite.origin])
        XCTAssertEqual(priors, [nil, NoriServiceSite.origin])
        let restarted = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        XCTAssertEqual(restarted.copy?.origin, NoriServiceSite.origin)
        XCTAssertEqual(restarted.batchInput.rolls, 4)
        restarted.restorePocketEdition()
        let clean = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        XCTAssertNil(clean.copy)
        XCTAssertTrue(clean.usesOnlineService)
        XCTAssertEqual(clean.batchInput, NoriBatchInput())
        XCTAssertEqual(clean.edition.techniques.count, 12)
    }

    func testProductionBatchComparisonWorksBeforeAnyHandbookDownload() async throws {
        let name = "NoriFirstWorksheet." + UUID().uuidString
        let db = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { db.removePersistentDomain(forName: name) }
        let transport = RecordedCounterRequests()
        let shelf = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        let input = NoriBatchInput(style: .temaki, rolls: 3, mats: 2)
        let result = try await shelf.compareBatch(input)
        XCTAssertEqual(result.plan, try NoriBatchCadence.calculate(input))
        let calls = await transport.planOrigins
        XCTAssertEqual(calls, [NoriServiceSite.origin])
        XCTAssertNil(shelf.copy)
        await transport.setOffline()
        let refreshed = await shelf.refresh()
        XCTAssertFalse(refreshed)
        XCTAssertNotNil(shelf.issue)
        XCTAssertNil(shelf.copy)
        XCTAssertEqual(shelf.edition.techniques.count, NoriHandbookEdition.pocketEdition.techniques.count)
        do {
            _ = try await shelf.compareBatch(input)
            XCTFail("Offline transport returned a remote comparison")
        } catch { XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet) }
        XCTAssertTrue(try NoriBatchCadence.calculate(input).fits(input))
    }

    func testDisconnectPersistsAndManualRefreshReenablesProductionService() async throws {
        let name = "NoriOfflineChoice." + UUID().uuidString
        let db = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { db.removePersistentDomain(forName: name) }
        let transport = RecordedCounterRequests()
        let initial = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        let saved = await initial.refresh()
        XCTAssertTrue(saved)
        initial.disconnectReference()
        let route = SimulatedCounterRoute()
        let restarted = NoriHandbookShelfModel(defaults: db, wire: transport, listener: route)
        XCTAssertFalse(restarted.usesOnlineService)
        XCTAssertNil(restarted.copy)
        restarted.setForeground(true)
        route.reachability(true)
        do {
            _ = try await restarted.compareBatch(.init())
            XCTFail("Network comparison ran while online service was disabled")
        } catch { }
        let plannerCalls = await transport.planOrigins
        let reads = await transport.handbookOrigins
        XCTAssertTrue(plannerCalls.isEmpty)
        XCTAssertEqual(reads, [NoriServiceSite.origin])
        let enabled = await restarted.refresh()
        XCTAssertTrue(enabled)
        XCTAssertTrue(restarted.usesOnlineService)
        let next = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        XCTAssertTrue(next.usesOnlineService)
        XCTAssertEqual(next.copy?.origin, NoriServiceSite.origin)
        next.disconnectReference()
        next.restorePocketEdition()
        let afterReset = NoriHandbookShelfModel(defaults: db, wire: transport, listener: SimulatedCounterRoute())
        XCTAssertTrue(afterReset.usesOnlineService)
        XCTAssertNil(afterReset.copy)
    }

    func testCustomOriginFromPreviousInstallationIsNeverReused() async throws {
        let name = "NoriLegacyOrigin." + UUID().uuidString
        let db = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { db.removePersistentDomain(forName: name) }
        let oldSite = try XCTUnwrap(URL(string: "https://old-kitchen.invalid"))
        let oldCopy = NoriHandbookCopy(origin: oldSite, edition: .pocketEdition, checked: Date(), validator: "old-edition")
        db.set(try JSONEncoder().encode(oldCopy), forKey: "NoriCounter.Handbook.SavedCopy.v1")
        let recorded = RecordedCounterRequests()
        let shelf = NoriHandbookShelfModel(defaults: db, wire: recorded, listener: SimulatedCounterRoute())
        XCTAssertNil(shelf.copy)
        XCTAssertNil(db.data(forKey: "NoriCounter.Handbook.SavedCopy.v1"))
        let refreshed = await shelf.refresh()
        XCTAssertTrue(refreshed)
        let urls = await recorded.handbookOrigins
        let prior = await recorded.priorOrigins
        XCTAssertEqual(urls, [NoriServiceSite.origin])
        XCTAssertEqual(prior, [nil])
        XCTAssertEqual(shelf.copy?.origin, NoriServiceSite.origin)
    }
}
