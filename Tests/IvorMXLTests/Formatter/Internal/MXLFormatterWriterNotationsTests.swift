// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterNotationsTests {
}

// MARK: -

extension MXLFormatterWriterNotationsTests {
    @Test
    func format_roundTripsArticulationsAndSpanners() throws {
        let otherArticulation = MXLOtherPlacementText(value: "art", printStyle: MXLPrintStyle(), placement: .above)
        let articulationItems: [MXLArticulations.Item] = [.accent(position: MXLPosition(), font: MXLFont(), color: nil, placement: .above),
                                                          .staccato(position: MXLPosition(), font: MXLFont(), color: "#112233", placement: .below),
                                                          .doit(MXLEmptyLine(kind: .dashed, length: .medium, printStyle: MXLPrintStyle())),
                                                          .otherArticulation(otherArticulation),
                                                          .strongAccent(MXLStrongAccent(kind: .up)),
                                                          .breathMark(MXLBreathMark(value: .comma)),
                                                          .caesura(MXLCaesura(value: .normal))]
        let articulations = MXLArticulations(items: articulationItems)
        let actual = MXLTuplet.Portion(number: MXLTuplet.Portion.Number(value: 3),
                                       kind: MXLTuplet.Portion.Kind(value: .eighth),
                                       dot: [MXLTuplet.Portion.Dot()])
        let normal = MXLTuplet.Portion(number: MXLTuplet.Portion.Number(value: 2),
                                       kind: MXLTuplet.Portion.Kind(value: .eighth))
        let tuplet = MXLTuplet(actual: actual,
                               normal: normal,
                               kind: .start,
                               hasBracket: true,
                               showNumber: .both,
                               lineShape: .curved)
        let bendSound = MXLBendSound(accelerates: true,
                                     beats: 3)
        let items: [MXLNotations.Item] = [.articulations(articulations),
                                          .tied(MXLTied(kind: .start, orientation: .over)),
                                          .slur(MXLSlur(kind: .start, lineKind: .dotted, placement: .above)),
                                          .glissando(MXLGlissando(value: "gliss", kind: .start, lineKind: .wavy)),
                                          .slide(MXLSlide(value: "", kind: .start, bendSound: bendSound)),
                                          .tuplet(tuplet),
                                          .fermata(MXLFermata(value: .normal, kind: .inverted)),
                                          .arpeggiate(MXLArpeggiate(direction: .up, isUnbroken: true)),
                                          .nonArpeggiate(MXLNonArpeggiate(kind: .bottom)),
                                          .accidentalMark(MXLAccidentalMark(value: .sharp, placement: .above)),
                                          .otherNotation(MXLOtherNotation(value: "on", kind: .single))]

        try expectRoundTrip(items: items)
    }

