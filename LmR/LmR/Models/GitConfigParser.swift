import Foundation

/// Pure, testable parsing of a git config file for a remote's `url`. Section-
/// aware, unlike a bare substring scan: it only returns the `url` under the
/// requested `[remote "…"]` section, so it never picks up a `pushurl`, a `url`
/// key in an unrelated section (`[lfs]`, `[http]`, …), or a different remote.
enum GitConfigParser {
    /// The `url` under `[remote "origin"]`, or `nil` if there isn't one.
    static func originURL(fromConfig text: String) -> String? {
        remoteURL(named: "origin", fromConfig: text)
    }

    /// The `url` under `[remote "<remote>"]`, or `nil`.
    static func remoteURL(named remote: String, fromConfig text: String) -> String? {
        var inTargetSection = false
        for rawLine in text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix(";") { continue }

            if line.hasPrefix("[") {
                inTargetSection = sectionMatches(line, remote: remote)
                continue
            }
            guard inTargetSection, let eq = line.firstIndex(of: "=") else { continue }

            let key = line[..<eq].trimmingCharacters(in: .whitespaces)
            // Exactly `url`, not `pushurl` or any other key ending in "url".
            guard key.caseInsensitiveCompare("url") == .orderedSame else { continue }

            var value = line[line.index(after: eq)...].trimmingCharacters(in: .whitespaces)
            if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") {
                value = String(value.dropFirst().dropLast())
            }
            return value.isEmpty ? nil : value
        }
        return nil
    }

    /// `true` when `header` is the `[remote "<remote>"]` section. Section name
    /// is case-insensitive (git's rule); the quoted subsection is exact.
    private static func sectionMatches(_ header: String, remote: String) -> Bool {
        guard header.hasPrefix("["), let close = header.firstIndex(of: "]") else { return false }
        let inner = header[header.index(after: header.startIndex)..<close]
        guard let openQuote = inner.firstIndex(of: "\"") else { return false }
        let name = inner[..<openQuote].trimmingCharacters(in: .whitespaces)
        guard name.caseInsensitiveCompare("remote") == .orderedSame else { return false }
        let afterQuote = inner[inner.index(after: openQuote)...]
        guard let closeQuote = afterQuote.firstIndex(of: "\"") else { return false }
        return String(afterQuote[..<closeQuote]) == remote
    }
}
