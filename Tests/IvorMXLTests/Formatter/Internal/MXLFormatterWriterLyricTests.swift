// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterLyricTests {
}

// MARK: -

extension MXLFormatterWriterLyricTests {
    @Test
    func format_roundTripsLyricVariantsAndTextFormatting() throws {
        let underline: MXLNumberOfLines = 2
        let overline: MXLNumberOfLines = 1
        let text = MXLTextElementData(value: "oo",
                                      underline: underline,
                                      overline: overline,
                                      rotation: 45,
                                      letterSpacing: .number(2),
                                      dir: .rtl)
        let sung = MXLLyric(content: .syllabic(nil,
                                               text: text,
                                               group: [],
                                               extend: nil),
                            endsLine: false,
                            endsParagraph: true,
                            name: "chorus")
        let humming = MXLLyric(content: .humming,
                               endsLine: false,
                               endsParagraph: false)
        let laughing = MXLLyric(content: .laughing,
                                endsLine: false,
                                endsParagraph: false,
                                number: "2")
        let extended = MXLLyric(content: .extend(MXLExtend(kind: .stop)),
                                endsLine: false,
                                endsParagraph: false)

        try expectRoundTrip(lyric: [sung, humming, laughing, extended])
    }

    @Test
    func format_roundTripsSyllabicLyric() throws {
        let elision = MXLElision(value: "\u{203F}",
                                 smufl: "lyricsElisionDown")
        let groupHead = MXLLyric.Content.SyllabicGroup.Group(elision: elision,
                                                             syllabic: .middle)
        let group = MXLLyric.Content.SyllabicGroup(group: groupHead,
                                                   text: MXLTextElementData(value: "le"))
        let content = MXLLyric.Content.syllabic(.begin,
                                                text: MXLTextElementData(value: "Al"),
                                                group: [group],
                                                extend: MXLExtend(kind: .start))
        let lyric = MXLLyric(content: content,
                             endsLine: true,
                             endsParagraph: false,
                             number: "1",
                             placement: .below)

        try expectRoundTrip(lyric: [lyric])
    }

    @Test
    func writeLyric_keepsEditorial() {
        withKnownIssue("footnote and level are not written yet") {
            try expectFaithfulRoundTrip(#"<lyric><text>a</text><footnote>See preface</footnote><level reference="yes">editorial</level></lyric>"#,
                                        MXLParser.parseLyric) { $0.writeLyric($1) }
        }
    }

    @Test
    func writeLyric_keepsEveryDetail() throws {
        try expectFaithfulRoundTrip(#"""
            <lyric id="l1" number="1" name="verse" justify="left" default-x="10" default-y="20" relative-x="-5" relative-y="2.5"
            placement="below" color="#800080" print-object="no" time-only="1,2"><syllabic>begin</syllabic><text>a</text>
            <end-line/><end-paragraph/></lyric>
            """#,
                                    MXLParser.parseLyric) { $0.writeLyric($1) }
    }

    @Test
    func writeLyricFont_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"""
            <lyric-font number="1" name="verse" font-family="Garamond" font-style="italic" font-size="12"
            font-weight="bold"/>
            """#,
                                    MXLParser.parseLyricFont) { $0.writeLyricFont($1) }
    }

    @Test
    func writeLyricLanguage_keepsEveryAttribute() throws {
        try expectFaithfulRoundTrip(#"<lyric-language number="1" name="verse" xml:lang="de"/>"#,
                                    MXLParser.parseLyricLanguage) { $0.writeLyricLanguage($1) }
    }
}
