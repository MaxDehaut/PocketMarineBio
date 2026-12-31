import Foundation

/// The places, taxa and species bundled with the app. Adding a species means adding a folder and listing it in species.json.
public struct SpeciesCatalogue: Sendable {
    /// Sorted by name.
    public let places: [Place]
    /// Sorted by common name.
    public let species: [Species]
    public let taxa: [Taxon]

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
        guard let resources = Bundle.module.resourceURL,
              let placesFile = Bundle.module.url(forResource: "Places", withExtension: "json"),
              let taxaFile = Bundle.module.url(forResource: "Taxonomy", withExtension: "json")
        else { throw LoadError.noContent }
        let listed = try decode([Taxon].self, from: taxaFile)
        let taxa = try listed.map { try $0.loadingPages(from: resources, path: listed.folderPath(of: $0.id)) }
        return SpeciesCatalogue(
            places: try decode([Place].self, from: placesFile),
            species: try SpeciesFolder.all(in: resources, taxa: taxa).map { try $0.load() },
            taxa: taxa
        )
    }

    init(places: [Place], species: [Species], taxa: [Taxon]) {
        self.taxa = taxa
        self.places = places.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        self.species = species.sorted { $0.commonName.localizedStandardCompare($1.commonName) == .orderedAscending }
    }

    /// The groups a species belongs to, from kingdom to genus.
    public func lineage(of species: Species) -> [Taxon] {
        taxa.lineage(to: species.classification.genus)
    }

    static func decode<Content: Decodable>(_ type: Content.Type, from file: URL) throws -> Content {
        do {
            return try JSONDecoder().decode(type, from: Data(contentsOf: file))
        } catch {
            throw LoadError.invalidFile(name: file.lastPathComponent, reason: String(describing: error))
        }
    }
}

extension [Taxon] {
    /// The folder of a group, from the Resources folder: "Taxonomy", then one folder per group from the kingdom down.
    func folderPath(of id: String) -> String {
        (["Taxonomy"] + lineage(to: id).map(\.id)).joined(separator: "/")
    }
}
