import Foundation

struct ProductsResponse: Codable {
    let products: [Product]
}

struct Product: Codable, Hashable {
    let id: Int
    let title: String
    let description: String
    let price: Double
    let category: String
    let thumbnail: String
    let images: [String]
}
