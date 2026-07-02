import Foundation

/// Pure dedupe/normalize logic for the watched-folder list, delegated to by
/// `FoldersStore` (which adds UserDefaults persistence — kept out of the SPM
/// package since it imports Observation/AppKit-adjacent app wiring).
struct WatchedFolders {
    private(set) var paths: [String]

    init(paths: [String] = []) {
        self.paths = []
        for path in paths {
            add(path)
        }
    }

    /// Adds `path`, normalized and deduped against existing entries. Watched
    /// roots are kept non-nesting: a path already covered by an existing root
    /// (a descendant, or an exact duplicate) is rejected, and a path that
    /// *contains* existing roots absorbs them (they're removed in its favor).
    /// Nesting is what let a repo be discovered under two roots and get its
    /// `parentFolder` flipped by whichever rescan ran last.
    ///
    /// Returns `true` if the set changed, so callers can skip the follow-up
    /// rescan (and its `parentFolder` reassignment) when nothing was added.
    @discardableResult
    mutating func add(_ path: String) -> Bool {
        let normalized = Self.normalize(path)
        guard !normalized.isEmpty, !paths.contains(normalized) else { return false }
        // Already covered by a broader existing root — nothing to do.
        if paths.contains(where: { Self.isDescendant(normalized, of: $0) }) { return false }
        // Absorb any existing roots this new, broader one now covers.
        paths.removeAll { Self.isDescendant($0, of: normalized) }
        paths.append(normalized)
        return true
    }

    mutating func remove(_ path: String) {
        let normalized = Self.normalize(path)
        paths.removeAll { $0 == normalized }
    }

    static func normalize(_ path: String) -> String {
        guard !path.isEmpty else { return "" }
        return URL(fileURLWithPath: path).standardizedFileURL.path
    }

    /// `true` when `path` is strictly inside `ancestor` (not equal to it).
    private static func isDescendant(_ path: String, of ancestor: String) -> Bool {
        path != ancestor && path.hasPrefix(ancestor + "/")
    }
}
