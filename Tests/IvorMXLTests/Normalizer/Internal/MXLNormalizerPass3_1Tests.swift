// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLNormalizerPass3_1Tests {    // swiftlint:disable:this type_name
}

// MARK: -

extension MXLNormalizerPass3_1Tests {
    @Test
    func apply_leavesCurrentScoreUnchanged() throws {
        let score = try partwise("minimal-partwise.musicxml")

        let (edited, changes) = MXLNormalizer.Pass3_1().apply(to: score)

        #expect(changes.isEmpty)
        #expect(edited == score)
    }

    @Test(arguments: [("\u{266D}VI", -1.0),
                      ("bVI", -1.0),
                      ("\u{266F}VI", 1.0),
                      ("#VI", 1.0)])
    func apply_replacesFunctionAccidentalWithAlter(_ function: String,
                                                   _ alter: Double) throws {
        let harmonyXML = "<harmony><function>\(function)</function><kind>major</kind></harmony>"
        let score = try partwise(xml: measureXML(harmonyXML))

        let (edited, _) = MXLNormalizer.Pass3_1().apply(to: score)

        let harmony = try #require(firstMusicItem(edited) { item -> MXLHarmony? in
            guard case let .harmony(harmony) = item
            else { return nil }

            return harmony
        })

        guard case let .numeral(numeral) = harmony.chord.first?.content
        else {
            Issue.record("Expected a numeral")

            return
        }

        #expect(numeral.root.text == "VI")
        #expect(numeral.alter?.value == alter)
    }

    @Test
    func apply_replacesFunctionWithNumeral() throws {
        let score = try partwise("harmony-function.musicxml")

        let (_, changes) = MXLNormalizer.Pass3_1().apply(to: score)

        #expect(changes.contains(.replacedConstruct("harmony/function", "harmony/numeral")))
    }

    @Test
    func apply_replacesNoneSign() throws {
        let score = try partwise("clef-sign-none.musicxml")

        let (_, changes) = MXLNormalizer.Pass3_1().apply(to: score)

        #expect(changes.contains(.replacedConstruct("clef/sign[none]", "clef/@print-object")))
    }
}
