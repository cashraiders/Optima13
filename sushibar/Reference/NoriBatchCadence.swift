import Foundation

nonisolated enum NoriWrapStyle: String, Codable, CaseIterable, Sendable {
    case maki, uramaki, temaki

    var title: String { rawValue.capitalized }
    var measures: (rice: Int, halves: Int, pieces: Int, slice: Int, roll: Int, plate: Int) {
        switch self {
        case .maki: (90, 2, 8, 24, 66, 18)
        case .uramaki: (110, 2, 8, 30, 91, 22)
        case .temaki: (55, 1, 1, 19, 35, 11)
        }
    }
}

/// A worksheet contains only a standard roll style, serving volume and staffed workspaces.
nonisolated struct NoriBatchInput: Codable, Equatable, Sendable {
    var style: NoriWrapStyle = .maki
    var rolls = 12
    var mats = 2
    var isValid: Bool { (1...48).contains(rolls) && (1...4).contains(mats) }
}

nonisolated struct NoriBatchPlan: Codable, Equatable, Sendable {
    let style: NoriWrapStyle
    let rolls, mats, riceGrams, noriHalfSheets, pieces: Int
    let firstPlateSeconds, boardDoneSeconds, matsDoneSeconds, readySeconds: Int

    func fits(_ input: NoriBatchInput) -> Bool {
        guard style == input.style, rolls == input.rolls, mats == input.mats, input.isValid else { return false }
        let material = [riceGrams, noriHalfSheets, pieces]
        let times = [firstPlateSeconds, boardDoneSeconds, matsDoneSeconds, readySeconds]
        return material.allSatisfy { (1...20_000).contains($0) } && times.allSatisfy { (1...86_400).contains($0) }
            && boardDoneSeconds <= matsDoneSeconds && matsDoneSeconds <= readySeconds && firstPlateSeconds <= readySeconds
    }
}

nonisolated enum NoriBatchIssue: Error { case input, malformed, missingFunction }

/// Schedules work on a single prep board, one cook per mat, and a single finishing pass.
nonisolated enum NoriBatchCadence {
    static func calculate(_ input: NoriBatchInput) throws -> NoriBatchPlan {
        guard input.isValid else { throw NoriBatchIssue.input }
        let measure = input.style.measures
        var matEnds = Array(repeating: 0, count: input.mats)
        var board = 0, pass = 0, first = 0
        for roll in 0..<input.rolls {
            board += measure.slice
            let free = matEnds.indices.min { matEnds[$0] < matEnds[$1] }!
            matEnds[free] = max(board, matEnds[free]) + measure.roll
            pass = max(matEnds[free], pass) + measure.plate
            if roll == 0 { first = pass }
        }
        return NoriBatchPlan(style: input.style, rolls: input.rolls, mats: input.mats,
            riceGrams: measure.rice * input.rolls, noriHalfSheets: measure.halves * input.rolls,
            pieces: measure.pieces * input.rolls, firstPlateSeconds: first, boardDoneSeconds: board,
            matsDoneSeconds: matEnds.max()!, readySeconds: pass)
    }
}

nonisolated struct NoriWorksheetGrid: Decodable, Sendable {
    let schemaVersion: Int
    let plans: [NoriBatchPlan]
}

nonisolated struct NoriVerifiedBatch: Sendable {
    let plan: NoriBatchPlan
    let source: String
}

/// Both the archive transport and the optional planner accept registered implementations for tests.
nonisolated protocol NoriReferenceTransport: Sendable {
    func retrieve(from origin: URL, prior: NoriHandbookCopy?) async throws -> NoriHandbookCopy
    func compareBatch(_ input: NoriBatchInput, at origin: URL) async throws -> NoriVerifiedBatch
}
