import Foundation

/// Only completion and quantity fields enter the report. Customer labels stay in the ticket book.
nonisolated struct PassServiceStamp: Sendable, Hashable {
    let opened: Date
    let served: Date
    let rolls: Int
}

nonisolated struct PassDayBucket: Identifiable, Hashable, Sendable {
    var id: Date { start }
    let start: Date
    var tickets = 0
    var rolls = 0
    var elapsed: TimeInterval = 0
    var timedTickets = 0
}

/// A gauge determines both the bar height and the spoken description of the same bucket.
nonisolated protocol PassDayGauge: Sendable {
    func amount(in bucket: PassDayBucket) -> Double
    func label(for bucket: PassDayBucket) -> String
}

private nonisolated struct PassCountGauge: PassDayGauge {
    let noun: String
    let read: @Sendable (PassDayBucket) -> Int
    func amount(in bucket: PassDayBucket) -> Double { Double(read(bucket)) }

    func label(for bucket: PassDayBucket) -> String {
        let n = read(bucket)
        return "\(n) " + noun + (n == 1 ? "" : "s")
    }
}

private nonisolated struct PassTurnaroundGauge: PassDayGauge {
    func amount(in bucket: PassDayBucket) -> Double {
        bucket.timedTickets == 0 ? 0 : bucket.elapsed / Double(bucket.timedTickets) / 60
    }

    func label(for bucket: PassDayBucket) -> String {
        guard bucket.timedTickets > 0 else { return "No timed tickets" }
        return amount(in: bucket).formatted(.number.locale(Locale(identifier: "en_US")).precision(.fractionLength(1))) + " min"
    }
}

nonisolated enum PassMeasure: String, CaseIterable, Sendable {
    case tickets = "Tickets", rolls = "Rolls", turnaround = "Minutes"

    var gauge: any PassDayGauge {
        switch self {
        case .tickets: PassCountGauge(noun: "ticket", read: { $0.tickets })
        case .rolls: PassCountGauge(noun: "roll", read: { $0.rolls })
        case .turnaround: PassTurnaroundGauge()
        }
    }
}

nonisolated struct PassReportSnapshot: Equatable, Sendable {
    let days: [PassDayBucket]
    var totalTickets: Int { days.reduce(0) { $0 + $1.tickets } }
    var totalRolls: Int { days.reduce(0) { $0 + $1.rolls } }
}

/// Buckets use local calendar days. Adding a fixed 86,400 seconds would skip or duplicate dates at DST.
nonisolated enum PassReportEngine {
    static func summarize(_ stamps: [PassServiceStamp], through now: Date, calendar: Calendar) -> PassReportSnapshot {
        let today = calendar.startOfDay(for: now)
        let starts = (-6...0).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
        var days = starts.map { PassDayBucket(start: $0) }
        let indices = Dictionary(uniqueKeysWithValues: starts.enumerated().map { ($1, $0) })
        for item in stamps where item.served <= now {
            guard let index = indices[calendar.startOfDay(for: item.served)] else { continue }
            days[index].tickets += 1
            days[index].rolls += max(0, item.rolls)
            let duration = item.served.timeIntervalSince(item.opened)
            if duration >= 0 {
                days[index].elapsed += duration
                days[index].timedTickets += 1
            }
        }
        return PassReportSnapshot(days: days)
    }
}
