import Foundation

/// Pure index math for cycling through the suggestion list with Tab / Shift+Tab.
enum CandidateCycler {
    /// The index to highlight after pressing Tab (`backwards == false`) or
    /// Shift+Tab (`backwards == true`), wrapping around at either end.
    ///
    /// Returns `nil` when there are fewer than two candidates: there is nothing
    /// to cycle, so the caller should fall back to the key's normal behavior.
    static func next(from index: Int, count: Int, backwards: Bool) -> Int? {
        guard count > 1 else { return nil }
        let current = min(max(index, 0), count - 1)
        return backwards ? (current - 1 + count) % count : (current + 1) % count
    }
}
