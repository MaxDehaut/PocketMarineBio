import Foundation

/// A dive region shown as a pin on the world map.
public struct Region: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let latitude: Double
    public let longitude: Double
}
