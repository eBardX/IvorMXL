// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLFormatterWriterPercussionTests {
}

// MARK: -

extension MXLFormatterWriterPercussionTests {
    @Test(arguments: ["bow",
                      "chime hammer",
                      "coin",
                      "drum stick",
                      "finger",
                      "fingernail",
                      "fist",
                      "guiro scraper",
                      "hammer",
                      "hand",
                      "jazz stick",
                      "knitting needle",
                      "metal hammer",
                      "slide brush on gong",
                      "snare stick",
                      "spoon mallet",
                      "superball",
                      "triangle beater",
                      "triangle beater plain",
                      "wire brush"])
    func writeBeater_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<beater>\#(value)</beater>"#,
                                    MXLParser.parseBeater) { $0.writeBeater($1) }
    }

    @Test
    func writeBeater_roundTrips() throws {
        let original = try MXLParser.parseBeater(node(#"<beater tip="northeast">jazz stick</beater>"#))
        let written = writtenNode { $0.writeBeater(original) }

        #expect(try MXLParser.parseBeater(written) == original)
    }

    @Test(arguments: ["anvil",
                      "auto horn",
                      "bird whistle",
                      "cannon",
                      "duck call",
                      "gun shot",
                      "klaxon horn",
                      "lions roar",
                      "lotus flute",
                      "megaphone",
                      "police whistle",
                      "siren",
                      "slide whistle",
                      "thunder sheet",
                      "wind machine",
                      "wind whistle"])
    func writeEffect_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<effect>\#(value)</effect>"#,
                                    MXLParser.parseEffect) { $0.writeEffect($1) }
    }

    @Test
    func writeEffect_roundTrips() throws {
        let original = try MXLParser.parseEffect(node(#"<effect smufl="pictThundersheet">thunder sheet</effect>"#))
        let written = writtenNode { $0.writeEffect(original) }

        #expect(try MXLParser.parseEffect(written) == original)
    }

    @Test(arguments: ["glass harmonica", "glass harp", "wind chimes"])
    func writeGlass_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<glass>\#(value)</glass>"#,
                                    MXLParser.parseGlass) { $0.writeGlass($1) }
    }

    @Test
    func writeGlass_keepsSmufl() throws {
        try expectFaithfulRoundTrip(#"<glass smufl="pictGeneric">glass harmonica</glass>"#,
                                    MXLParser.parseGlass) { $0.writeGlass($1) }
    }

    @Test
    func writeGlass_roundTrips() throws {
        let original = try MXLParser.parseGlass(node(#"<glass>wind chimes</glass>"#))
        let written = writtenNode { $0.writeGlass(original) }

        #expect(try MXLParser.parseGlass(written) == original)
    }

    @Test(arguments: ["bass drum",
                      "bass drum on side",
                      "bongos",
                      "Chinese tomtom",
                      "conga drum",
                      "cuica",
                      "goblet drum",
                      "Indo-American tomtom",
                      "Japanese tomtom",
                      "military drum",
                      "snare drum",
                      "snare drum snares off",
                      "tabla",
                      "tambourine",
                      "tenor drum",
                      "timbales",
                      "tomtom"])
    func writeMembrane_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<membrane>\#(value)</membrane>"#,
                                    MXLParser.parseMembrane) { $0.writeMembrane($1) }
    }

    @Test
    func writeMembrane_keepsSmufl() throws {
        try expectFaithfulRoundTrip(#"<membrane smufl="pictGeneric">bass drum</membrane>"#,
                                    MXLParser.parseMembrane) { $0.writeMembrane($1) }
    }

    @Test
    func writeMembrane_roundTrips() throws {
        let original = try MXLParser.parseMembrane(node(#"<membrane>snare drum snares off</membrane>"#))
        let written = writtenNode { $0.writeMembrane(original) }

        #expect(try MXLParser.parseMembrane(written) == original)
    }

    @Test(arguments: ["agogo",
                      "almglocken",
                      "bell",
                      "bell plate",
                      "bell tree",
                      "brake drum",
                      "cencerro",
                      "chain rattle",
                      "Chinese cymbal",
                      "cowbell",
                      "crash cymbals",
                      "crotale",
                      "cymbal tongs",
                      "domed gong",
                      "finger cymbals",
                      "flexatone",
                      "gong",
                      "handbell",
                      "hi-hat",
                      "high-hat cymbals",
                      "jaw harp",
                      "jingle bells",
                      "musical saw",
                      "shell bells",
                      "sistrum",
                      "sizzle cymbal",
                      "sleigh bells",
                      "suspended cymbal",
                      "tam tam",
                      "tam tam with beater",
                      "triangle",
                      "Vietnamese hat"])
    func writeMetal_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<metal>\#(value)</metal>"#,
                                    MXLParser.parseMetal) { $0.writeMetal($1) }
    }

    @Test
    func writeMetal_keepsSmufl() throws {
        try expectFaithfulRoundTrip(#"<metal smufl="pictGeneric">agogo</metal>"#,
                                    MXLParser.parseMetal) { $0.writeMetal($1) }
    }

    @Test
    func writeMetal_roundTrips() throws {
        let original = try MXLParser.parseMetal(node(#"<metal>high-hat cymbals</metal>"#))
        let written = writtenNode { $0.writeMetal(original) }

        #expect(try MXLParser.parseMetal(written) == original)
    }
}
