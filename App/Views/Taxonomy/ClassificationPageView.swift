import SpeciesKit
import SwiftUI

/// The path from kingdom to species. Groups with more to read open their own page.
struct ClassificationPageView: View {
    let species: Species
    let lineage: [Taxon]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ContentPage(title: "Classification") {
            ForEach(Array(lineage.enumerated()), id: \.element.id) { depth, taxon in
                Group {
                    if taxon.hasDetails {
                        NavigationLink(value: taxon) { row(for: taxon) }
                            .buttonStyle(.plain)
                    } else {
                        row(for: taxon)
                    }
                }
                .padding(.leading, indent(at: depth))
            }
            VStack(alignment: .leading, spacing: 12) {
                step(rank: "Species", name: species.scientificName, isItalic: true, summary: species.commonName)
                ContentBlocks(blocks: species.classification.blocks, factStyle: .stacked)
            }
            .padding(.leading, indent(at: lineage.count))
        }
    }

    private func row(for taxon: Taxon) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                step(
                    rank: taxon.rank.title,
                    name: taxon.name,
                    isItalic: taxon.rank == .genus,
                    summary: taxon.summary
                )
                if let illustration = taxon.illustration {
                    IllustrationView(illustration: illustration, maxHeight: 90)
                }
            }
            Spacer(minLength: 8)
            if taxon.hasDetails {
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(Rectangle())
    }

    private func step(rank: String, name: String, isItalic: Bool, summary: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(rank).font(.caption).foregroundStyle(.secondary)
            Text(name).font(.headline).italic(isItalic)
            Text(summary).font(.subheadline)
        }
        .accessibilityElement(children: .combine)
    }

    /// Steps each rank to the right, except at very large text sizes, which need the full width.
    private func indent(at depth: Int) -> CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 0 : CGFloat(depth) * 10
    }
}
