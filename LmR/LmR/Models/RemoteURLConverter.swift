import Foundation

/// Converts a `git remote.origin.url` value (ssh shorthand, `ssh://`, `git://`,
/// or already-`https://`) into the `https://` URL for browsing that remote on
/// the web. Returns `nil` for anything without a recognizable host (e.g. a
/// local filesystem remote).
enum RemoteURLConverter {
    static func httpsURL(from remoteURL: String) -> URL? {
        let trimmed = remoteURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let scpURL = httpsURLFromSCPLikeSyntax(trimmed) {
            return scpURL
        }

        guard var components = URLComponents(string: trimmed), let scheme = components.scheme?.lowercased() else { return nil }
        switch scheme {
        case "https", "http", "ssh", "git":
            components.scheme = "https"
            components.user = nil
            components.password = nil
            components.port = nil
            components.path = stripGitSuffix(components.path)
            return components.url
        default:
            return nil
        }
    }

    /// Handles the scp-like shorthand `[user@]host:path` (no `scheme://`), e.g.
    /// `git@github.com:owner/repo.git` or the userless `github.com:owner/repo.git`.
    /// Mirrors git's own rule: a string with no `scheme://` is scp syntax when a
    /// `:` appears before any `/` (so a local path like `/a/b` or `./x:y` isn't
    /// mistaken for a remote).
    private static func httpsURLFromSCPLikeSyntax(_ string: String) -> URL? {
        guard !string.contains("://") else { return nil }
        // Strip an optional `user@` prefix, then treat the rest as `host:path`.
        let afterAt: Substring
        if let atIndex = string.firstIndex(of: "@") {
            afterAt = string[string.index(after: atIndex)...]
        } else {
            afterAt = string[...]
        }
        guard let colonIndex = afterAt.firstIndex(of: ":") else { return nil }
        // A slash before the colon means this is a path, not `host:path`.
        if let slashIndex = afterAt.firstIndex(of: "/"), slashIndex < colonIndex { return nil }
        let host = afterAt[..<colonIndex]
        let path = afterAt[afterAt.index(after: colonIndex)...]
        guard !host.isEmpty, !path.isEmpty else { return nil }

        var components = URLComponents()
        components.scheme = "https"
        components.host = String(host)
        components.path = "/" + stripGitSuffix(String(path))
        return components.url
    }

    private static func stripGitSuffix(_ path: String) -> String {
        path.hasSuffix(".git") ? String(path.dropLast(4)) : path
    }
}
