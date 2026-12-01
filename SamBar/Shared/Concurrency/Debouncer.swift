/// Runs only the last of a burst of requests, after `delay` of quiet.
/// Used for work that is expensive or disruptive to repeat (e.g. restarting the Dock).
@MainActor
final class Debouncer {
    private let delay: Duration
    private var pending: Task<Void, Never>?

    init(delay: Duration) {
        self.delay = delay
    }

    func schedule(_ action: @escaping @MainActor () async -> Void) {
        pending?.cancel()
        pending = Task { [delay] in
            do {
                try await Task.sleep(for: delay)
            } catch {
                return
            }
            await action()
        }
    }

    func cancel() {
        pending?.cancel()
        pending = nil
    }
}
