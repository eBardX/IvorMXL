// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLFormatterWriterPercussion2Tests {
}

// MARK: -

extension MXLFormatterWriterPercussion2Tests {
    @Test(arguments: ["center", "cymbal bell", "cymbal edge", "rim"])
    func writePercussion_keepsEveryStickLocation(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<percussion><stick-location>\#(value)</stick-location></percussion>"#,
                                    MXLParser.parsePercussion) { $0.writePercussion($1) }
    }

    @Test
    func writePercussion_otherPercussionRoundTrips() throws {
        let original = try MXLParser.parsePercussion(node(#"""
            <percussion><other-percussion smufl="pictWhistle">whistle</other-percussion></percussion>
            """#))
        let written = writtenNode { $0.writePercussion(original) }

        #expect(try MXLParser.parsePercussion(written) == original)
    }

    @Test
    func writePercussion_stickLocationRoundTrips() throws {
        let original = try MXLParser.parsePercussion(node(#"<percussion halign="center"><stick-location>cymbal bell</stick-location></percussion>"#))
        let written = writtenNode { $0.writePercussion(original) }

        #expect(try MXLParser.parsePercussion(written) == original)
    }

    @Test
    func writePercussion_timpaniRoundTrips() throws {
        let original = try MXLParser.parsePercussion(node(#"<percussion><timpani/></percussion>"#))
        let written = writtenNode { $0.writePercussion(original) }

        #expect(try MXLParser.parsePercussion(written) == original)
    }

    @Test(arguments: ["celesta",
                      "chimes",
                      "glockenspiel",
                      "lithophone",
                      "mallet",
                      "marimba",
                      "steel drums",
                      "tubaphone",
                      "tubular chimes",
                      "vibraphone",
                      "xylophone"])
    func writePitched_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<pitched>\#(value)</pitched>"#,
                                    MXLParser.parsePitched) { $0.writePitched($1) }
    }

    @Test
    func writePitched_roundTrips() throws {
        let original = try MXLParser.parsePitched(node(#"<pitched smufl="pictXyl">xylophone</pitched>"#))
        let written = writtenNode { $0.writePitched(original) }

        #expect(try MXLParser.parsePitched(written) == original)
    }

    @Test(arguments: ["hard", "medium", "shaded", "soft", "x"])
    func writeStick_keepsEveryMaterial(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<stick><stick-type>yarn</stick-type><stick-material>\#(value)</stick-material></stick>"#,
                                    MXLParser.parseStick) { $0.writeStick($1) }
    }

    @Test(arguments: ["bass drum",
                      "double bass drum",
                      "glockenspiel",
                      "gum",
                      "hammer",
                      "superball",
                      "timpani",
                      "wound",
                      "xylophone",
                      "yarn"])
    func writeStick_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<stick><stick-type>\#(value)</stick-type><stick-material>soft</stick-material></stick>"#,
                                    MXLParser.parseStick) { $0.writeStick($1) }
    }

    @Test
    func writeStick_roundTrips() throws {
        let original = try MXLParser.parseStick(node(#"""
            <stick tip="left" dashed-circle="yes"><stick-type>bass drum</stick-type><stick-material>soft</stick-material>
            </stick>
            """#))
        let written = writtenNode { $0.writeStick(original) }

        #expect(try MXLParser.parseStick(written) == original)
    }

    @Test(arguments: ["bamboo scraper",
                      "board clapper",
                      "cabasa",
                      "castanets",
                      "castanets with handle",
                      "claves",
                      "football rattle",
                      "guiro",
                      "log drum",
                      "maraca",
                      "maracas",
                      "quijada",
                      "rainstick",
                      "ratchet",
                      "reco-reco",
                      "sandpaper blocks",
                      "slit drum",
                      "temple block",
                      "vibraslap",
                      "whip",
                      "wood block"])
    func writeWood_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<wood>\#(value)</wood>"#,
                                    MXLParser.parseWood) { $0.writeWood($1) }
    }

    @Test
    func writeWood_keepsSmufl() throws {
        try expectFaithfulRoundTrip(#"<wood smufl="pictWoodBlock">wood block</wood>"#,
                                    MXLParser.parseWood) { $0.writeWood($1) }
    }

    @Test
    func writeWood_roundTrips() throws {
        let original = try MXLParser.parseWood(node(#"<wood>temple block</wood>"#))
        let written = writtenNode { $0.writeWood(original) }

        #expect(try MXLParser.parseWood(written) == original)
    }
}
