import Foundation

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingFailed
    case requestFailed(Error)

    var message: String {
        switch self {
        case .invalidURL:
            return "Некорректный URL"
        case .noData:
            return "Сервер не вернул данные"
        case .decodingFailed:
            return "Не удалось распарсить ответ сервера"
        case .requestFailed(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        }
    }
}
