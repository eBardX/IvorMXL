// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiTools

struct MXLFormatterWriterLinkingTests {
}

// MARK: -

extension MXLFormatterWriterLinkingTests {
    @Test
    func format_roundTripsBookmark() throws {
        let bookmark = MXLBookmark(id: "B1",
                                   name: "chorus",
                                   elementPosition: MXLElementPosition(element: "beam",
                                                                       position: 2))

        try expectRoundTrip(items: [.bookmark(bookmark)])
    }

    @Test
    func format_roundTripsLink() throws {
        let xlink = MXLXLink(href: "https://example.org/score.xml",
                             actuate: .onLoad,
                             role: "reference",
                             show: .embed,
                             title: "Companion score")
        let link = MXLLink(xlink: xlink,
                           name: "companion",
                           elementPosition: MXLElementPosition(element: "note",
                                                               position: 1),
                           position: MXLPosition(defaultX: 12,
                                                 defaultY: -8))

        try expectRoundTrip(items: [.link(link)])
    }

    @Test(arguments: ["none", "onLoad", "onRequest", "other"])
    func writeLink_keepsEveryActuate(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<link xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="a.xml" xlink:actuate="\#(value)"/>"#,
                                    MXLParser.parseLink) { $0.writeLink($1) }
    }

    @Test(arguments: ["embed", "new", "none", "other", "replace"])
    func writeLink_keepsEveryShow(_ value: String) throws {
        try expectFaithfulRoundTrip(#"<link xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="a.xml" xlink:show="\#(value)"/>"#,
                                    MXLParser.parseLink) { $0.writeLink($1) }
    }
}
