import Foundation

/// Runs one pending action after a quiet period. Scheduling again replaces the
/// pending action and restarts the wait.
@MainActor
final class Debouncer {
    private var task: Task<Void, Never>?
    private var action: (@MainActor () -> Void)?

    /// Whether an action is waiting to run.
    var isPending: Bool { action != nil }

    func schedule(after delay: Duration, _ action: @escaping @MainActor () -> Void) {
        task?.cancel()
        self.action = action
        task = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            self?.fire()
        }
    }

    /// Drops the pending action without running it.
    func cancel() {
        task?.cancel()
        task = nil
        action = nil
    }

    /// Runs the pending action now. Returns `false` if nothing was pending.
    @discardableResult
    func flush() -> Bool {
        guard action != nil else { return false }
        task?.cancel()
        fire()
        return true
    }

    private func fire() {
        let pending = action
        action = nil
        task = nil
        pending?()
    }
}
