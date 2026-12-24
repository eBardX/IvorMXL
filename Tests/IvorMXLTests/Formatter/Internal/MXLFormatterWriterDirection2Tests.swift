// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiXML

struct MXLFormatterWriterDirection2Tests {
}

// MARK: -

extension MXLFormatterWriterDirection2Tests {
    @Test
    func writeAccord_roundTrips() throws {
        let original = try MXLParser.parseAccord(node(#"<accord string="1"><tuning-step>E</tuning-step><tuning-octave>4</tuning-octave></accord>"#))
        let written = writtenNode { $0.writeAccord(original) }

        #expect(try MXLParser.parseAccord(written) == original)
    }

    @Test
    func writeAccord_writesStringAsAttribute() throws {
        let accord = try MXLAccord(tuning: MXLTuning(step: .e,
                                                     octave: #require(MXLOctave(uintValue: 4))),
                                   string: MXLStringNumber(uintValue: 1))
        let written = writtenNode { $0.writeAccord(accord) }

        // MusicXML declares `string` as an attribute of `<accord>`, but the
        // writer emits it as a child element.
        withKnownIssue("accord string is written as a child element, not an attribute") {
            #expect(written.attributes?[.string] == "1")
        }
    }

    @Test(arguments: ["f",
                      "ff",
                      "fff",
                      "ffff",
                      "fffff",
                      "ffffff",
                      "fp",
                      "fz",
                      "mf",
                      "mp",
                      "n",
                      "p",
                      "pf",
                      "pp",
                      "ppp",
                      "pppp",
                      "ppppp",
                      "pppppp",
                      "rf",
                      "rfz",
                      "sf",
                      "sffz",
                      "sfp",
                      "sfpp",
                      "sfz",
                      "sfzp"])
    func writeDynamicsItem_keepsEveryMark(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<\#(value)/>"#,
                                    MXLParser.parseDynamicsItem) { $0.writeDynamicsItem($1) }
    }

    @Test
    func writeDynamicsItem_otherDynamicsRoundTrips() throws {
        let original = try MXLParser.parseDynamicsItem(node(#"<other-dynamics smufl="dynamicSforzato">sfffz</other-dynamics>"#))
        let written = writtenNode { $0.writeDynamicsItem(original) }

        #expect(try MXLParser.parseDynamicsItem(written) == original)
    }

    @Test
    func writeDynamicsItem_roundTrips() throws {
        let original = try MXLParser.parseDynamicsItem(node(#"<sffz/>"#))
        let written = writtenNode { $0.writeDynamicsItem(original) }

        #expect(try MXLParser.parseDynamicsItem(written) == original)
    }

    @Test
    func writeHarpPedals_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <harp-pedals id="h1" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond"
            font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right" valign="bottom"><pedal-tuning>
            <pedal-step>D</pedal-step><pedal-alter>-1</pedal-alter></pedal-tuning></harp-pedals>
            """#,
                                    MXLParser.parseHarpPedals) { $0.writeHarpPedals($1) }
    }

    @Test
    func writeHarpPedals_roundTrips() throws {
        let original = try MXLParser.parseHarpPedals(node(#"""
            <harp-pedals id="h1" halign="center"><pedal-tuning><pedal-step>D</pedal-step><pedal-alter>0</pedal-alter>
            </pedal-tuning><pedal-tuning><pedal-step>C</pedal-step><pedal-alter>-1</pedal-alter></pedal-tuning>
            </harp-pedals>
            """#))
        let written = writtenNode { $0.writeHarpPedals(original) }

        #expect(try MXLParser.parseHarpPedals(written) == original)
    }

    @Test
    func writeOctaveShift_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <octave-shift id="o1" type="down" number="2" size="15" dash-length="3" space-length="4" default-x="10" default-y="20"
            relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold"
            color="#800080"/>
            """#,
                                    MXLParser.parseOctaveShift) { $0.writeOctaveShift($1) }
    }

    @Test(arguments: ["continue", "down", "stop", "up"])
    func writeOctaveShift_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<octave-shift type="\#(value)"/>"#,
                                    MXLParser.parseOctaveShift) { $0.writeOctaveShift($1) }
    }

    @Test
    func writeOctaveShift_roundTrips() throws {
        let original = try MXLParser.parseOctaveShift(node(#"<octave-shift type="up" number="1" size="8" dash-length="3" space-length="2"/>"#))
        let written = writtenNode { $0.writeOctaveShift(original) }

        #expect(try MXLParser.parseOctaveShift(written) == original)
    }

    @Test
    func writeOtherDirection_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <other-direction id="o1" print-object="no" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right"
            valign="bottom" smufl="codaSquare">a</other-direction>
            """#,
                                    MXLParser.parseOtherDirection) { $0.writeOtherDirection($1) }
    }

    @Test
    func writeOtherDirection_roundTrips() throws {
        let original = try MXLParser.parseOtherDirection(node(#"<other-direction print-object="no" smufl="pictGlsp">glock</other-direction>"#))
        let written = writtenNode { $0.writeOtherDirection(original) }

        #expect(try MXLParser.parseOtherDirection(written) == original)
    }

    @Test
    func writePedal_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <pedal id="p1" type="start" number="2" line="no" sign="yes" abbreviated="yes" default-x="10" default-y="20"
            relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold"
            color="#800080" halign="right" valign="bottom"/>
            """#,
                                    MXLParser.parsePedal) { $0.writePedal($1) }
    }

    @Test(arguments: ["change", "continue", "discontinue", "resume", "sostenuto", "start", "stop"])
    func writePedal_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<pedal type="\#(value)"/>"#,
                                    MXLParser.parsePedal) { $0.writePedal($1) }
    }

