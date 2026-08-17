import Foundation
import RandonPharsesCore

let store = PhraseStore(fileURL: URL(fileURLWithPath: "frases.txt"))

var phrases = store.loadPhrases()

var shouldExit = false

print("\n\nSua frase aleatória é:")
let randomPhrase = PhraseStore.selectRandomPhrase(phrases: phrases)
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
            let printPhrase = PhraseStore.selectRandomPhrase(phrases: phrases)
            print(printPhrase ?? "Não há frases para apresentar.")
        case "2":
            print("Digite a frase que deseja remover:")
            if let removePhraseInput = readLine() {
                switch store.removePhrase(removePhraseInput) {
                case .removed:
                    print("Frase removida com sucesso!")
                case .notFound:
                    print("Essa frase não foi encontrada, verifique e tente novamente!")
                case .failure:
                    print("Erro ao remover frase!")
                }
                phrases = store.loadPhrases()
            }
        case "3":
            print("Digite a nova frase:")
            if let createPhraseUserInput = readLine() {
                switch store.addPhrase(createPhraseUserInput) {
                case .added:
                    print("Frase adicionada com sucesso!!")
                case .duplicate:
                    print("Essa frase já existe, tente outra =)")
                case .failure:
                    print("Erro ao adicionar nova frase!.")
                }
                phrases = store.loadPhrases()
            }
        case "4":
            print(phrases)
        case "5":
            print("Digite a palavra que deseja buscar:")
            let filterUserInput = readLine()
            let filteredPhrase = store.listFilteredPhrases(key: filterUserInput ?? "")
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
