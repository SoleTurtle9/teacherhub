import Foundation
import AppKit

enum FIPIService {
    static let main = "https://fipi.ru"
    static let openBank = "https://fipi.ru/otkrytyy-bank-zadaniy"
    static let oge = "https://fipi.ru/oge"
    static let ege = "https://fipi.ru/ege"
    static let methodical = "https://fipi.ru/metodicheskaya-kopilka"

    static func open(_ urlString: String) {
        guard let url = safeWebURL(from: urlString) else { return }
        NSWorkspace.shared.open(url)
    }

    static func searchURL(query: String) -> String {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return "https://fipi.ru/search?search_api_fulltext=\(encoded)"
    }
}

private func safeWebURL(from string: String) -> URL? {
    guard
        let components = URLComponents(string: string),
        let scheme = components.scheme?.lowercased(),
        ["https", "http"].contains(scheme),
        components.host != nil,
        components.user == nil,
        components.password == nil
    else { return nil }
    return components.url
}

enum OllamaEndpoint {
    private static let loopbackHosts: Set<String> = ["localhost", "127.0.0.1", "::1"]

    static func url(baseURL: String, apiPath: String) throws -> URL {
        guard var components = URLComponents(string: baseURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = components.scheme?.lowercased(),
              let host = components.host?.lowercased(),
              components.user == nil,
              components.password == nil,
              components.query == nil,
              components.fragment == nil,
              components.path.isEmpty || components.path == "/"
        else {
            throw TeacherHubError.message("Некорректный адрес Ollama")
        }

        let isLoopback = loopbackHosts.contains(host)
        guard scheme == "https" || (scheme == "http" && isLoopback) else {
            throw TeacherHubError.message("Удалённый Ollama должен использовать HTTPS. HTTP разрешён только для localhost.")
        }

        components.path = apiPath
        guard let url = components.url else {
            throw TeacherHubError.message("Некорректный адрес Ollama")
        }
        return url
    }
}

enum ExternalLinks {
    static func openMAX() {
        guard let url = safeWebURL(from: "https://web.max.ru") else { return }
        NSWorkspace.shared.open(url)
    }

    static func openJournal() {
        guard let url = safeWebURL(from: "https://authedu.mosreg.ru/50") else { return }
        NSWorkspace.shared.open(url)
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
