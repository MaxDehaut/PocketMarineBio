/// An entry in a list that forms a tree, where each entry names its parent.
protocol TreeItem: Equatable {
    var id: String { get }
    var parent: String? { get }
}

extension Taxon: TreeItem {}
extension Place: TreeItem {}

extension Array where Element: TreeItem {
    /// An entry and everything above it, from the top down. Empty if the id is unknown.
    func lineage(to id: String) -> [Element] {
        var lineage: [Element] = []
        var nextID: String? = id
        while let item = first(where: { $0.id == nextID }), !lineage.contains(item) {
            lineage.insert(item, at: 0)
            nextID = item.parent
        }
        return lineage
    }
}
