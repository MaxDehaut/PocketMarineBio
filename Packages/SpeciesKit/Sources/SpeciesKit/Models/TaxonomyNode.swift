import Foundation

/// A group with everything below it. Only groups that contain a species are included.
public struct TaxonomyNode: Identifiable, Hashable, Sendable {
    public let taxon: Taxon
    public let children: [TaxonomyNode]
    /// Species directly in this group. Only a genus has any.
    public let species: [Species]

    public var id: String { taxon.id }

    /// Every species in this group and the groups below it.
    public var allSpecies: [Species] { species + children.flatMap(\.allSpecies) }

    /// Ids of this group and the groups below it.
    public var allIDs: [String] { [id] + children.flatMap(\.allIDs) }

    /// Ids to open together: this group, then each group below it until the tree branches.
    /// This saves a tap for every step that offers no choice.
    public var idsToFirstBranch: [String] {
        [id] + (children.count == 1 ? children[0].idsToFirstBranch : [])
    }
}

extension SpeciesCatalogue {
    /// The tree of life as far as the app covers it, from the kingdoms down.
    /// It is worked out from the taxa and species, so it grows as they are added.
    public var taxonomy: [TaxonomyNode] { nodes(below: nil) }

    /// Every species in a group, sorted by common name.
    public func species(in taxon: Taxon) -> [Species] {
        species.filter { lineage(of: $0).contains(taxon) }
    }

    private func nodes(below parent: String?) -> [TaxonomyNode] {
        taxa.filter { $0.parent == parent }
            .sorted { $0.name < $1.name }
            .map { taxon in
                TaxonomyNode(
                    taxon: taxon,
                    children: nodes(below: taxon.id),
                    species: species.filter { $0.classification.genus == taxon.id }
                )
            }
            .filter { !$0.allSpecies.isEmpty }
    }
}
