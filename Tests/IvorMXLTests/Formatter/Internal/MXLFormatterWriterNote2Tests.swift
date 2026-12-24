// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLFormatterWriterNote2Tests {
}

// MARK: -

extension MXLFormatterWriterNote2Tests {
    @Test(arguments: ["arrow down",
                      "arrow up",
                      "back slashed",
                      "circle dot",
                      "circle-x",
                      "circled",
                      "cluster",
                      "cross",
                      "diamond",
                      "do",
                      "fa",
                      "fa up",
                      "inverted triangle",
                      "la",
                      "left triangle",
                      "mi",
                      "none",
                      "normal",
                      "other",
                      "re",
                      "rectangle",
                      "slash",
                      "slashed",
                      "so",
                      "square",
                      "ti",
                      "triangle",
                      "x"])
    func writeNotehead_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<notehead>\#(value)</notehead>"#,
                                    MXLParser.parseNoteNotehead) { $0.writeNotehead($1) }
    }

    @Test
    func writeNotehead_roundTrips() throws {
        let original = try MXLParser.parseNoteNotehead(node(##"""
            <notehead filled="yes" parentheses="yes" smufl="noteheadXBlack" color="#000080">x</notehead>
            """##))
        let written = writtenNode { $0.writeNotehead(original) }

        #expect(try MXLParser.parseNoteNotehead(written) == original)
    }

    @Test(arguments: ["cue", "full", "grace-cue", "large"])
    func writeNoteKind_keepsEverySize(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<type size="\#(value)">quarter</type>"#,
                                    MXLParser.parseNoteKind) { $0.writeNoteKind($1) }
    }

    @Test
    func writeNoteKind_roundTrips() throws {
        let original = try MXLParser.parseNoteKind(node(#"<type size="cue">eighth</type>"#))
        let written = writtenNode { $0.writeNoteKind(original) }

        #expect(try MXLParser.parseNoteKind(written) == original)
    }

    @Test
    func writeNoteSize_roundTrips() throws {
        let original = try MXLParser.parseNoteSize(node(#"<note-size type="grace-cue">60</note-size>"#))
        let written = writtenNode { $0.writeNoteSize(original) }

        #expect(try MXLParser.parseNoteSize(written) == original)
    }

    @Test
    func writePitch_roundTrips() throws {
        let original = try MXLParser.parsePitch(node(#"<pitch><step>E</step><alter>-0.5</alter><octave>3</octave></pitch>"#))
        let written = writtenNode { $0.writePitch(original) }

        #expect(try MXLParser.parsePitch(written) == original)
    }

    @Test
    func writeRest_roundTrips() throws {
        let original = try MXLParser.parseRest(node(#"<rest measure="yes"><display-step>D</display-step><display-octave>5</display-octave></rest>"#))
        let written = writtenNode { $0.writeRest(original) }

        #expect(try MXLParser.parseRest(written) == original)
    }

    @Test(arguments: ["double", "down", "none", "up"])
    func writeStem_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<stem>\#(value)</stem>"#,
                                    MXLParser.parseStem) { $0.writeStem($1) }
    }

    @Test
    func writeStem_keepsPosition() throws {
        try expectFaithfulRoundTrip(#"<stem default-x="10" default-y="20" relative-x="-5" relative-y="2.5">up</stem>"#,
                                    MXLParser.parseStem) { $0.writeStem($1) }
    }

    @Test
    func writeStem_roundTrips() throws {
        let original = try MXLParser.parseStem(node(#"<stem default-y="30" relative-y="2">double</stem>"#))
        let written = writtenNode { $0.writeStem(original) }

        #expect(try MXLParser.parseStem(written) == original)
    }

    @Test
    func writeTie_roundTrips() throws {
        let original = try MXLParser.parseTie(node(#"<tie type="stop" time-only="1,2"/>"#))
        let written = writtenNode { $0.writeTie(original) }

        #expect(try MXLParser.parseTie(written) == original)
    }

    @Test
    func writeTimeModification_roundTrips() throws {
        let original = try MXLParser.parseTimeModification(node(#"""
            <time-modification><actual-notes>3</actual-notes><normal-notes>2</normal-notes>
            <normal-type>quarter</normal-type><normal-dot/></time-modification>
            """#))
        let written = writtenNode { $0.writeTimeModification(original) }

        #expect(try MXLParser.parseTimeModification(written) == original)
    }

    @Test
    func writeUnpitched_keepsAbsentDisplayPosition() throws {
        try expectFaithfulRoundTrip(#"<unpitched/>"#,
                                    MXLParser.parseUnpitched) { $0.writeUnpitched($1) }
    }

    @Test
    func writeUnpitched_roundTrips() throws {
        let original = try MXLParser.parseUnpitched(node(#"<unpitched><display-step>F</display-step><display-octave>4</display-octave></unpitched>"#))
        let written = writtenNode { $0.writeUnpitched(original) }

        #expect(try MXLParser.parseUnpitched(written) == original)
    }
}
