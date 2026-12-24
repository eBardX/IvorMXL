// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLFormatterWriterTechnicalTests {
}

// MARK: -

extension MXLFormatterWriterTechnicalTests {
    @Test(arguments: ["anticlockwise", "clockwise"])
    func writeArrow_keepsEveryCircularArrow(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<arrow><circular-arrow>\#(value)</circular-arrow></arrow>"#,
                                    MXLParser.parseArrow) { $0.writeArrow($1) }
    }

    @Test(arguments: ["down",
                      "left",
                      "left right",
                      "northeast",
                      "northeast southwest",
                      "northwest",
                      "northwest southeast",
                      "other",
                      "right",
                      "southeast",
                      "southwest",
                      "up",
                      "up down"])
    func writeArrow_keepsEveryDirection(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<arrow><arrow-direction>\#(value)</arrow-direction></arrow>"#,
                                    MXLParser.parseArrow) { $0.writeArrow($1) }
    }

    @Test(arguments: ["combined", "double", "filled", "hollow", "other", "paired", "single"])
    func writeArrow_keepsEveryStyle(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<arrow><arrow-direction>up</arrow-direction><arrow-style>\#(value)</arrow-style></arrow>"#,
                                    MXLParser.parseArrow) { $0.writeArrow($1) }
    }

    @Test
    func writeArrow_roundTrips() throws {
        let original = try MXLParser.parseArrow(node(#"""
            <arrow placement="above" smufl="arrowBlackUp"><arrow-direction>northwest</arrow-direction></arrow>
            """#))
        let written = writtenNode { $0.writeArrow(original) }

        #expect(try MXLParser.parseArrow(written) == original)
    }

    @Test(arguments: [#"<bend><bend-alter>2</bend-alter><pre-bend/></bend>"#,
                      #"<bend shape="curved"><bend-alter>-2</bend-alter><release offset="4"/><with-bar>scoop</with-bar></bend>"#,
                      #"<bend first-beat="20" last-beat="80"><bend-alter>1</bend-alter></bend>"#])
    func writeBend_keepsEveryContent(_ xml: String) throws {
        try expectFaithfulRoundTrip(xml,
                                    MXLParser.parseBend) { $0.writeBend($1) }
    }

    @Test
    func writeBend_roundTrips() throws {
        let original = try MXLParser.parseBend(node(#"""
            <bend shape="curved" accelerate="yes"><bend-alter>0.5</bend-alter><release offset="1"/>
            <with-bar placement="below">dip</with-bar></bend>
            """#))
        let written = writtenNode { $0.writeBend(original) }

        #expect(try MXLParser.parseBend(written) == original)
    }

    @Test
    func writeFingering_roundTrips() throws {
        let original = try MXLParser.parseFingering(node(#"<fingering placement="below">1</fingering>"#))
        let written = writtenNode { $0.writeFingering(original) }

        #expect(try MXLParser.parseFingering(written) == original)
    }

    @Test
    func writeFret_roundTrips() throws {
        let original = try MXLParser.parseFret(node(#"<fret font-size="8">12</fret>"#))
        let written = writtenNode { $0.writeFret(original) }

        #expect(try MXLParser.parseFret(written) == original)
    }

    @Test
    func writeHammerOnPullOff_roundTrips() throws {
        let original = try MXLParser.parseHammerOnPullOff(node(#"<pull-off type="stop" number="2" placement="above">P</pull-off>"#))
        let written = writtenNode { $0.writeHammerOnPullOff(.pullOff, original) }

        #expect(try MXLParser.parseHammerOnPullOff(written) == original)
    }

    @Test(arguments: ["belltree",
                      "damp",
                      "echo",
                      "gyro",
                      "hand martellato",
                      "mallet lift",
                      "mallet table",
                      "martellato",
                      "martellato lift",
                      "muted martellato",
                      "pluck lift",
                      "swing"])
    func writeHandbell_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<handbell>\#(value)</handbell>"#,
                                    MXLParser.parseHandbell) { $0.writeHandbell($1) }
    }

    @Test
    func writeHandbell_roundTrips() throws {
        let original = try MXLParser.parseHandbell(node(#"<handbell placement="above">martellato</handbell>"#))
        let written = writtenNode { $0.writeHandbell(original) }

        #expect(try MXLParser.parseHandbell(written) == original)
    }

    @Test(arguments: ["bottom", "left", "right", "top"])
    func writeHarmonClosed_keepsEveryLocation(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<harmon-closed location="\#(value)">half</harmon-closed>"#,
                                    MXLParser.parseHarmonClosed) { $0.writeHarmonClosed($1) }
    }

    @Test(arguments: ["half", "no", "yes"])
    func writeHarmonClosed_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<harmon-closed>\#(value)</harmon-closed>"#,
                                    MXLParser.parseHarmonClosed) { $0.writeHarmonClosed($1) }
    }

    @Test(arguments: [#"<harmonic/>"#,
                      #"""
                      <harmonic print-object="no" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond"
                      font-style="italic" font-size="12" font-weight="bold" color="#800080" placement="above"><natural/><base-pitch/>
                      </harmonic>
                      """#,
                      #"<harmonic><artificial/><touching-pitch/></harmonic>"#,
                      #"<harmonic><artificial/><sounding-pitch/></harmonic>"#])
    func writeHarmonic_keepsEveryContent(_ xml: String) throws {
        try expectFaithfulRoundTrip(xml,
                                    MXLParser.parseHarmonic) { $0.writeHarmonic($1) }
    }

    @Test
    func writeHarmonic_roundTrips() throws {
        let original = try MXLParser.parseHarmonic(node(#"<harmonic print-object="no"><natural/><sounding-pitch/></harmonic>"#))
        let written = writtenNode { $0.writeHarmonic(original) }

        #expect(try MXLParser.parseHarmonic(written) == original)
    }

    @Test
    func writeHarmonMute_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <harmon-mute default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic"
            font-size="12" font-weight="bold" color="#800080" placement="above"><harmon-closed>half</harmon-closed></harmon-mute>
            """#,
                                    MXLParser.parseHarmonMute) { $0.writeHarmonMute($1) }
    }

    @Test
    func writeHarmonMute_roundTrips() throws {
        let original = try MXLParser.parseHarmonMute(node(#"<harmon-mute><harmon-closed location="left">half</harmon-closed></harmon-mute>"#))
        let written = writtenNode { $0.writeHarmonMute(original) }

        #expect(try MXLParser.parseHarmonMute(written) == original)
    }

    @Test
    func writeHeelToe_roundTrips() throws {
        let original = try MXLParser.parseHeelToe(node(#"<toe substitution="yes" placement="below"/>"#))
        let written = writtenNode { $0.writeHeelToe(.toe, original) }

        #expect(try MXLParser.parseHeelToe(written) == original)
    }

    @Test
    func writeHole_roundTrips() throws {
        let original = try MXLParser.parseHole(node(#"<hole placement="above"><hole-closed>yes</hole-closed></hole>"#))
        let written = writtenNode { $0.writeHole(original) }

        #expect(try MXLParser.parseHole(written) == original)
    }

    @Test(arguments: ["bottom", "left", "right", "top"])
    func writeHoleClosed_keepsEveryLocation(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<hole-closed location="\#(value)">half</hole-closed>"#,
                                    MXLParser.parseHoleClosed) { $0.writeHoleClosed($1) }
    }

    @Test(arguments: ["half", "no", "yes"])
    func writeHoleClosed_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<hole-closed>\#(value)</hole-closed>"#,
                                    MXLParser.parseHoleClosed) { $0.writeHoleClosed($1) }
    }
}
