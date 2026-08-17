import Foundation

let store = PhraseStore(fileURL: URL(fileURLWithPath: "frases.txt"))

var phrases = store.loadPhrases()

var shouldExit = false

print("\n\nSua frase aleatória é:")
print(selectRandomPhrase(phrases: phrases) ?? "Não consegui achar nenhuma frase =/")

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

while !shouldExit {
    guard let userMenuInput = Console.prompt(menu) else {
        print("Erro ao ler a entrada do usuário.")
        continue
    }

    switch userMenuInput {
    case "1":
        print(selectRandomPhrase(phrases: phrases) ?? "Não há frases para apresentar.")
    case "2":
        Console.withInput("Digite a frase que deseja remover:") { input in
            store.removePhrase(input)
            phrases = store.loadPhrases()
        }
    case "3":
        Console.withInput("Digite a nova frase:") { input in
            store.addPhrase(input)
            phrases = store.loadPhrases()
        }
    case "4":
        print(phrases)
    case "5":
        let key = Console.prompt("Digite a palavra que deseja buscar:") ?? ""
        print(store.filteredPhrases(key: key))
    case "6":
        shouldExit = true
        print("Encerrando o programa...")
    default:
        print("Opção inválida.")
    }
}
