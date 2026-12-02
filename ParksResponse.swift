import Foundation

struct ParksResponse: Codable {
    let data: [Park]
    let total: String
}

struct Park: Codable, Identifiable, Hashable {
    let id: String
    let fullName: String
    let description: String
    let latitude: String
    let longitude: String
    let images: [ParkImage]
    let name: String
    let states: String
}

struct ParkImage: Codable, Identifiable, Hashable {
    let title: String
    let caption: String
    let url: String
    var id: String { url }
}
