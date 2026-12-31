// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorMXL
import Testing

struct MXLParserDiagnosticTests {
}

// MARK: -

extension MXLParserDiagnosticTests {
    @Test
    func message_describesTheRepair() {
        #expect(MXLParser.Diagnostic.droppedAttribute("color", "red").message
                == "Attribute ‘color’ with the invalid value ‘red’ was dropped")
        #expect(MXLParser.Diagnostic.droppedElement("figured-bass", "").message
                == "Empty element ‘figured-bass’ was dropped")
        #expect(MXLParser.Diagnostic.droppedElement("midi-program", "0").message
                == "Element ‘midi-program’ with the invalid value ‘0’ was dropped")
        #expect(MXLParser.Diagnostic.repairedContainer("a/b.xml").message
                == "The archive’s container is missing or invalid; its only score, ‘a/b.xml’, was read")
        #expect(MXLParser.Diagnostic.replacedValue("kind", "maj69", "other").message
                == "Invalid value ‘maj69’ of element ‘kind’ was read as ‘other’")
    }

    @Test
    func message_isNotEmpty() {
        let allCases: [MXLParser.Diagnostic] = [.defaultedVersion,
                                                .droppedAttribute("font-size", "9,2"),
                                                .droppedElement("figured-bass", ""),
                                                .droppedElement("midi-program", "0"),
                                                .droppedZeroDuration("forward"),
                                                .ignoredAttribute("bogus"),
                                                .ignoredElement("bogus"),
                                                .malformedVersion("4"),
                                                .repairedContainer("score.xml"),
                                                .replacedValue("kind", "maj69", "other")]

        for diagnostic in allCases {
            #expect(!diagnostic.message.isEmpty)
        }
    }

    @Test
    func message_quotesTheAssociatedValue() {
        #expect(MXLParser.Diagnostic.malformedVersion("4").message.contains("‘4’"))
        #expect(MXLParser.Diagnostic.ignoredElement("directive").message.contains("‘directive’"))
    }

    @Test
    func parse_cleanFixtureYieldsNoDiagnostics() throws {
        let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == "minimal-partwise.musicxml" })
        let (_, diagnostics) = try FixtureLoader.parse(fixture)

        #expect(diagnostics.isEmpty)
    }

    @Test(arguments: FixtureLoader.allFixtures.filter { $0.expectation != .parseFailure })
    func parse_fixtureDiagnosticsAreOnlyAboutTheVersion(_ fixture: FixtureLoader.Fixture) throws {
        let (_, diagnostics) = try FixtureLoader.parse(fixture)

        for diagnostic in diagnostics {
            #expect(diagnostic == .defaultedVersion
                    || diagnostic == .malformedVersion("4"),
                    "\(fixture.testDescription) produced \(diagnostic.message)")
        }
    }

    @Test
    func parse_ignoredContentIsReportedInDocumentOrder() throws {
        let xml = articulationsXML("""
        <staccato bogus="1" placement="above"/>
        <accent>
          <beam/>
        </accent>
        """).replacingOccurrences(of: "<duration>1</duration>",
                                  with: "<duration>1</duration><duration>2</duration><tempo><beam/></tempo>")

        #expect(try diagnostics(for: xml).filter { $0 != .defaultedVersion } == [.ignoredElement("duration"),
                                                                                 .ignoredElement("tempo"),
                                                                                 .ignoredAttribute("bogus"),
                                                                                 .ignoredElement("beam")])
    }

    @Test
    func parse_malformedVersionDefaultsTheScoreVersion() throws {
        let (document, _) = try MXLParser().parse(Data(scoreXML(#"version="4""#).utf8),
                                                  compressed: false)

        guard case let .scorePartwise(score) = document.content
        else {
            Issue.record("Expected a part-wise score")

            return
        }

        #expect(score.version == .v1_0)
    }

    @Test
    func parse_malformedVersionFixtureParsesAndReports() throws {
        let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == "version-malformed.musicxml" })
        let (_, diagnostics) = try FixtureLoader.parse(fixture)

        #expect(diagnostics == [.malformedVersion("4")])
    }

    @Test
    func parse_malformedVersionYieldsMalformedVersion() throws {
        #expect(try diagnostics(for: scoreXML(#"version="4""#)) == [.malformedVersion("4")])
    }

    @Test
    func parse_missingVersionYieldsDefaultedVersion() throws {
        #expect(try diagnostics(for: scoreXML("")) == [.defaultedVersion])
    }

    @Test
    func parse_opusReportsItsOwnAndItsNestedVersions() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <opus>
          <title>Collected Works</title>
          <opus>
            <title>Nested Opus</title>
          </opus>
        </opus>
        """

        #expect(try diagnostics(for: xml) == [.defaultedVersion, .defaultedVersion])
    }

    @Test
    func parse_versionlessFixtureYieldsDefaultedVersion() throws {
        let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == "attributes-directive.musicxml" })
        let (_, diagnostics) = try FixtureLoader.parse(fixture)

        #expect(diagnostics == [.defaultedVersion])
    }

    @Test
    func parse_wellFormedVersionYieldsNoDiagnostics() throws {
        #expect(try diagnostics(for: scoreXML(#"version="4.0""#)).isEmpty)
    }
}
