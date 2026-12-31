import SpeciesKit
import SwiftUI

/// The tree of life as far as the app covers it. Tap a group to open or close it, or a page or species to read it.
struct TaxonomyTreeView: View {
    let roots: [TaxonomyNode]
    @State private var openIDs: Set<String>
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(roots: [TaxonomyNode]) {
        self.roots = roots
        _openIDs = State(initialValue: Set(roots.flatMap(\.idsToFirstBranch)))
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(visibleRows) { row in
                    content(of: row)
                        .padding(.vertical, 10)
                        .padding(.leading, CGFloat(row.depth) * step)
                        .background(alignment: .leading) { guides(to: row.depth) }
                }
            }
            .padding()
            .readableWidth()
        }
        .navigationTitle("Taxonomy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(allOpen ? "Close all" : "Open all") {
                change { openIDs = allOpen ? [] : allIDs }
            }
        }
    }

    // MARK: Rows

    private struct Row: Identifiable {
        enum Kind {
            case group(TaxonomyNode)
            case page(TaxonPage)
            case species(Species)
        }

        let kind: Kind
        let depth: Int

        var id: String {
            switch kind {
            case let .group(node): "group-\(node.id)"
            case let .page(item): "page-\(item.taxon.id)-\(item.page.id)"
            case let .species(species): "species-\(species.id)"
            }
        }
    }

    private var visibleRows: [Row] { roots.flatMap { rows(for: $0, depth: 0) } }

    private func rows(for node: TaxonomyNode, depth: Int) -> [Row] {
        let row = Row(kind: .group(node), depth: depth)
        guard openIDs.contains(node.id) else { return [row] }
        return [row]
            + node.taxon.pages.map { Row(kind: .page(TaxonPage(taxon: node.taxon, page: $0)), depth: depth + 1) }
            + node.children.flatMap { rows(for: $0, depth: depth + 1) }
            + node.species.map { Row(kind: .species($0), depth: depth + 1) }
    }

    @ViewBuilder private func content(of row: Row) -> some View {
        switch row.kind {
        case let .group(node): groupRow(node)
        case let .page(item): pageRow(item)
        case let .species(species): speciesRow(species)
        }
    }

    private func groupRow(_ node: TaxonomyNode) -> some View {
        let isOpen = openIDs.contains(node.id)
        let count = node.allSpecies.count
        return HStack(spacing: 8) {
            Button { toggle(node) } label: {
                HStack(spacing: 10) {
                    Image(systemName: "chevron.right")
                        .font(.footnote.bold())
                        .foregroundStyle(.tint)
                        .rotationEffect(.degrees(isOpen ? 90 : 0))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(node.taxon.rank.title).font(.caption).foregroundStyle(.secondary)
                        Text(node.taxon.name).font(.headline).italic(node.taxon.rank == .genus)
                        Text("\(count) species").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityValue(isOpen ? "Open" : "Closed")

            NavigationLink(value: node.taxon) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("About \(node.taxon.name)")
        }
    }

    private func pageRow(_ item: TaxonPage) -> some View {
        NavigationLink(value: item) {
            HStack(spacing: 10) {
                Image(systemName: "doc.text").foregroundStyle(.tint).accessibilityHidden(true)
                Text(item.page.title)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").foregroundStyle(.tint).accessibilityHidden(true)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("About \(item.taxon.name)")
    }

    private func speciesRow(_ species: Species) -> some View {
        NavigationLink(value: species) {
            HStack {
                SpeciesName(species: species)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").foregroundStyle(.tint).accessibilityHidden(true)
            }
            .padding(12)
            .background(.tint.opacity(0.12), in: .rect(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Layout

    /// Each rank steps to the right, except at very large text sizes, which need the full width.
    private var step: CGFloat { dynamicTypeSize.isAccessibilitySize ? 0 : 14 }

    /// One line for each open group above the row, under the middle of its chevron.
    @ViewBuilder private func guides(to depth: Int) -> some View {
        if step > 0 {
            HStack(spacing: step - 1) {
                ForEach(0..<depth, id: \.self) { _ in
                    Rectangle().fill(.quaternary).frame(width: 1)
                }
            }
            .padding(.leading, 4)
            .accessibilityHidden(true)
        }
    }

    // MARK: Opening and closing

    private var allIDs: Set<String> { Set(roots.flatMap(\.allIDs)) }
    private var allOpen: Bool { openIDs == allIDs }

    private func toggle(_ node: TaxonomyNode) {
        change {
            if openIDs.contains(node.id) {
                openIDs.subtract(node.allIDs)
            } else {
                openIDs.formUnion(node.idsToFirstBranch)
            }
        }
    }

    private func change(_ update: () -> Void) {
        withAnimation(reduceMotion ? nil : .snappy, update)
    }
}
