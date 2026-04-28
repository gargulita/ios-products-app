import Foundation

protocol NetworkServiceProtocol: AnyObject {
    func fetchClothingProducts(completion: @escaping (Result<[Product], NetworkError>) -> Void)
}

final class NetworkService: NetworkServiceProtocol {

    static let shared = NetworkService()

    private let session: URLSession
    private let decoder = JSONDecoder()

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        session = URLSession(configuration: configuration)
    }

    func fetchClothingProducts(completion: @escaping (Result<[Product], NetworkError>) -> Void) {
        let categories = [
            "mens-shirts",
            "tops",
            "womens-dresses",
            "womens-shoes"
        ]

        let group = DispatchGroup()
        let appendQueue = DispatchQueue(label: "com.lab1.products.append.queue")

        var collectedProducts: [Product] = []
        var firstError: NetworkError?

        for category in categories {
            group.enter()

            fetchProducts(for: category) { result in
                switch result {
                case .success(let products):
                    appendQueue.sync {
                        collectedProducts.append(contentsOf: products)
                    }

                case .failure(let error):
                    appendQueue.sync {
                        if firstError == nil {
                            firstError = error
                        }
                    }
                }

                group.leave()
            }
        }

        group.notify(queue: .main) {
            if let error = firstError, collectedProducts.isEmpty {
                completion(.failure(error))
                return
            }

            let uniqueProducts = Array(Set(collectedProducts)).sorted { $0.id < $1.id }
            completion(.success(uniqueProducts))
        }
    }

    private func fetchProducts(
        for category: String,
        completion: @escaping (Result<[Product], NetworkError>) -> Void
    ) {
        let urlString = "https://dummyjson.com/products/category/\(category)"

        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return
        }

        let task = session.dataTask(with: url) { [weak self] data, _, error in
            guard let self else { return }

            if let error {
                completion(.failure(.requestFailed(error)))
                return
            }

            guard let data else {
                completion(.failure(.noData))
                return
            }

            do {
                let response = try self.decoder.decode(ProductsResponse.self, from: data)
                completion(.success(response.products))
            } catch {
                completion(.failure(.decodingFailed))
            }
        }

        task.resume()
    }
}
