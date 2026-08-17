import Foundation

let fileURL = URL(fileURLWithPath: "frases.txt")

let maxPhraseLength = 500

func readPhrasesFile() throws -> [String] {
    let contents = try String(contentsOf: fileURL, encoding: .utf8)
    return contents.components(separatedBy: .newlines).filter { !$0.isEmpty }
}

func writePhrasesFile(_ phrases: [String]) throws {
    let contents = phrases.joined(separator: "\n") + "\n"
    try contents.write(to: fileURL, atomically: true, encoding: .utf8)
}

/// Normalizes user input into a single-line phrase, rejecting empty,
/// oversized or control-character-bearing values.
func sanitizePhrase(_ input: String) -> String? {
    let phrase = input.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !phrase.isEmpty, phrase.count <= maxPhraseLength else { return nil }
    guard phrase.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) }) else { return nil }
    return phrase
}

func loadPhrases() -> [String] {
    do {
        return try readPhrasesFile()
    } catch {
        print("Erro ao carregar o arquivo de frases.")
        return []
    }
}

func selectRandomPhrase(phrases: [String]) -> String? {
    guard !phrases.isEmpty else { return nil }
    return phrases.randomElement()
}

func addPhrase(phrase input: String) {
    guard let phrase = sanitizePhrase(input) else {
        print("Frase inválida: use uma única linha de texto com até \(maxPhraseLength) caracteres.")
        return
    }

    do {
        var phrases = try readPhrasesFile()
        guard !phrases.contains(phrase) else {
            print("Essa frase já existe, tente outra =)")
            return
        }
        phrases.append(phrase)
        try writePhrasesFile(phrases)
        print("Frase adicionada com sucesso!!")
    } catch {
        print("Erro ao adicionar nova frase!.")
    }
}

func removePhrase(phrase input: String) {
    guard let phrase = sanitizePhrase(input) else {
        print("Frase inválida: use uma única linha de texto com até \(maxPhraseLength) caracteres.")
        return
    }

    do {
        let phrases = try readPhrasesFile()
        let remaining = phrases.filter { $0 != phrase }
        guard remaining.count != phrases.count else {
            print("Essa frase não foi encontrada, verifique e tente novamente!")
            return
        }
        try writePhrasesFile(remaining)
        print("Frase removida com sucesso!")
    } catch {
        print("Erro ao remover frase!")
    }
}

func listFilteredPhrases(key input: String) -> [String] {
    let key = input.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !key.isEmpty else {
        print("Digite uma palavra válida para buscar.")
        return []
    }

    do {
        return try readPhrasesFile().filter { $0.localizedCaseInsensitiveContains(key) }
    } catch {
        print("Erro ao realizar ação.")
        return []
    }
}

var phrases = loadPhrases()

var shouldExit = false

print("\n\nSua frase aleatória é:")
let randomPhrase = selectRandomPhrase(phrases: phrases)
print(randomPhrase ?? "Não consegui achar nenhuma frase =/")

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
    
    if let userMenuInput = readLine() {
        switch userMenuInput {
        case "1":
            let printPhrase = selectRandomPhrase(phrases: phrases)
            print(printPhrase ?? "Não há frases para apresentar.")
        case "2":
            print("Digite a frase que deseja remover:")
            if let removePhraseInput = readLine() {
                removePhrase(phrase: removePhraseInput)
                phrases = loadPhrases()
            }
        case "3":
            print("Digite a nova frase:")
            if let createPhraseUserInput = readLine() {
                addPhrase(phrase: createPhraseUserInput)
                phrases = loadPhrases()
            }
        case "4":
            print(phrases)
        case "5":
            print("Digite a palavra que deseja buscar:")
            let filterUserInput = readLine()
            let filteredPhrase = listFilteredPhrases(key: filterUserInput ?? "")
            print(filteredPhrase)
        case "6":
            shouldExit = true
            print("Encerrando o programa...")
        default:
            print("Opção inválida.")
        }
    } else {
        print("Erro ao ler a entrada do usuário.")
    }
}
