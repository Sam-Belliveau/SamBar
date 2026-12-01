import Observation

/// Bridges Observation to non-view code: calls `onChange` with the current value
/// immediately and again whenever anything `read` touches changes.
///
/// Repeated equal values are dropped, so callers only react to real changes.
@MainActor
enum ObservationTracking {
    static func track<Value: Sendable & Equatable>(
        _ read: @escaping @MainActor () -> Value,
        onChange: @escaping @MainActor (Value) -> Void
    ) -> Task<Void, Never> {
        Task {
            var previous: Value?
            for await value in Observations(read) where value != previous {
                previous = value
                onChange(value)
            }
        }
    }
}
