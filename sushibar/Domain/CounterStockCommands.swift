import Foundation

/// Two complete bin readings make both directions deterministic, including label dates.
nonisolated struct CounterStockCommand: Codable, Hashable, Sendable {
    let before: CounterBin
    let after: CounterBin

    func apply(to bins: inout [CounterBin], reversing: Bool) -> Bool {
        let expected = reversing ? after : before
        guard let index = bins.firstIndex(where: { $0 == expected }) else { return false }
        bins[index] = reversing ? before : after
        return true
    }
}

/// Each station has its own persisted undo and redo stacks. A ticket only invalidates
/// commands for ingredients that were actually issued to its bench.
nonisolated struct CounterStockHistory: Codable, Hashable, Sendable {
    static let limit = 32
    var undo: [CounterStockCommand] = []
    var redo: [CounterStockCommand] = []

    mutating func record(_ command: CounterStockCommand) {
        redo.removeAll()
        undo.append(command)
        if undo.count > Self.limit { undo.removeFirst() }
    }

    mutating func consume(ingredientIDs: Set<String>) {
        undo.removeAll { ingredientIDs.contains($0.before.id) }
        redo.removeAll { ingredientIDs.contains($0.before.id) }
    }

    mutating func move(reversing: Bool, bins: inout [CounterBin]) -> Bool {
        guard let command = (reversing ? undo : redo).last,
              command.apply(to: &bins, reversing: reversing) else { return false }
        if reversing {
            undo.removeLast()
            redo.append(command)
        } else {
            redo.removeLast()
            undo.append(command)
        }
        return true
    }
}
