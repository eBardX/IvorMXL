// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterBarlineTests {
}

// MARK: -

extension MXLFormatterWriterBarlineTests {
    @Test
    func format_roundTripsBarline() throws {
        let barline = MXLBarline(barStyle: MXLBarline.StyleColor(value: .lightHeavy,
                                                                 color: "#123456"),
                                 ending: MXLEnding(value: "1.",
                                                   number: [1],
                                                   kind: .start,
                                                   printsObject: true,
                                                   system: .onlyTop,
                                                   endLength: 10,
                                                   textX: 2,
                                                   textY: 3),
                                 repeat: MXLRepeat(direction: .backward,
                                                   times: 2,
                                                   isAfterJump: false,
                                                   winged: .doubleCurved),
                                 location: .right,
                                 segnoAttribute: "segno-a",
                                 codaAttribute: "coda-a",
                                 divisions: 2)
        let document = document(items: [.barline(barline)])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test
    func format_roundTripsBarlineChildren() throws {
        let barline = MXLBarline(footnote: MXLFormattedText(value: "note"),
                                 wavyLine: MXLWavyLine(kind: .stop),
                                 segno: MXLSegno(),
                                 coda: MXLCoda(),
                                 fermata: [MXLFermata(value: .doubleSquare),
                                           MXLFermata(value: .normal, kind: .inverted)],
                                 location: .right)
        let document = document(items: [.barline(barline)])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test
    func writeBarline_keepsEveryDetail() throws {
        try expectFaithfulRoundTrip(#"""
            <barline id="b1" location="right" segno="s" coda="c" divisions="4"><bar-style color="#800080">heavy</bar-style>
            <footnote>See preface</footnote><level reference="yes">editorial</level><segno/><coda/></barline>
            """#,
                                    MXLParser.parseBarline) { $0.writeBarline($1) }
    }

    @Test(arguments: ["dashed",
                      "dotted",
                      "heavy",
                      "heavy-heavy",
                      "heavy-light",
                      "light-heavy",
                      "light-light",
                      "none",
                      "regular",
                      "short",
                      "tick"])
    func writeBarline_keepsEveryStyle(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<barline><bar-style>\#(value)</bar-style></barline>"#,
                                    MXLParser.parseBarline) { $0.writeBarline($1) }
    }
}
