import Foundation

enum Console {
    static func prompt(_ message: String) -> String? {
        print(message)
        return readLine()
    }

    static func withInput(_ message: String, _ body: (String) -> Void) {
        guard let input = prompt(message) else {
            print("Erro ao ler a entrada do usuário.")
            return
        }
        body(input)
    }
}