    @Test
    func writePedal_roundTrips() throws {
        let original = try MXLParser.parsePedal(node(#"<pedal type="change" number="1" line="yes" sign="no" abbreviated="yes"/>"#))
        let written = writtenNode { $0.writePedal(original) }

        #expect(try MXLParser.parsePedal(written) == original)
    }

    @Test
    func writePedalTuning_roundTrips() throws {
        let original = try MXLParser.parsePedalTuning(node(#"<pedal-tuning><pedal-step>B</pedal-step><pedal-alter>1</pedal-alter></pedal-tuning>"#))
        let written = writtenNode { $0.writePedalTuning(original) }

        #expect(try MXLParser.parsePedalTuning(written) == original)
    }

    @Test
    func writePedalTuning_writesAWholeAlterWithoutAFraction() {
        let written = writtenNode { $0.writePedalTuning(MXLPedalTuning(pedalStep: .d, pedalAlter: -1)) }

        #expect(written.firstChildElement(.pedalAlter)?.value == "-1")
    }

    @Test
    func writePrincipalVoice_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <principal-voice id="p1" type="start" symbol="plain" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right"
            valign="bottom">a</principal-voice>
            """#,
                                    MXLParser.parsePrincipalVoice) { $0.writePrincipalVoice($1) }
    }

    @Test(arguments: ["Hauptstimme", "Nebenstimme", "none", "plain"])
    func writePrincipalVoice_keepsEverySymbol(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<principal-voice type="start" symbol="\#(value)">a</principal-voice>"#,
                                    MXLParser.parsePrincipalVoice) { $0.writePrincipalVoice($1) }
    }

    @Test
    func writePrincipalVoice_roundTrips() throws {
        let original = try MXLParser.parsePrincipalVoice(node(#"<principal-voice type="start" symbol="Hauptstimme">H</principal-voice>"#))
        let written = writtenNode { $0.writePrincipalVoice(original) }

        #expect(try MXLParser.parsePrincipalVoice(written) == original)
    }

    @Test
    func writeScordatura_roundTrips() throws {
        let original = try MXLParser.parseScordatura(node(#"""
            <scordatura id="sc"><accord string="1"><tuning-step>E</tuning-step><tuning-octave>4</tuning-octave></accord>
            </scordatura>
            """#))
        let written = writtenNode { $0.writeScordatura(original) }

        #expect(try MXLParser.parseScordatura(written) == original)
    }

    @Test
    func writeSegno_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <segno id="s1" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond"
            font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right" valign="bottom"
            smufl="segnoSerpent1"/>
            """#,
                                    MXLParser.parseSegno) { $0.writeSegno($1) }
    }

    @Test
    func writeSegno_roundTrips() throws {
        let original = try MXLParser.parseSegno(node(#"<segno smufl="segnoSerpent1" halign="left"/>"#))
        let written = writtenNode { $0.writeSegno(original) }

        #expect(try MXLParser.parseSegno(written) == original)
    }

    @Test
    func writeStaffDivide_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <staff-divide id="s1" type="down" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right"
            valign="bottom"/>
            """#,
                                    MXLParser.parseStaffDivide) { $0.writeStaffDivide($1) }
    }

    @Test(arguments: ["down", "up", "up-down"])
    func writeStaffDivide_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<staff-divide type="\#(value)"/>"#,
                                    MXLParser.parseStaffDivide) { $0.writeStaffDivide($1) }
    }

    @Test
    func writeStaffDivide_roundTrips() throws {
        let original = try MXLParser.parseStaffDivide(node(#"<staff-divide type="up-down"/>"#))
        let written = writtenNode { $0.writeStaffDivide(original) }

        #expect(try MXLParser.parseStaffDivide(written) == original)
    }

    @Test
    func writeWedge_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <wedge id="w1" type="crescendo" number="2" spread="15" niente="yes" line-type="dashed" dash-length="3"
            space-length="4" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" color="#800080"/>
            """#,
                                    MXLParser.parseWedge) { $0.writeWedge($1) }
    }

    @Test(arguments: ["continue", "crescendo", "diminuendo", "stop"])
    func writeWedge_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<wedge type="\#(value)"/>"#,
                                    MXLParser.parseWedge) { $0.writeWedge($1) }
    }

    @Test
    func writeWedge_roundTrips() throws {
        let original = try MXLParser.parseWedge(node(#"<wedge type="crescendo" number="1" spread="0" niente="yes" line-type="dotted"/>"#))
        let written = writtenNode { $0.writeWedge(original) }

        #expect(try MXLParser.parseWedge(written) == original)
    }
}
