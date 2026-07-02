import Foundation
import Testing
@testable import LmRModels

// FoldersStore is a @MainActor/@Observable class that lives in the Xcode
// target, not the LmRModels SPM target. These tests exercise the pure
// dedupe/normalize layer it delegates to.

@Suite("WatchedFolders – dedupe/normalize (FoldersStore's model layer)")
struct FoldersStoreTests {

    @Test func addNormalizesTrailingSlash() {
        var folders = WatchedFolders()
        folders.add("/tmp/repos/")
        #expect(folders.paths == ["/tmp/repos"])
    }

    @Test func addDedupesEquivalentPaths() {
        var folders = WatchedFolders()
        folders.add("/tmp/repos")
        folders.add("/tmp/repos/")
        #expect(folders.paths.count == 1)
    }

    @Test func addIgnoresEmptyPath() {
        var folders = WatchedFolders()
        folders.add("")
        #expect(folders.paths.isEmpty)
    }

    @Test func remove() {
        var folders = WatchedFolders(paths: ["/tmp/a", "/tmp/b"])
        folders.remove("/tmp/a")
        #expect(folders.paths == ["/tmp/b"])
    }

    @Test func preservesInsertionOrder() {
        var folders = WatchedFolders()
        folders.add("/tmp/b")
        folders.add("/tmp/a")
        #expect(folders.paths == ["/tmp/b", "/tmp/a"])
    }

    @Test func rejectsPathInsideExistingRoot() {
        var folders = WatchedFolders(paths: ["/tmp/src"])
        let added = folders.add("/tmp/src/work")
        #expect(added == false)
        #expect(folders.paths == ["/tmp/src"])
    }

    @Test func absorbsExistingRootsUnderNewBroaderRoot() {
        var folders = WatchedFolders(paths: ["/tmp/src/a", "/tmp/src/b", "/tmp/other"])
        let added = folders.add("/tmp/src")
        #expect(added == true)
        #expect(folders.paths == ["/tmp/other", "/tmp/src"])
    }

    @Test func siblingPrefixIsNotTreatedAsNested() {
        // "/tmp/src2" must not count as inside "/tmp/src".
        var folders = WatchedFolders(paths: ["/tmp/src"])
        let added = folders.add("/tmp/src2")
        #expect(added == true)
        #expect(folders.paths == ["/tmp/src", "/tmp/src2"])
    }

    @Test func addReturnsTrueWhenChangedFalseWhenNot() {
        var folders = WatchedFolders()
        #expect(folders.add("/tmp/src") == true)
        #expect(folders.add("/tmp/src") == false)
    }
}
