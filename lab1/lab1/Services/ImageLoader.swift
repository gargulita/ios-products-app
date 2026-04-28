import UIKit

protocol ImageLoading: AnyObject {
    @discardableResult
    func loadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) -> UUID?
    func cancelLoad(_ uuid: UUID)
}

final class ImageLoader: ImageLoading {

    static let shared = ImageLoader()

    private let session: URLSession
    private let cache: ImageCacheProtocol

    private var runningRequests: [UUID: URLSessionDataTask] = [:]
    private let requestsQueue = DispatchQueue(label: "com.lab1.image.loader.requests.queue")

    private init(
        session: URLSession = .shared,
        cache: ImageCacheProtocol = ImageCache.shared
    ) {
        self.session = session
        self.cache = cache
    }

    @discardableResult
    func loadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) -> UUID? {
        if let cachedImage = cache.image(for: urlString) {
            DispatchQueue.main.async {
                completion(cachedImage)
            }
            return nil
        }

        guard let url = URL(string: urlString) else {
            DispatchQueue.main.async {
                completion(nil)
            }
            return nil
        }

        let uuid = UUID()

        let task = session.dataTask(with: url) { [weak self] data, _, error in
            defer {
                self?.removeTask(for: uuid)
            }

            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }

            if error != nil {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            guard let data, let image = UIImage(data: data) else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            self?.cache.insert(image, for: urlString)

            DispatchQueue.main.async {
                completion(image)
            }
        }

        storeTask(task, for: uuid)
        task.resume()

        return uuid
    }

    func cancelLoad(_ uuid: UUID) {
        requestsQueue.sync {
            runningRequests[uuid]?.cancel()
            runningRequests.removeValue(forKey: uuid)
        }
    }

    private func storeTask(_ task: URLSessionDataTask, for uuid: UUID) {
        requestsQueue.sync {
            runningRequests[uuid] = task
        }
    }

    private func removeTask(for uuid: UUID) {
        requestsQueue.sync {
            runningRequests.removeValue(forKey: uuid)
        }
    }
}
