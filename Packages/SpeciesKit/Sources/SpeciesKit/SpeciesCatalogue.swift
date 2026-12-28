import Foundation

/// Loads every species bundled with the app. Adding a species means adding a JSON file.
public enum SpeciesCatalogue {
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

    /// Returns all species, sorted by common name.
    public static func load() throws -> [Species] {
        let files = contentFiles()
        guard !files.isEmpty else { throw LoadError.noContent }
        return try files.map(decode)
            .sorted { $0.commonName.localizedStandardCompare($1.commonName) == .orderedAscending }
    }

    static func contentFiles() -> [URL] {
        Bundle.module.urls(forResourcesWithExtension: "json", subdirectory: "Species") ?? []
    }

    static func decode(_ file: URL) throws -> Species {
        do {
            return try JSONDecoder().decode(Species.self, from: Data(contentsOf: file))
        } catch {
            throw LoadError.invalidFile(name: file.lastPathComponent, reason: String(describing: error))
        }
    }
}
