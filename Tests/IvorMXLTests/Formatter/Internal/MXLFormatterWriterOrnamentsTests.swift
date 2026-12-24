// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLFormatterWriterOrnamentsTests {
}

// MARK: -

extension MXLFormatterWriterOrnamentsTests {
    @Test(arguments: ["below", "main", "upper"])
    func writeEmptyTrillSound_keepsEveryStartNote(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<shake start-note="\#(value)"/>"#,
                                    MXLParser.parseEmptyTrillSound) { $0.writeEmptyTrillSound(.shake, $1) }
    }

    @Test(arguments: ["half", "unison", "whole"])
    func writeEmptyTrillSound_keepsEveryTrillStep(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<shake trill-step="\#(value)"/>"#,
                                    MXLParser.parseEmptyTrillSound) { $0.writeEmptyTrillSound(.shake, $1) }
    }

    @Test(arguments: ["half", "none", "whole"])
    func writeEmptyTrillSound_keepsEveryTwoNoteTurn(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<shake two-note-turn="\#(value)"/>"#,
                                    MXLParser.parseEmptyTrillSound) { $0.writeEmptyTrillSound(.shake, $1) }
    }

    @Test
    func writeEmptyTrillSound_roundTrips() throws {
        let original = try MXLParser.parseEmptyTrillSound(node(#"<shake placement="below" trill-step="unison" beats="6"/>"#))
        let written = writtenNode { $0.writeEmptyTrillSound(.shake, original) }

        #expect(try MXLParser.parseEmptyTrillSound(written) == original)
    }

    @Test
    func writeHorizontalTurn_roundTrips() throws {
        let original = try MXLParser.parseHorizontalTurn(node(#"<delayed-turn slash="yes" start-note="upper"/>"#))
        let written = writtenNode { $0.writeHorizontalTurn(.delayedTurn, original) }

        #expect(try MXLParser.parseHorizontalTurn(written) == original)
    }

    @Test
    func writeMordent_roundTrips() throws {
        let original = try MXLParser.parseMordent(node(#"<mordent long="no" departure="above" last-beat="70"/>"#))
        let written = writtenNode { $0.writeMordent(.mordent, original) }

        #expect(try MXLParser.parseMordent(written) == original)
    }

    @Test
    func writeOrnaments_keepsID() throws {
        try expectFaithfulRoundTrip(#"<ornaments id="o1"><turn/></ornaments>"#,
                                    MXLParser.parseOrnaments) { $0.writeOrnaments($1) }
    }

    @Test
    func writeOrnaments_roundTrips() throws {
        let original = try MXLParser.parseOrnaments(node(#"""
            <ornaments><trill-mark placement="above" trill-step="half" beats="4"/><accidental-mark>sharp</accidental-mark>
            <wavy-line type="start" number="1"/></ornaments>
            """#))
        let written = writtenNode { $0.writeOrnaments(original) }

        #expect(try MXLParser.parseOrnaments(written) == original)
    }

    @Test
    func writeOrnaments_schleiferRoundTrips() throws {
        let original = try MXLParser.parseOrnaments(node(#"""
            <ornaments><schleifer placement="above" default-y="4"/>
            <other-ornament smufl="ornamentHaydn">h</other-ornament></ornaments>
            """#))
        let written = writtenNode { $0.writeOrnaments(original) }

        #expect(try MXLParser.parseOrnaments(written) == original)
    }

    @Test(arguments: ["delayed-inverted-turn",
                      "delayed-turn",
                      "haydn",
                      "inverted-mordent",
                      "inverted-turn",
                      "inverted-vertical-turn",
                      "mordent",
                      "schleifer",
                      "shake",
                      "trill-mark",
                      "turn",
                      "vertical-turn"])
    func writeOrnamentsContent_keepsEveryTurnAndTrill(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<\#(value) placement="above"/>"#,
                                    MXLParser.parseOrnamentsContent) { $0.writeOrnamentsContent($1) }
    }

    @Test(arguments: ["single", "start", "stop", "unmeasured"])
    func writeTremolo_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<tremolo type="\#(value)">2</tremolo>"#,
                                    MXLParser.parseTremolo) { $0.writeTremolo($1) }
    }

    @Test
    func writeTremolo_roundTrips() throws {
        let original = try MXLParser.parseTremolo(node(#"<tremolo type="start" placement="above" smufl="tremolo3">3</tremolo>"#))
        let written = writtenNode { $0.writeTremolo(original) }

        #expect(try MXLParser.parseTremolo(written) == original)
    }

    @Test
    func writeWavyLine_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <wavy-line type="continue" number="2" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" placement="above"
            color="#800080" smufl="wiggleTrill" start-note="upper" trill-step="half" two-note-turn="half" accelerate="yes"
            beats="4" second-beat="25" last-beat="75"/>
            """#,
                                    MXLParser.parseWavyLine) { $0.writeWavyLine($1) }
    }

    @Test
    func writeWavyLine_roundTrips() throws {
        let original = try MXLParser.parseWavyLine(node(#"<wavy-line type="stop" number="2" smufl="wiggleTrill" accelerate="no"/>"#))
        let written = writtenNode { $0.writeWavyLine(original) }

        #expect(try MXLParser.parseWavyLine(written) == original)
    }
}
