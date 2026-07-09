import Foundation
import AppKit

enum FIPIService {
    static let main = "https://fipi.ru"
    static let openBank = "https://fipi.ru/otkrytyy-bank-zadaniy"
    static let oge = "https://fipi.ru/oge"
    static let ege = "https://fipi.ru/ege"
    static let methodical = "https://fipi.ru/metodicheskaya-kopilka"

    static func open(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        NSWorkspace.shared.open(url)
    }

    static func searchURL(query: String) -> String {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return "https://fipi.ru/search?search_api_fulltext=\(encoded)"
    }
}

enum ExternalLinks {
    static func openMAX() {
        NSWorkspace.shared.open(URL(string: "https://web.max.ru")!)
    }

    static func openJournal() {
        NSWorkspace.shared.open(URL(string: "https://authedu.mosreg.ru/50")!)
    }

    static func openOnlineJournal() {
        openJournal()
    }
}

enum TeacherHubError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
