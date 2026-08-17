import Foundation

/// Reads and writes the phrases stored, one per line, in a text file.
public struct PhraseStore {
    public enum AddResult: Equatable {
        case added
        case duplicate
        case failure
    }

    public enum RemoveResult: Equatable {
        case removed
        case notFound
        case failure
    }

    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    /// Every non empty line of the file.
    public func loadPhrases() -> [String] {
        guard let contents = try? String(contentsOf: fileURL) else { return [] }
        return contents.components(separatedBy: .newlines).filter { !$0.isEmpty }
    }

    public static func selectRandomPhrase(phrases: [String]) -> String? {
        phrases.randomElement()
    }

    public func addPhrase(_ phrase: String) -> AddResult {
        guard let contents = try? String(contentsOf: fileURL) else { return .failure }

        let phrases = contents.components(separatedBy: .newlines)
        guard !phrases.contains(phrase) else { return .duplicate }

        do {
            try "\(contents)\n\(phrase)".write(to: fileURL, atomically: true, encoding: .utf8)
            return .added
        } catch {
            return .failure
        }
    }

    public func removePhrase(_ phrase: String) -> RemoveResult {
        guard var contents = try? String(contentsOf: fileURL) else { return .failure }

        if contents.contains("\(phrase)\n") {
            contents = contents.replacingOccurrences(of: "\(phrase)\n", with: "")
        } else if contents.contains(phrase) {
            contents = contents.replacingOccurrences(of: phrase, with: "")
        } else {
            return .notFound
        }

        do {
            try contents.write(to: fileURL, atomically: true, encoding: .utf8)
            return .removed
        } catch {
            return .failure
        }
    }

    public func listFilteredPhrases(key: String) -> [String] {
        guard let contents = try? String(contentsOf: fileURL) else { return [] }
        return contents.components(separatedBy: .newlines).filter { $0.contains(key) }
    }
}