    @Test
    func format_roundTripsOrnaments() throws {
        let trillSound = MXLTrillSound(startNote: .main,
                                       trillStep: .whole,
                                       twoNoteTurn: .half,
                                       accelerates: true,
                                       beats: 4,
                                       secondBeat: 50,
                                       lastBeat: 75)
        let mordent = MXLMordent(placement: .above,
                                 isLong: true,
                                 approach: .above,
                                 departure: .below)
        let tremoloMarks: MXLTremoloMarks = 3
        let tremolo = MXLTremolo(value: tremoloMarks,
                                 kind: .single)
        let wavyLine = MXLOrnaments.Content.wavyLine(MXLWavyLine(kind: .start, trillSound: trillSound))
        let schleifer = MXLOrnaments.Content.schleifer(position: MXLPosition(), font: MXLFont(), color: nil, placement: .below)
        let otherOrnament = MXLOrnaments.Content.otherOrnament(MXLOtherPlacementText(value: "orn", printStyle: MXLPrintStyle()))
        let items: [MXLNotations.Item] = [.ornaments(MXLOrnaments(entries: [.init(content: .mordent(mordent),
                                                                                  accidentalMarks: [MXLAccidentalMark(value: .flat)])])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .invertedMordent(MXLMordent(isLong: false)))])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .tremolo(tremolo))])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .trillMark(MXLEmptyTrillSound(placement: .above)),
                                                                                  accidentalMarks: [MXLAccidentalMark(value: .sharp)]),
                                                                            .init(content: wavyLine)])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .turn(MXLHorizontalTurn(isSlashed: true)))])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .delayedTurn(MXLHorizontalTurn()))])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: .haydn(MXLEmptyTrillSound()))])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: schleifer)])),
                                          .ornaments(MXLOrnaments(entries: [.init(content: otherOrnament)])),
                                          .ornaments(MXLOrnaments())]

        try expectRoundTrip(items: items)
    }

    @Test
    func format_roundTripsTechnical() throws {
        let release = MXLRelease(offset: 2)
        let bend = MXLBend(alter: 1,
                           content: .release(release),
                           withBar: MXLPlacementText(value: "bar", printStyle: MXLPrintStyle()),
                           shape: .angled,
                           sound: MXLBendSound(accelerates: true))
        let hole = MXLHole(kind: "circle",
                           closed: MXLHole.Closed(value: .half, location: .top),
                           shape: "circle")
        let items: [MXLTechnical.Item] = [.arrow(MXLArrow(content: .arrowDirection(.up, style: .single, hasArrowhead: true))),
                                          .arrow(MXLArrow(content: .circularArrow(.clockwise))),
                                          .bend(bend),
                                          .brassBend(position: MXLPosition(), font: MXLFont(), color: nil, placement: .above),
                                          .doubleTongue(position: MXLPosition(), font: MXLFont(), color: nil, placement: nil),
                                          .fingering(MXLFingering(value: "1", isSubstitute: true, isAlternate: false)),
                                          .fret(MXLFret(value: 5)),
                                          .halfMuted(position: MXLPosition(), font: MXLFont(), color: nil, placement: .above, smufl: nil),
                                          .hammerOn(MXLHammerOnPullOff(value: "H", kind: .start)),
                                          .handbell(MXLHandbell(value: .echo)),
                                          .harmonMute(MXLHarmonMute(harmonClosed: MXLHarmonClosed(value: .yes, location: .top))),
                                          .harmonic(MXLHarmonic(content: .natural, content2: .soundingPitch, printsObject: true)),
                                          .heel(MXLHeelToe(isSubstitute: true)),
                                          .hole(hole),
                                          .open(position: MXLPosition(), font: MXLFont(), color: nil, placement: nil, smufl: nil),
                                          .otherTechnical(MXLOtherPlacementText(value: "tech", printStyle: MXLPrintStyle())),
                                          .pluck(MXLPlacementText(value: "p", printStyle: MXLPrintStyle())),
                                          .pullOff(MXLHammerOnPullOff(value: "P", kind: .stop)),
                                          .string(MXLString(value: 3)),
                                          .tap(MXLTap(value: "T", hand: .left)),
                                          .toe(MXLHeelToe()),
                                          .upBow(position: MXLPosition(), font: MXLFont(), color: nil, placement: .above)]

        try expectRoundTrip(items: [.technical(MXLTechnical(items: items))])
    }

    @Test
    func writeAccidentalMark_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <accidental-mark id="a1" parentheses="yes" bracket="no" size="cue" default-x="10" default-y="20" relative-x="-5"
            relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080"
            placement="above" smufl="accidentalSharp">sharp</accidental-mark>
            """#,
                                    MXLParser.parseAccidentalMark) { $0.writeAccidentalMark($1) }
    }

    @Test
    func writeArpeggiate_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <arpeggiate id="a1" number="2" direction="down" unbroken="yes" default-x="10" default-y="20" relative-x="-5"
            relative-y="2.5" placement="above" color="#800080"/>
            """#,
                                    MXLParser.parseArpeggiate) { $0.writeArpeggiate($1) }
    }

    @Test
    func writeArticulations_keepsID() throws {
        try expectFaithfulRoundTrip(#"<articulations id="a1"><staccato/></articulations>"#,
                                    MXLParser.parseArticulations) { $0.writeArticulations($1) }
    }

    @Test(arguments: ["doit", "falloff", "plop", "scoop"])
    func writeArticulationsItem_keepsEveryLine(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<\#(value) line-shape="curved" placement="above"/>"#,
                                    MXLParser.parseArticulationsItem) { $0.writeArticulationsItem($1) }
    }

    @Test(arguments: ["accent",
                      "detached-legato",
                      "soft-accent",
                      "spiccato",
                      "staccatissimo",
                      "staccato",
                      "stress",
                      "tenuto",
                      "unstress"])
    func writeArticulationsItem_keepsEveryPlacementMark(_ value: String) throws {
        try expectFaithfulRoundTrip(##"<\##(value) default-x="10" color="#800080" placement="above"/>"##,
                                    MXLParser.parseArticulationsItem) { $0.writeArticulationsItem($1) }
    }

    @Test(arguments: ["", "comma", "salzedo", "tick", "upbow"])
    func writeBreathMark_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<breath-mark placement="above">\#(value)</breath-mark>"#,
                                    MXLParser.parseBreathMark) { $0.writeBreathMark($1) }
    }

    @Test(arguments: ["", "curved", "normal", "short", "single", "thick"])
    func writeCaesura_keepsEveryValue(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<caesura placement="above">\#(value)</caesura>"#,
                                    MXLParser.parseCaesura) { $0.writeCaesura($1) }
    }

    @Test(arguments: ["",
                      "angled",
                      "curlew",
                      "double-angled",
                      "double-dot",
                      "double-square",
                      "half-curve",
                      "normal",
                      "square"])
    func writeFermata_keepsEveryShape(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<fermata id="f1">\#(value)</fermata>"#,
                                    MXLParser.parseFermata) { $0.writeFermata($1) }
    }

    @Test
    func writeGlissando_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <glissando id="g1" type="start" number="2" line-type="dashed" dash-length="3" space-length="4" default-x="10"
            default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12"
            font-weight="bold" color="#800080">gliss.</glissando>
            """#,
                                    MXLParser.parseGlissando) { $0.writeGlissando($1) }
    }

    @Test
    func writeNonArpeggiate_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <non-arpeggiate id="n1" type="top" number="2" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            placement="above" color="#800080"/>
            """#,
                                    MXLParser.parseNonArpeggiate) { $0.writeNonArpeggiate($1) }
    }

    @Test
    func writeNotations_keepsEditorial() {
        withKnownIssue("footnote and level are not written yet") {
            try expectFaithfulRoundTrip(#"<notations><footnote>See preface</footnote><level reference="yes">editorial</level><fermata/></notations>"#,
                                        MXLParser.parseNotations) { $0.writeNotations($1) }
        }
    }

    @Test
    func writeNotations_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"<notations id="n1" print-object="no"><fermata>normal</fermata></notations>"#,
                                    MXLParser.parseNotations) { $0.writeNotations($1) }
    }

    @Test
    func writeOtherNotation_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <other-notation id="o1" type="single" number="2" print-object="no" default-x="10" default-y="20" relative-x="-5"
            relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12" font-weight="bold" color="#800080"
            placement="above" smufl="codaSquare">a</other-notation>
            """#,
                                    MXLParser.parseOtherNotation) { $0.writeOtherNotation($1) }
    }

    @Test
    func writeSlide_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <slide id="s1" type="start" number="2" line-type="dashed" dash-length="3" space-length="4" default-x="10"
            default-y="20" relative-x="-5" relative-y="2.5" font-family="Garamond" font-style="italic" font-size="12"
            font-weight="bold" color="#800080" accelerate="yes" beats="4" first-beat="20" last-beat="80">slide</slide>
            """#,
                                    MXLParser.parseSlide) { $0.writeSlide($1) }
    }

    @Test
    func writeSlur_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <slur id="s1" type="continue" number="2" line-type="dashed" dash-length="3" space-length="4" default-x="10"
            default-y="20" relative-x="-5" relative-y="2.5" placement="above" orientation="over" bezier-x="1" bezier-y="2"
            bezier-x2="3" bezier-y2="4" bezier-offset="5" bezier-offset2="6" color="#800080"/>
            """#,
                                    MXLParser.parseSlur) { $0.writeSlur($1) }
    }

    @Test
    func writeTied_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <tied id="t1" type="continue" number="2" line-type="dashed" dash-length="3" space-length="4" default-x="10"
            default-y="20" relative-x="-5" relative-y="2.5" placement="above" orientation="under" bezier-x="1" bezier-y="2"
            bezier-x2="3" bezier-y2="4" bezier-offset="5" bezier-offset2="6" color="#800080"/>
            """#,
                                    MXLParser.parseTied) { $0.writeTied($1) }
    }

    @Test(arguments: ["continue", "let-ring", "start", "stop"])
    func writeTied_keepsEveryType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<tied type="\#(value)"/>"#,
                                    MXLParser.parseTied) { $0.writeTied($1) }
    }

    @Test
    func writeTuplet_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <tuplet id="t1" type="start" number="2" bracket="yes" show-number="both" show-type="actual" line-shape="curved"
            default-x="10" default-y="20" relative-x="-5" relative-y="2.5" placement="above"><tuplet-actual>
            <tuplet-number>3</tuplet-number><tuplet-type>eighth</tuplet-type><tuplet-dot/></tuplet-actual></tuplet>
            """#,
                                    MXLParser.parseTuplet) { $0.writeTuplet($1) }
    }

    @Test(arguments: ["actual", "both", "none"])
    func writeTuplet_keepsEveryShowType(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<tuplet type="start" show-type="\#(value)"/>"#,
                                    MXLParser.parseTuplet) { $0.writeTuplet($1) }
    }
}
