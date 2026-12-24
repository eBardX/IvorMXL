// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLDirectionKindContentWordsTests {
}

// MARK: -

extension MXLDirectionKindContentWordsTests {
    @Test
    func equality() {
        let words = MXLDirection.Kind.Content.Words.words(MXLFormattedTextID(value: "poco"))

        #expect(words == .words(MXLFormattedTextID(value: "poco")))
        #expect(words != .words(MXLFormattedTextID(value: "cresc.")))
    }

    @Test
    func parse_keepsEveryPieceInOrder() throws {
        let content = try MXLParser.parseDirectionKindContent(node("""
        <direction-type>
          <words>poco</words>
          <symbol>dynamicForte</symbol>
          <words>cresc.</words>
        </direction-type>
        """))

        guard case let .words(items) = content
        else {
            Issue.record("Expected words")
            return
        }

        let values = items.map { item in
            switch item {
            case let .symbol(symbol):
                "symbol \(symbol.value)"

            case let .words(words):
                words.value
            }
        }

        #expect(values == ["poco", "symbol dynamicForte", "cresc."])
    }
}
