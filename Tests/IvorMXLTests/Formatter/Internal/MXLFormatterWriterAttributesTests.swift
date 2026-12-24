// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterAttributesTests {
}

// MARK: -

extension MXLFormatterWriterAttributesTests {
    @Test
    func format_roundTripsForPartContentAndMeasureStyleSlash() throws {
        let forPart = try MXLForPart(id: "P1",
                                     clef: MXLClef.Content(sign: .f,
                                                           line: 4),
                                     transpose: MXLTranspose.Content(chromatic: 0),
                                     number: staffNumber(1))
        let slash = MXLSlash(content: MXLSlashContent(group: MXLSlashContent.Group(slashKind: .eighth,
                                                                                   slashDot: 1),
                                                      exceptVoice: ["1", "2"]),
                             kind: .start,
                             usesDots: true,
                             usesStems: false)
        let attributes = MXLAttributes(content: .forPart([forPart]),
                                       measureStyle: [MXLMeasureStyle(content: .slash(slash))])
        let document = document(items: [.attributes(attributes)])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test
    func format_roundTripsNonTraditionalKey() throws {
        let key = try MXLKey(content: .nonTraditionalKey([MXLNonTraditionalKey(step: .b,
                                                                               alter: -1),
                                                          MXLNonTraditionalKey(step: .g,
                                                                               alter: 0.5,
                                                                               accidental: MXLKeyAccidental(value: .sharp,
                                                                                                            smufl: "accidentalSharp")),
                                                          MXLNonTraditionalKey(step: .f,
                                                                               alter: 1)]),
                             number: staffNumber(1))
        let attributes = MXLAttributes(key: [key],
                                       content: .transpose([]))
        let document = document(items: [.attributes(attributes)])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test
    func format_roundTripsRichAttributes() throws {
        let key = try MXLKey(content: .traditionalKey(MXLTraditionalKey(cancel: MXLCancel(value: -1,
                                                                                          location: .left),
                                                                        fifths: 2,
                                                                        mode: "major")),
                             octave: [MXLKey.Octave(value: 4,
                                                    number: 1,
                                                    isCancelling: true)],
                             number: staffNumber(1))
        let time = MXLTime(content: .timeSignature([MXLTimeSignature(beats: "3", beatType: "4"),
                                                    MXLTimeSignature(beats: "2", beatType: "8")],
                                                   interchangeable: MXLInterchangeable(timeRelation: .parentheses,
                                                                                       timeSignature: [MXLTimeSignature(beats: "6", beatType: "8")],
                                                                                       symbol: .normal,
                                                                                       separator: .horizontal)),
                           symbol: .common,
                           separator: .vertical)
        let clef = try MXLClef(content: MXLClef.Content(sign: .g,
                                                        line: 2,
                                                        octaveChange: -1),
                               number: staffNumber(1),
                               size: .cue)
        let staffDetails = try MXLStaffDetails(staffKind: .regular,
                                               group: MXLStaffDetails.Group(staffLines: 5,
                                                                            lineDetail: [MXLLineDetail(line: 1,
                                                                                                       width: 2.5,
                                                                                                       lineKind: .solid,
                                                                                                       printsObject: true)]),
                                               staffTuning: [MXLStaffTuning(tuning: MXLTuning(step: .e,
                                                                                              alter: 0.5,
                                                                                              octave: 4),
                                                                            line: 1)],
                                               capo: 3,
                                               staffSize: MXLStaffSize(value: 80, scaling: 90),
                                               number: staffNumber(1),
                                               showFrets: .letters)
        let transpose = try MXLTranspose(content: MXLTranspose.Content(diatonic: -1,
                                                                       chromatic: -2,
                                                                       octaveChange: -1,
                                                                       double: MXLDouble(isAbove: true)),
                                         number: staffNumber(1))
        let measureStyle = try MXLMeasureStyle(content: .multipleRest(MXLMultipleRest(value: 4,
                                                                                      usesSymbols: true)),
                                               number: staffNumber(1))
        let attributes = MXLAttributes(divisions: 4,
                                       key: [key],
                                       time: [time],
                                       staves: 2,
                                       instruments: 1,
                                       clef: [clef],
                                       staffDetails: [staffDetails],
                                       content: .transpose([transpose]),
                                       directive: [MXLAttributes.Directive(value: "Andante",
                                                                           xmlLang: "en")],
                                       measureStyle: [measureStyle])
        let document = document(items: [.attributes(attributes)])

        let data = try MXLFormatter().format(document,
                                             compressed: false)
        let (reparsed, _) = try MXLParser().parse(data,
                                                  compressed: false)

        #expect(reparsed.content == document.content)
    }

    @Test
    func writeAttributes_keepsEditorial() {
        withKnownIssue("footnote and level are not written yet") {
            try expectFaithfulRoundTrip(#"""
                <attributes><footnote>See preface</footnote><level reference="yes">editorial</level><divisions>1</divisions>
                </attributes>
                """#,
                                        MXLParser.parseAttributes) { $0.writeAttributes($1) }
        }
    }

    @Test
    func writeAttributes_keepsPartSymbol() {
        withKnownIssue("part-symbol is not written yet") {
            try expectFaithfulRoundTrip(#"<attributes><part-symbol top-staff="1" bottom-staff="2">brace</part-symbol></attributes>"#,
                                        MXLParser.parseAttributes) { $0.writeAttributes($1) }
        }
    }

    @Test(arguments: ["before-barline", "left", "right"])
    func writeCancel_keepsEveryLocation(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<cancel location="\#(value)">2</cancel>"#,
                                    MXLParser.parseCancel) { $0.writeCancel($1) }
    }

    @Test
    func writeClef_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <clef id="c1" number="2" additional="yes" size="cue" after-barline="yes" default-x="10" default-y="20" relative-x="-5"
            relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080"
            print-object="no"><sign>G</sign><line>2</line><clef-octave-change>-1</clef-octave-change></clef>
            """#,
                                    MXLParser.parseClef) { $0.writeClef($1) }
    }

    @Test(arguments: ["C", "F", "G", "jianpu", "none", "percussion", "TAB"])
    func writeClef_keepsEverySign(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<clef><sign>\#(value)</sign></clef>"#,
                                    MXLParser.parseClef) { $0.writeClef($1) }
    }

    @Test(arguments: ["bracket", "equals", "hyphen", "parentheses", "slash", "space"])
    func writeInterchangeable_keepsEveryTimeRelation(_ value: String) throws {
        try expectFaithfulRoundTrip(#"""
            <interchangeable><time-relation>\#(value)</time-relation><beats>3</beats>
            <beat-type>4</beat-type></interchangeable>
            """#,
                                    MXLParser.parseInterchangeable) { $0.writeInterchangeable($1) }
    }

    @Test
    func writeKey_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <key id="k1" number="2" default-x="10" default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond"
            font-style="italic" font-size="12" font-weight="bold" color="#800080" print-object="no">
            <cancel location="right">2</cancel><fifths>-3</fifths><mode>minor</mode><key-octave number="1"
            cancel="yes">4</key-octave></key>
            """#,
                                    MXLParser.parseKey) { $0.writeKey($1) }
    }

    @Test(arguments: [#"""
                      <measure-style id="ms1" number="2" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold"
                      color="#800080"><beat-repeat type="start" slashes="2" use-dots="yes"><slash-type>eighth</slash-type><slash-dot/>
                      <except-voice>2</except-voice></beat-repeat></measure-style>
                      """#,
                      #"<measure-style><beat-repeat type="stop"/></measure-style>"#,
                      #"<measure-style><measure-repeat type="start" slashes="2">4</measure-repeat></measure-style>"#,
                      #"<measure-style><measure-repeat type="stop"/></measure-style>"#,
                      #"<measure-style><multiple-rest use-symbols="yes">8</multiple-rest></measure-style>"#,
                      #"<measure-style><slash type="stop"/></measure-style>"#])
    func writeMeasureStyle_keepsEveryContent(_ xml: String) throws {
        try expectFaithfulRoundTrip(xml,
                                    MXLParser.parseMeasureStyle) { $0.writeMeasureStyle($1) }
    }

    @Test(arguments: ["alternate", "cue", "editorial", "ossia", "regular"])
    func writeStaffDetails_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<staff-details><staff-type>\#(value)</staff-type></staff-details>"#,
                                    MXLParser.parseStaffDetails) { $0.writeStaffDetails($1) }
    }

    @Test
    func writeTime_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <time id="t1" number="2" symbol="cut" separator="none" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080" halign="right"
            valign="bottom" print-object="no"><beats>3</beats><beat-type>4</beat-type></time>
            """#,
                                    MXLParser.parseTime) { $0.writeTime($1) }
    }

    @Test(arguments: ["adjacent", "diagonal", "horizontal", "none", "vertical"])
    func writeTime_keepsEverySeparator(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<time separator="\#(value)"><beats>3</beats><beat-type>4</beat-type></time>"#,
                                    MXLParser.parseTime) { $0.writeTime($1) }
    }

    @Test(arguments: ["common", "cut", "dotted-note", "normal", "note", "single-number"])
    func writeTime_keepsEverySymbol(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<time symbol="\#(value)"><beats>3</beats><beat-type>4</beat-type></time>"#,
                                    MXLParser.parseTime) { $0.writeTime($1) }
    }
}
