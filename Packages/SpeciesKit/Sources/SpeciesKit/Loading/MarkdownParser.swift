import Foundation

/// Splits a page into blocks. Supports the small part of Markdown listed in the content guide:
/// `##` headings, paragraphs, `-` lists, and images on a line of their own.
/// Inline styles stay in the text, for the app to render.
enum MarkdownParser {
    enum Block: Equatable {
        case heading(String)
        case paragraph(String)
        /// A list where every item reads `- **Label:** value`.
        case facts([Fact])
        case list([String])
        case image(description: String, path: String)
    }

    static func parse(_ markdown: String) -> [Block] {
        var blocks: [Block] = []
        var paragraph: [String] = []
        var items: [String] = []

        func finishBlock() {
            if !paragraph.isEmpty { blocks.append(.paragraph(paragraph.joined(separator: " "))) }
            if !items.isEmpty {
                let facts = items.compactMap(fact)
                blocks.append(facts.count == items.count ? .facts(facts) : .list(items))
            }
            paragraph = []
            items = []
        }

        for line in markdown.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let line = line.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                finishBlock()
            } else if line.hasPrefix("## ") {
                finishBlock()
                blocks.append(.heading(String(line.dropFirst(3))))
            } else if let match = line.wholeMatch(of: /!\[(.*?)\]\((.+?)\)/) {
                finishBlock()
                blocks.append(.image(description: String(match.1), path: String(match.2)))
            } else if line.hasPrefix("- ") {
                if !paragraph.isEmpty { finishBlock() }
                items.append(String(line.dropFirst(2)))
            } else if let last = items.popLast() {
                items.append("\(last) \(line)")  // A wrapped list item.
            } else {
                paragraph.append(line)
            }
        }
        finishBlock()
        return blocks
    }

    private static func fact(_ item: String) -> Fact? {
        item.wholeMatch(of: /\*\*(.+?):\*\*\s+(.+)/).map { Fact(label: String($0.1), value: String($0.2)) }
    }
}
