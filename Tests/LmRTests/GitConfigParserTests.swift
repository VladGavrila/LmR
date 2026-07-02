import Foundation
import Testing
@testable import LmRModels

@Suite("GitConfigParser – origin url")
struct GitConfigParserTests {

    @Test func parsesOriginURL() {
        let config = """
        [core]
        \trepositoryformatversion = 0
        [remote "origin"]
        \turl = https://github.com/owner/repo.git
        \tfetch = +refs/heads/*:refs/remotes/origin/*
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == "https://github.com/owner/repo.git")
    }

    @Test func ignoresPushURL() {
        let config = """
        [remote "origin"]
        \tpushurl = git@github.com:owner/push.git
        \turl = https://github.com/owner/fetch.git
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == "https://github.com/owner/fetch.git")
    }

    @Test func picksOriginNotFirstRemote() {
        // upstream precedes origin; the substring hack this replaces returned upstream.
        let config = """
        [remote "upstream"]
        \turl = https://github.com/upstream/repo.git
        [remote "origin"]
        \turl = https://github.com/me/repo.git
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == "https://github.com/me/repo.git")
    }

    @Test func ignoresURLKeyInUnrelatedSection() {
        let config = """
        [http]
        \turl = https://not-a-remote.example
        [remote "origin"]
        \turl = https://github.com/owner/repo.git
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == "https://github.com/owner/repo.git")
    }

    @Test func returnsNilWhenNoOrigin() {
        let config = """
        [remote "upstream"]
        \turl = https://github.com/upstream/repo.git
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == nil)
    }

    @Test func sectionNameIsCaseInsensitiveSubsectionExact() {
        let config = """
        [Remote "origin"]
        \turl = https://github.com/owner/repo.git
        """
        #expect(GitConfigParser.originURL(fromConfig: config) == "https://github.com/owner/repo.git")

        let wrongCaseSub = """
        [remote "Origin"]
        \turl = https://github.com/owner/repo.git
        """
        #expect(GitConfigParser.originURL(fromConfig: wrongCaseSub) == nil)
    }

    @Test func returnsNilForEmptyConfig() {
        #expect(GitConfigParser.originURL(fromConfig: "") == nil)
    }
}
