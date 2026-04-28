import UIKit

protocol ImageCacheProtocol: AnyObject {
    func image(for url: String) -> UIImage?
    func insert(_ image: UIImage, for url: String)
    func clear()
}

final class ImageCache: ImageCacheProtocol {
    static let shared = ImageCache()

    private let cache = NSCache<NSString, UIImage>()

    private init() {}

    func image(for url: String) -> UIImage? {
        cache.object(forKey: url as NSString)
    }

    func insert(_ image: UIImage, for url: String) {
        cache.setObject(image, forKey: url as NSString)
    }

    func clear() {
        cache.removeAllObjects()
    }
}
