// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

// Tests for the `MXLValidator` conformance checks — the `MXLValidator.Issue`
// catalogue and the fact that a well-formed score trips none of them.
struct MXLValidatorCheckerTests {
}

// MARK: -

extension MXLValidatorCheckerTests {
    @Test
    func validate_acceptsAbsentInstrumentSound() {
        let (validated, issues) = validate(instrumentSound: nil)

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    @Test
    func validate_acceptsDivisionsBeforeDuration() {
        let attributes = MXLAttributes(divisions: 1,
                                       content: .transpose([]))
        let note = MXLNote(content: .regularNote(fullNote: MXLFullNote(isChord: false,
                                                                       content: .pitch(MXLPitch(step: .c,
                                                                                                octave: 4))),
                                                 duration: 4,
                                                 tie: []))
        let (validated, issues) = validate(items: [.attributes(attributes), .note(note)])

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    @Test(arguments: [MXLStartStopDiscontinue.discontinue, .stop])
    func validate_acceptsNumberlessEndingStop(_ kind: MXLStartStopDiscontinue) {
        let start = MXLBarline(ending: MXLEnding(value: "1.",
                                                 number: [1],
                                                 kind: .start),
                               location: .left)
        let stop = MXLBarline(ending: MXLEnding(value: "",
                                                number: [],
                                                kind: kind),
                              location: .right)
        let (validated, issues) = validate(items: [.barline(start), .barline(stop)])

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    @Test
    func validate_acceptsPairedEnding() {
        let start = MXLBarline(ending: MXLEnding(value: "1.",
                                                 number: [1],
                                                 kind: .start),
                               location: .left)
        let stop = MXLBarline(ending: MXLEnding(value: "1.",
                                                number: [1],
                                                kind: .stop),
                              location: .right)
        let (validated, issues) = validate(items: [.barline(start), .barline(stop)])

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    @Test
    func validate_acceptsStandardInstrumentSound() {
        let (validated, issues) = validate(instrumentSound: "keyboard.piano")

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    // These synthetic fixtures contain constructs the schema-diff proposal listed
    // as candidate checks but which cannot be decided soundly from the AST, so a
    // conforming-looking score with them validates clean. See `MXLValidator.Issue`.
    @Test(arguments: ["measure-duration-mismatch.musicxml",
                      "repeat-endings.musicxml",
                      "unmatched-slur.musicxml"])
    func validate_leavesDeferredConstructsClean(_ name: String) throws {
        let (validated, issues) = try validate(name)

        #expect(issues.isEmpty)
        #expect(validated.isValidated)
    }

    @Test
    func validate_numberedEndingStop_closesMatchingStart() {
        let items: [MXLMusicItem] = [.barline(MXLBarline(ending: MXLEnding(value: "",
                                                                           number: [1],
                                                                           kind: .start))),
                                     .barline(MXLBarline(ending: MXLEnding(value: "",
                                                                           number: [2],
                                                                           kind: .start))),
                                     .barline(MXLBarline(ending: MXLEnding(value: "",
                                                                           number: [1],
                                                                           kind: .stop)))]
        let (_, issues) = validate(items: items)

        #expect(issues == [.unmatchedEndingStart(number: 2, part: "P1", measure: "1")])
    }

    @Test
    func validate_numberlessEndingStop_closesMostRecentStart() {
        let items = [(1, MXLStartStopDiscontinue.start), (2, .start), (0, .stop)].map { number, kind in
            MXLMusicItem.barline(MXLBarline(ending: MXLEnding(value: "",
                                                              number: number > 0 ? [number] : [],
                                                              kind: kind)))
        }
        let (_, issues) = validate(items: items)

        #expect(issues == [.unmatchedEndingStart(number: 1, part: "P1", measure: "1")])
    }

    @Test
    func validate_repeatedEndingStart_becomesMostRecent() {
        let items = [(1, MXLStartStopDiscontinue.start), (2, .start), (1, .start), (0, .stop)].map { number, kind in
            MXLMusicItem.barline(MXLBarline(ending: MXLEnding(value: "",
                                                              number: number > 0 ? [number] : [],
                                                              kind: kind)))
        }
        let (_, issues) = validate(items: items)

        #expect(issues == [.unmatchedEndingStart(number: 2, part: "P1", measure: "1")])
    }

    @Test
    func validate_reportsDanglingPartAndUnusedScorePart() throws {
        let (_, issues) = try validate("dangling-part-id.musicxml")

        #expect(issues.contains(.danglingPartID("P2")))
        #expect(issues.contains(.unusedScorePart("P1")))
    }

    @Test
    func validate_reportsDurationBeforeDivisions() {
        let note = MXLNote(content: .regularNote(fullNote: MXLFullNote(isChord: false,
                                                                       content: .pitch(MXLPitch(step: .c,
                                                                                                octave: 4))),
                                                 duration: 4,
                                                 tie: []))
        let (_, issues) = validate(items: [.note(note)])

        #expect(issues == [.durationBeforeDivisions(part: "P1", measure: "1")])
    }

    @Test
    func validate_reportsNumberlessEndingStopWithNoStart() {
        let barline = MXLBarline(ending: MXLEnding(value: "",
                                                   number: [],
                                                   kind: .stop),
                                 location: .right)
        let (_, issues) = validate(items: [.barline(barline)])

        #expect(issues == [.unmatchedEndingStop(number: 0, part: "P1", measure: "1")])
    }

    @Test
    func validate_reportsPartGroupStopWithNoStart() {
        let group = MXLPartGroup(stretchesTimeSignature: false,
                                 kind: .stop,
                                 number: "1")
        let scorePart = MXLScorePart(id: "P1",
                                     name: MXLPartName(value: "Music",
                                                       text: MXLPartName.Text()))
        let score = MXLScorePartwise(partList: MXLPartList(items: [.scorePart(scorePart),
                                                                   .partGroup(group)]),
                                     parts: [MXLScorePartwise.Part(id: "P1",
                                                                   measures: [])])
        let (_, issues) = validate(score)

        #expect(issues == [.unbalancedPartGroup(number: "1")])
    }

    @Test
    func validate_reportsUnbalancedPartGroup() {
        let group = MXLPartGroup(stretchesTimeSignature: false,
                                 kind: .start,
                                 number: "1")
        let scorePart = MXLScorePart(id: "P1",
                                     name: MXLPartName(value: "Music",
                                                       text: MXLPartName.Text()))
        let score = MXLScorePartwise(partList: MXLPartList(items: [.partGroup(group),
                                                                   .scorePart(scorePart)]),
                                     parts: [MXLScorePartwise.Part(id: "P1",
                                                                   measures: [])])
        let (_, issues) = validate(score)

        #expect(issues == [.unbalancedPartGroup(number: "1")])
    }

    @Test
    func validate_reportsUnknownInstrumentSound() {
        let (_, issues) = validate(instrumentSound: "keyboard.pianoforte")

        #expect(issues == [.unknownInstrumentSound("keyboard.pianoforte")])
    }

    @Test
    func validate_reportsUnmatchedEndingStartsOldestFirst() {
        let measures = [("9", 1), ("10", 2)].map { measure, number in
            MXLScorePartwise.Part.Measure(number: measure,
                                          items: [.barline(MXLBarline(ending: MXLEnding(value: "",
                                                                                        number: [number],
                                                                                        kind: .start)))])
        }
        let (_, issues) = validate(measures: measures)

        #expect(issues == [.unmatchedEndingStart(number: 1, part: "P1", measure: "9"),
                           .unmatchedEndingStart(number: 2, part: "P1", measure: "10")])
    }

    @Test
    func validate_reportsUnmatchedEndingStartStart() {
        let barline = MXLBarline(ending: MXLEnding(value: "1.",
                                                   number: [1],
                                                   kind: .start),
                                 location: .left)
        let (_, issues) = validate(items: [.barline(barline)])

        #expect(issues == [.unmatchedEndingStart(number: 1, part: "P1", measure: "1")])
    }

    @Test
    func validate_reportsUnmatchedEndingStopStop() {
        let barline = MXLBarline(ending: MXLEnding(value: "1.",
                                                   number: [1],
                                                   kind: .stop),
                                 location: .right)
        let (_, issues) = validate(items: [.barline(barline)])

        #expect(issues == [.unmatchedEndingStop(number: 1, part: "P1", measure: "1")])
    }
}
