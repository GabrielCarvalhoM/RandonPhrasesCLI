import Foundation

struct PhraseStore {
    let fileURL: URL

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    private func withContents<T>(errorMessage: String, fallback: T, _ body: (String) throws -> T) -> T {
        do {
            return try body(try String(contentsOf: fileURL))
        } catch {
            print(errorMessage)
            return fallback
        }
    }

    private func lines(of contents: String) -> [String] {
        contents.components(separatedBy: .newlines)
    }

    func loadPhrases() -> [String] {
        withContents(errorMessage: "Erro ao carregar o arquivo de frases.", fallback: []) { contents in
            lines(of: contents).filter { !$0.isEmpty }
        }
    }

    func filteredPhrases(key: String) -> [String] {
        withContents(errorMessage: "Erro ao realizar ação.", fallback: []) { contents in
            lines(of: contents).filter { $0.contains(key) }
        }
    }

    func addPhrase(_ phrase: String) {
        withContents(errorMessage: "Erro ao adicionar nova frase!.", fallback: ()) { contents in
            let alreadyExists = lines(of: contents).contains { $0 == phrase || $0 == "\(phrase)\n" }
            guard !alreadyExists else {
                print("Essa frase já existe, tente outra =)")
                return
            }
            try "\(contents)\n\(phrase)".write(to: fileURL, atomically: true, encoding: .utf8)
            print("Frase adicionada com sucesso!!")
        }
    }

    func removePhrase(_ phrase: String) {
        withContents(errorMessage: "Erro ao remover frase!", fallback: ()) { contents in
            var updatedContents = contents
            if contents.contains("\(phrase)\n") {
                updatedContents = contents.replacingOccurrences(of: "\(phrase)\n", with: "")
            } else if contents.contains(phrase) {
                updatedContents = contents.replacingOccurrences(of: phrase, with: "")
            } else {
                print("Essa frase não foi encontrada, verifique e tente novamente!")
                return
            }
            try updatedContents.write(to: fileURL, atomically: true, encoding: .utf8)
            print("Frase removida com sucesso!")
        }
    }
}

func selectRandomPhrase(phrases: [String]) -> String? {
    phrases.randomElement()
}
