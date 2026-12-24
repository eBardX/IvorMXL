// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterPartListTests {
}

// MARK: -

extension MXLFormatterWriterPartListTests {
    @Test
    func format_roundTripsRichPartGroup() throws {
        let nameDisplay = MXLNameDisplay(items: [.accidentalText(MXLAccidentalText(value: .sharp)),
                                                 .displayText(MXLFormattedText(value: "Str."))],
                                         printsObject: true)
        let partGroup = MXLPartGroup(name: MXLGroupName(value: "Strings",
                                                        text: MXLGroupName.Text()),
                                     nameDisplay: nameDisplay,
                                     abbreviation: MXLGroupName(value: "Str.",
                                                                text: MXLGroupName.Text()),
                                     symbol: MXLGroupSymbol(value: .bracket),
                                     barline: MXLGroupBarline(value: .yes),
                                     stretchesTimeSignature: true,
                                     footnote: MXLFormattedText(value: "editorial"),
                                     level: MXLLevel(value: "*",
                                                     display: MXLLevel.Display()),
                                     kind: .start,
                                     number: "2")
        let document = document(partListItems: [.partGroup(partGroup),
                                                scorePart(),
                                                .partGroup(MXLPartGroup(stretchesTimeSignature: false,
                                                                        kind: .stop,
                                                                        number: "2"))])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test(arguments: ["Mensurstrich", "no", "yes"])
    func writeGroupBarline_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(##"<group-barline color="#800080">\##(value)</group-barline>"##,
                                    MXLParser.parseGroupBarline) { $0.writeGroupBarline($1) }
    }

    @Test
    func writeGroupName_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <group-name default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic"
            font-size="12" font-weight="bold" color="#800080" justify="center">Winds</group-name>
            """#,
                                    MXLParser.parseGroupName) { $0.writeGroupName(.groupName, $1) }
    }

    @Test(arguments: ["brace", "bracket", "line", "none", "square"])
    func writeGroupSymbol_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(##"<group-symbol color="#800080">\##(value)</group-symbol>"##,
                                    MXLParser.parseGroupSymbol) { $0.writeGroupSymbol($1) }
    }

    @Test
    func writePartName_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <part-name default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic"
            font-size="12" font-weight="bold" color="#800080" print-object="no" justify="center">Flute</part-name>
            """#,
                                    MXLParser.parsePartName) { $0.writePartName(.partName, $1) }
    }

    @Test
    func writeScorePart_keepsEveryDetail() throws {
        try expectFaithfulRoundTrip(#"""
            <score-part xmlns:xlink="http://www.w3.org/1999/xlink" id="P1"><identification><source>Autograph</source>
            </identification><part-link xlink:href="flute.musicxml"><instrument-link id="I1"/><group-link>parts</group-link>
            </part-link><part-name>Flute</part-name><part-abbreviation>Fl.</part-abbreviation><group>score</group>
            <score-instrument id="I1"><instrument-name>Flute</instrument-name>
            <instrument-abbreviation>Fl.</instrument-abbreviation></score-instrument><player id="PL1">
            <player-name>First</player-name></player><midi-device id="I1" port="2">Synth</midi-device><midi-instrument id="I1">
            <midi-channel>1</midi-channel></midi-instrument></score-part>
            """#,
                                    MXLParser.parseScorePart) { $0.writeScorePart($1) }
    }
}
