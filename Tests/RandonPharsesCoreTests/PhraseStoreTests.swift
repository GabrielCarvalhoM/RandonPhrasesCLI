import XCTest
@testable import RandonPharsesCore

final class PhraseStoreTests: XCTestCase {
    private var directory: URL!
    private var fileURL: URL!
    private var store: PhraseStore!

    override func setUpWithError() throws {
        try super.setUpWithError()
        directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("PhraseStoreTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent("frases.txt")
        store = PhraseStore(fileURL: fileURL)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: directory)
        store = nil
        fileURL = nil
        directory = nil
        try super.tearDownWithError()
    }

    private func write(_ contents: String) throws {
        try contents.write(to: fileURL, atomically: true, encoding: .utf8)
    }

    private func readFile() throws -> String {
        try String(contentsOf: fileURL)
    }

    // MARK: - loadPhrases

    func testLoadPhrasesReturnsEveryNonEmptyLine() throws {
        try write("Primeira frase.\nSegunda frase.\n\nTerceira frase.\n")

        XCTAssertEqual(store.loadPhrases(), ["Primeira frase.", "Segunda frase.", "Terceira frase."])
    }

    func testLoadPhrasesReturnsEmptyArrayForEmptyFile() throws {
        try write("")

        XCTAssertEqual(store.loadPhrases(), [])
    }

    func testLoadPhrasesReturnsEmptyArrayWhenFileIsMissing() {
        XCTAssertEqual(store.loadPhrases(), [])
    }

    // MARK: - selectRandomPhrase

    func testSelectRandomPhraseReturnsNilForEmptyArray() {
        XCTAssertNil(PhraseStore.selectRandomPhrase(phrases: []))
    }

    func testSelectRandomPhraseReturnsTheOnlyPhrase() {
        XCTAssertEqual(PhraseStore.selectRandomPhrase(phrases: ["Única frase."]), "Única frase.")
    }

    func testSelectRandomPhraseAlwaysReturnsAPhraseFromTheArray() {
        let phrases = ["Uma.", "Duas.", "Três."]

        for _ in 0..<100 {
            let phrase = PhraseStore.selectRandomPhrase(phrases: phrases)
            XCTAssertNotNil(phrase)
            XCTAssertTrue(phrases.contains(phrase!))
        }
    }

    // MARK: - addPhrase

    func testAddPhraseAppendsPhraseToFile() throws {
        try write("Primeira frase.")

        XCTAssertEqual(store.addPhrase("Nova frase."), .added)
        XCTAssertEqual(try readFile(), "Primeira frase.\nNova frase.")
        XCTAssertEqual(store.loadPhrases(), ["Primeira frase.", "Nova frase."])
    }

    func testAddPhraseRejectsDuplicateAndKeepsFileUnchanged() throws {
        try write("Primeira frase.\nSegunda frase.\n")

        XCTAssertEqual(store.addPhrase("Segunda frase."), .duplicate)
        XCTAssertEqual(try readFile(), "Primeira frase.\nSegunda frase.\n")
    }

    func testAddPhraseIsCaseSensitive() throws {
        try write("Primeira frase.")

        XCTAssertEqual(store.addPhrase("primeira frase."), .added)
        XCTAssertEqual(store.loadPhrases(), ["Primeira frase.", "primeira frase."])
    }

    func testAddPhraseFailsWhenFileIsMissing() {
        XCTAssertEqual(store.addPhrase("Nova frase."), .failure)
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    // MARK: - removePhrase

    func testRemovePhraseDropsTheWholeLine() throws {
        try write("Primeira frase.\nSegunda frase.\nTerceira frase.\n")

        XCTAssertEqual(store.removePhrase("Segunda frase."), .removed)
        XCTAssertEqual(try readFile(), "Primeira frase.\nTerceira frase.\n")
    }

    func testRemovePhraseRemovesLastLineWithoutTrailingNewline() throws {
        try write("Primeira frase.\nSegunda frase.")

        XCTAssertEqual(store.removePhrase("Segunda frase."), .removed)
        XCTAssertEqual(try readFile(), "Primeira frase.\n")
    }

    func testRemovePhraseReturnsNotFoundAndKeepsFileUnchanged() throws {
        try write("Primeira frase.\n")

        XCTAssertEqual(store.removePhrase("Frase inexistente."), .notFound)
        XCTAssertEqual(try readFile(), "Primeira frase.\n")
    }

    func testRemovePhraseFailsWhenFileIsMissing() {
        XCTAssertEqual(store.removePhrase("Primeira frase."), .failure)
    }

    // MARK: - listFilteredPhrases

    func testListFilteredPhrasesReturnsOnlyMatchingPhrases() throws {
        try write("Cães são leais.\nGatos dormem muito.\nCães latem alto.")

        XCTAssertEqual(store.listFilteredPhrases(key: "Cães"), ["Cães são leais.", "Cães latem alto."])
    }

    func testListFilteredPhrasesIsCaseSensitive() throws {
        try write("Cães são leais.\n")

        XCTAssertEqual(store.listFilteredPhrases(key: "cães"), [])
    }

    func testListFilteredPhrasesReturnsNoMatches() throws {
        try write("Cães são leais.\nGatos dormem muito.\n")

        XCTAssertEqual(store.listFilteredPhrases(key: "papagaio"), [])
    }

    func testListFilteredPhrasesReturnsEmptyArrayWhenFileIsMissing() {
        XCTAssertEqual(store.listFilteredPhrases(key: "Cães"), [])
    }
}
