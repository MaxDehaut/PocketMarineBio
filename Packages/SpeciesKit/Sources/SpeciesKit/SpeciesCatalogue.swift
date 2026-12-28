import Foundation

/// The regions and species bundled with the app. Adding a species means adding a JSON file.
public struct SpeciesCatalogue: Sendable {
    /// Sorted by name.
    public let regions: [Region]
    /// Sorted by common name.
    public let species: [Species]

    public enum LoadError: Error, LocalizedError {
        case noContent
        case invalidFile(name: String, reason: String)

        public var errorDescription: String? {
            switch self {
            case .noContent: "No species content found in the app bundle."
            case let .invalidFile(name, reason): "\(name) could not be read: \(reason)"
            }
        }
    }

    public static func load() throws -> SpeciesCatalogue {
        let files = contentFiles()
        guard !files.isEmpty, let regionsFile = Bundle.module.url(forResource: "Regions", withExtension: "json") else {
            throw LoadError.noContent
        }
        return SpeciesCatalogue(
            regions: try decode([Region].self, from: regionsFile),
            species: try files.map { try decode(Species.self, from: $0) }
        )
    }

    init(regions: [Region], species: [Species]) {
        self.regions = regions.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        self.species = species.sorted { $0.commonName.localizedStandardCompare($1.commonName) == .orderedAscending }
    }

    public func species(in region: Region) -> [Species] {
        species.filter { $0.regions.contains(region.id) }
    }

    static func contentFiles() -> [URL] {
        Bundle.module.urls(forResourcesWithExtension: "json", subdirectory: "Species") ?? []
    }

    static func decode<Content: Decodable>(_ type: Content.Type, from file: URL) throws -> Content {
        do {
            return try JSONDecoder().decode(type, from: Data(contentsOf: file))
        } catch {
            throw LoadError.invalidFile(name: file.lastPathComponent, reason: String(describing: error))
        }
    }
}
