import Foundation

let fileURL = URL(fileURLWithPath: "frases.txt")

enum PhraseStoreError: Error, CustomStringConvertible {
    case readFailed(url: URL, underlying: Error)
    case writeFailed(url: URL, underlying: Error)
    case emptyPhrase
    case duplicatePhrase(String)
    case phraseNotFound(String)
    case noPhrasesAvailable

    var description: String {
        switch self {
        case .readFailed(let url, let underlying):
            return "Erro ao ler o arquivo de frases em \(url.path): \(underlying.localizedDescription)"
        case .writeFailed(let url, let underlying):
            return "Erro ao gravar o arquivo de frases em \(url.path): \(underlying.localizedDescription)"
        case .emptyPhrase:
            return "A frase não pode ser vazia."
        case .duplicatePhrase(let phrase):
            return "Essa frase já existe, tente outra =): \(phrase)"
        case .phraseNotFound(let phrase):
            return "Essa frase não foi encontrada, verifique e tente novamente: \(phrase)"
        case .noPhrasesAvailable:
            return "Não há frases disponíveis."
        }
    }
}

func printError(_ error: Error) {
    let message = (error as? PhraseStoreError)?.description ?? error.localizedDescription
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}

func loadPhrases() throws -> [String] {
    let contents: String
    do {
        contents = try String(contentsOf: fileURL, encoding: .utf8)
    } catch {
        throw PhraseStoreError.readFailed(url: fileURL, underlying: error)
    }
    return contents
        .components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { !$0.isEmpty }
}

func savePhrases(_ phrases: [String]) throws {
    let contents = phrases.joined(separator: "\n") + "\n"
    do {
        try contents.write(to: fileURL, atomically: true, encoding: .utf8)
    } catch {
        throw PhraseStoreError.writeFailed(url: fileURL, underlying: error)
    }
}

func normalized(_ phrase: String) throws -> String {
    let trimmed = phrase.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { throw PhraseStoreError.emptyPhrase }
    return trimmed
}

func selectRandomPhrase(phrases: [String]) throws -> String {
    guard let phrase = phrases.randomElement() else {
        throw PhraseStoreError.noPhrasesAvailable
    }
    return phrase
}

func addPhrase(phrase: String) throws -> [String] {
    let newPhrase = try normalized(phrase)
    var phrases = try loadPhrases()
    guard !phrases.contains(newPhrase) else {
        throw PhraseStoreError.duplicatePhrase(newPhrase)
    }
    phrases.append(newPhrase)
    try savePhrases(phrases)
    return phrases
}

func removePhrase(phrase: String) throws -> [String] {
    let target = try normalized(phrase)
    let phrases = try loadPhrases()
    let remaining = phrases.filter { $0 != target }
    guard remaining.count < phrases.count else {
        throw PhraseStoreError.phraseNotFound(target)
    }
    try savePhrases(remaining)
    return remaining
}

func listFilteredPhrases(key: String, in phrases: [String]) throws -> [String] {
    let key = try normalized(key)
    return phrases.filter { $0.localizedCaseInsensitiveContains(key) }
}

/// Reads a line, returning nil when stdin reaches end of file.
func readInput() -> String? {
    readLine(strippingNewline: true)
}

var phrases: [String]
do {
    phrases = try loadPhrases()
} catch {
    printError(error)
    exit(EXIT_FAILURE)
}

print("\n\nSua frase aleatória é:")
do {
    print(try selectRandomPhrase(phrases: phrases))
} catch {
    printError(error)
}

var shouldExit = false

while !shouldExit {
    let menu = """
 ______________________________________
    Escolha uma opção:
    1. Apresentar uma frase aleatória
    2. Deletar uma frase
    3. Adicionar uma nova frase
    4. Listar todas as frases
    5. Procurar por uma palavra chave
    6. Encerrar o programa
 ______________________________________
 
 """

    print(menu)

    guard let userMenuInput = readInput() else {
        print("Entrada encerrada, finalizando o programa...")
        break
    }

    do {
        switch userMenuInput.trimmingCharacters(in: .whitespaces) {
        case "1":
            print(try selectRandomPhrase(phrases: phrases))
        case "2":
            print("Digite a frase que deseja remover:")
            guard let input = readInput() else {
                print("Entrada encerrada, finalizando o programa...")
                shouldExit = true
                continue
            }
            phrases = try removePhrase(phrase: input)
            print("Frase removida com sucesso!")
        case "3":
            print("Digite a nova frase:")
            guard let input = readInput() else {
                print("Entrada encerrada, finalizando o programa...")
                shouldExit = true
                continue
            }
            phrases = try addPhrase(phrase: input)
            print("Frase adicionada com sucesso!!")
        case "4":
            if phrases.isEmpty {
                throw PhraseStoreError.noPhrasesAvailable
            }
            phrases.forEach { print($0) }
        case "5":
            print("Digite a palavra que deseja buscar:")
            guard let input = readInput() else {
                print("Entrada encerrada, finalizando o programa...")
                shouldExit = true
                continue
            }
            let filtered = try listFilteredPhrases(key: input, in: phrases)
            if filtered.isEmpty {
                print("Nenhuma frase encontrada para: \(input)")
            } else {
                filtered.forEach { print($0) }
            }
        case "6":
            shouldExit = true
            print("Encerrando o programa...")
        default:
            print("Opção inválida.")
        }
    } catch {
        printError(error)
    }
}
