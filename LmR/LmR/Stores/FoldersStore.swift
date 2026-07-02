import Foundation
import Observation

@MainActor
@Observable
final class FoldersStore {
    private(set) var folders: WatchedFolders

    private let defaultsKey = AppStorageKey.watchedFolders.rawValue
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.stringArray(forKey: defaultsKey) ?? []
        self.folders = WatchedFolders(paths: stored)
    }

    /// Returns `true` if the watched set changed (see `WatchedFolders.add`), so
    /// callers can skip a redundant rescan when the folder was already covered.
    @discardableResult
    func add(_ path: String) -> Bool {
        let changed = folders.add(path)
        if changed { persist() }
        return changed
    }

    func remove(_ path: String) {
        folders.remove(path)
        persist()
    }

    private func persist() {
        defaults.set(folders.paths, forKey: defaultsKey)
    }
}
