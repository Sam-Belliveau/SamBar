import CoreFoundation

/// Re-applies Rectangle's gaps whenever the bar's height or spacing changes, so
/// maximised windows always stop just above the bar and line up with the pills.
@MainActor
final class RectangleGapsSync {
    private struct Inputs: Equatable, Sendable {
        let isEnabled: Bool
        let gaps: RectangleGaps.Gaps
    }

    private let store: SettingsStore
    private let debouncer = Debouncer(delay: .seconds(2))
    private var tracking: Task<Void, Never>?

    init(store: SettingsStore) {
        self.store = store
    }

    func start() {
        tracking = ObservationTracking.track({ [store] in
            Inputs(
                isEnabled: store.general.managesRectangleGaps,
                gaps: RectangleGaps.gaps(
                    barHeight: Double(BarMetrics(store: store).windowHeight),
                    edgePadding: store.style.edgePadding,
                    pillSpacing: store.style.pillSpacing
                )
            )
        }, onChange: { [debouncer] inputs in
            guard inputs.isEnabled else { return }
            debouncer.schedule { RectangleGaps.apply(inputs.gaps) }
        })
    }
}
