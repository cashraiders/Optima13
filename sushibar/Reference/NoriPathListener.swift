import Foundation
import Network

@MainActor
protocol NoriConnectionListening: AnyObject {
    func start(onChange: @escaping @MainActor @Sendable (Bool) -> Void)
    func stop()
}

/// Each foreground session gets a new monitor because a cancelled NWPathMonitor cannot restart.
@MainActor
final class NoriPathListener: NoriConnectionListening {
    private var monitor: NWPathMonitor?

    func start(onChange: @escaping @MainActor @Sendable (Bool) -> Void) {
        stop()
        let next = NWPathMonitor()
        next.pathUpdateHandler = { path in
            let available = path.status == .satisfied
            Task { @MainActor in onChange(available) }
        }
        monitor = next
        next.start(queue: DispatchQueue(label: "nori.handbook.reachability"))
    }

    func stop() { monitor?.cancel(); monitor = nil }
    deinit { monitor?.cancel() }
}
