import CoreLocation
import Foundation

struct Pharmacy: Decodable, Identifiable {
    let id: Int
    let name: String
    let address: String
    let city: String
    let lat: Double
    let lon: Double

    var location: CLLocation { CLLocation(latitude: lat, longitude: lon) }
}

struct Match: Identifiable {
    let pharmacy: Pharmacy
    let meters: Double
    var id: Int { pharmacy.id }
    var formattedDistance: String {
        meters < 1000 ? "\(Int(meters.rounded())) m" : (meters / 1000).formatted(.number.precision(.fractionLength(1))) + " km"
    }
}

enum Directory {
    static func load() throws -> [Pharmacy] {
        guard let url = Bundle.main.url(forResource: "pharmacies", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode([Pharmacy].self, from: Data(contentsOf: url))
    }

    static func nearby(_ pharmacies: [Pharmacy], from origin: CLLocation) -> [Match] {
        pharmacies.map { Match(pharmacy: $0, meters: $0.location.distance(from: origin)) }
            .filter { $0.meters <= 25_000 }
            .sorted { ($0.meters, $0.id) < ($1.meters, $1.id) }
            .prefix(5).map { $0 }
    }
}

enum Station: String, CaseIterable, Identifiable {
    case helsinki = "Helsinki Central Station"
    case espoo = "Espoo Centre Station"
    case vantaa = "Tikkurila Station"

    var id: Self { self }

    var location: CLLocation {
        switch self {
        case .helsinki: CLLocation(latitude: 60.1719, longitude: 24.9414)
        case .espoo: CLLocation(latitude: 60.2052, longitude: 24.6563)
        case .vantaa: CLLocation(latitude: 60.2924, longitude: 25.0443)
        }
    }
}
