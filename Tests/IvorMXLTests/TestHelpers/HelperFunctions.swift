// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorMXL
import Testing
import XestiArchive
import XestiTools
import XestiXML

// MARK: -

// A compressed MusicXML archive, for tests of damaged or unusual archives. A
// container passed as `nil` is left out. Each file is named by its path.
func archive(container: String?,
             files: [String: String]) throws -> Data {
    let root = FileWrapper(directoryWithFileWrappers: [:])
    var allFiles = files

    allFiles["META-INF/container.xml"] = container

    for (path, contents) in allFiles {
        var directory = root
        let components = path.split(separator: "/").map { String($0) }

        for name in components.dropLast() {
            if let existing = directory.fileWrappers?[name] {
                directory = existing
            } else {
                let child = FileWrapper(directoryWithFileWrappers: [:])

                child.preferredFilename = name
                directory.addFileWrapper(child)
                directory = child
            }
        }

        directory.addRegularFile(withContents: Data(contents.utf8),
                                 preferredFilename: components[components.count - 1])
    }

    return try root.zip().contentsOfRegularFile()
}

func archive(container: String?,
             score: String?) throws -> Data {
    try archive(container: container,
                files: score.map { ["score.xml": $0] } ?? [:])
}

func articulationsXML(_ articulations: String) -> String {
    measureXML("""
    <note>
      <pitch>
        <step>C</step>
        <octave>4</octave>
      </pitch>
      <duration>1</duration>
      <notations>
        <articulations>\(articulations)</articulations>
      </notations>
    </note>
    """)
}

func ornamentsXML(_ ornaments: String) -> String {
    measureXML("""
    <note>
      <pitch>
        <step>C</step>
        <octave>4</octave>
      </pitch>
      <duration>1</duration>
      <notations>
        <ornaments>\(ornaments)</ornaments>
      </notations>
    </note>
    """)
}

func containerXML(mediaType: String?) -> String {
    let attribute = mediaType.map { #" media-type="\#($0)""# } ?? ""

    return #"<container><rootfiles><rootfile full-path="score.xml"\#(attribute)/></rootfiles></container>"#
}

func diagnostics(for xml: String) throws -> [MXLParser.Diagnostic] {
    try MXLParser().parse(Data(xml.utf8),
                          compressed: false).1
}

func displayValue(_ nameDisplay: MXLNameDisplay?) -> String? {
    guard case let .displayText(text) = nameDisplay?.items.first
    else { return nil }

    return text.value
}

func document(items: [MXLMusicItem]) -> MXLDocument {
    let measure = MXLScorePartwise.Part.Measure(number: "1",
                                                items: items)
    let part = MXLScorePartwise.Part(id: "P1",
                                     measures: [measure])
    let scorePart = MXLScorePart(id: "P1",
                                 name: MXLPartName(value: "Music",
                                                   text: MXLPartName.Text()))
    let score = MXLScorePartwise(partList: MXLPartList(items: [.scorePart(scorePart)]),
                                 parts: [part])

    return MXLDocument(content: .scorePartwise(score),
                       isNormalized: true,
                       isValidated: true)
}

func document(partListItems: [MXLPartList.Item]) -> MXLDocument {
    let measure = MXLScorePartwise.Part.Measure(number: "1",
                                                items: [])
    let part = MXLScorePartwise.Part(id: "P1",
                                     measures: [measure])
    let score = MXLScorePartwise(partList: MXLPartList(items: partListItems),
                                 parts: [part])

    return MXLDocument(content: .scorePartwise(score),
                       isNormalized: true,
                       isValidated: true)
}

// Parses a fragment, writes it back, and expects nothing to be lost on either
// side. Comparing the parsed values alone would miss an attribute or element the
// parser ignores, so the written node is also checked against the source.
func expectFaithfulRoundTrip<T: Equatable>(_ xml: String,
                                           _ parse: (MXLParser.Node) throws -> T,
                                           _ write: (inout MXLFormatter.Writer, T) -> Void,
                                           sourceLocation: SourceLocation = #_sourceLocation) throws {
    let source = try node(xml)
    let original = try parse(source)
    let written = writtenNode { write(&$0, original) }

    #expect(lostContent(from: source,
                        in: written).isEmpty,
            sourceLocation: sourceLocation)
    #expect(try parse(written) == original,
            sourceLocation: sourceLocation)
}

func expectRoundTrip(_ fixture: FixtureLoader.Fixture,
                     compressed: Bool) throws {
    let validated = try validate(fixture)

    let data = try MXLFormatter().format(validated,
                                         compressed: compressed)
    let (reparsed, _) = try MXLParser().parse(data,
                                              compressed: compressed)

    #expect(reparsed.content == validated.content)
}

func expectRoundTrip(_ opus: MXLOpus) throws {
    let (reparsed, _) = try MXLParser().parse(format(opus),
                                              compressed: false)

    #expect(reparsed.content == .opus(opus))
}

func expectRoundTrip(items: [MXLMusicItem]) throws {
    let document = document(items: items)

    let data = try MXLFormatter().format(document,
                                         compressed: false)
    let (reparsed, _) = try MXLParser().parse(data,
                                              compressed: false)

    #expect(reparsed.content == document.content)
}

func expectRoundTrip(items: [MXLNotations.Item]) throws {
    let notations = MXLNotations(items: items)
    let pitch = MXLPitch(step: .c,
                         octave: 4)
    let note = MXLNote(content: .regularNote(fullNote: MXLFullNote(isChord: false,
                                                                   content: .pitch(pitch)),
                                             duration: 4,
                                             tie: []),
                       notations: [notations])
    let document = document(items: [.note(note)])

    let data = try MXLFormatter().format(document,
                                         compressed: false)
    let (reparsed, _) = try MXLParser().parse(data,
                                              compressed: false)

    #expect(reparsed.content == document.content)
}

func expectRoundTrip(lyric: [MXLLyric]) throws {
    let pitch = MXLPitch(step: .c,
                         octave: 4)
    let note = MXLNote(content: .regularNote(fullNote: MXLFullNote(isChord: false,
                                                                   content: .pitch(pitch)),
                                             duration: 4,
                                             tie: []),
                       lyric: lyric)
    let document = document(items: [.note(note)])

    let data = try MXLFormatter().format(document,
                                         compressed: false)
    let (reparsed, _) = try MXLParser().parse(data,
                                              compressed: false)

    #expect(reparsed.content == document.content)
}

func expectValidationIssues(_ fixture: FixtureLoader.Fixture) throws {
    let (normalized, _) = try MXLNormalizer().normalize(parse(fixture))
    let (validated, issues) = try MXLValidator().validate(normalized)

    #expect(!issues.isEmpty)
    #expect(!validated.isValidated)
}

func firstMusicItem<T>(_ score: MXLScorePartwise,
                       _ transform: (MXLMusicItem) -> T?) -> T? {
    musicItems(score).lazy.compactMap(transform).first
}

func firstScorePart(_ score: MXLScorePartwise) -> MXLScorePart? {
    score.partList.items.lazy.compactMap { item -> MXLScorePart? in
        guard case let .scorePart(scorePart) = item
        else { return nil }

        return scorePart
    }.first
}

func firstSound(_ score: MXLScorePartwise) -> MXLSound? {
    firstMusicItem(score) { item in
        switch item {
        case let .sound(sound):
            sound

        case let .direction(direction):
            direction.sound

        default:
            nil
        }
    }
}

func format(_ opus: MXLOpus) throws -> Data {
    var writer = MXLFormatter.Writer()

    writer.writeProlog(.opus,
                       version: opus.version)
    writer.writeOpus(opus)

    return try MXLFormatter.linkingFormatter.format(writer.document)
}

func hasFormatting(_ text: MXLPartName.Text) -> Bool {
    text.color != nil || text.justify != nil || text.printsObject != nil || text.font != MXLFont()
}

func isParseFailure(_ error: any Error) -> Bool {
    guard case .parseFailure = error as? MXLParser.Error
    else { return false }

    return true
}

// Whether two texts are identical or spell the same number: the writer may emit
// `10` as `10.0`.
func isSameText(_ text1: String,
                _ text2: String) -> Bool {
    if let number1 = Double(text1),
       let number2 = Double(text2) {
        return number1 == number2
    }

    return text1 == text2
}

// Describes everything in the source node that is absent from, or different
// in, the written node. Anything the writer adds, such as a default value, is
// not reported.
func lostContent(from source: MXLParser.Node,
                 in written: MXLParser.Node) -> [String] {
    let name = source.name ?? "?"

    guard source.element == written.element
    else { return ["<\(name)> became <\(written.name ?? "?")>"] }

    var losses: [String] = []

    for (attribute, value) in source.attributes ?? [:]
        where !isSameText(value, written.attributes?[attribute] ?? "") {
        losses.append("\(name)/@\(attribute) \(value) became \(written.attributes?[attribute] ?? "nil")")
    }

    let sourceChildren = (source.children ?? []).filter { $0.element != nil }
    let writtenChildren = (written.children ?? []).filter { $0.element != nil }

    if sourceChildren.isEmpty,
       !isSameText(source.value ?? "", written.value ?? "") {
        losses.append("<\(name)> \(source.value ?? "") became \(written.value ?? "")")
    }

    if sourceChildren.count != writtenChildren.count {
        losses.append("<\(name)> \(sourceChildren.count) children became \(writtenChildren.count)")
    }

    for (sourceChild, writtenChild) in zip(sourceChildren, writtenChildren) {
        losses += lostContent(from: sourceChild,
                              in: writtenChild)
    }

    return losses
}

func measureXML(_ items: String) -> String {
    """
    <?xml version="1.0" encoding="UTF-8"?>
    <score-partwise version="4.0">
      <part-list>
        <score-part id="P1">
          <part-name>Perc</part-name>
        </score-part>
      </part-list>
      <part id="P1">
        <measure number="1">
          <attributes>
            <divisions>1</divisions>
          </attributes>
    \(items)
        </measure>
      </part>
    </score-partwise>
    """
}

func musicItems(_ score: MXLScorePartwise) -> [MXLMusicItem] {
    score.parts.flatMap { $0.measures.flatMap(\.items) }
}

// Parses a fragment of MusicXML into the node the parser's element-level
// functions take. The parser discards whitespace-only text between elements,
// so a long fragment may be laid out across several lines.
func node(_ xml: String) throws -> MXLParser.Node {
    try MXLParser.Node(MXLParser.BaseParser().parse(Data(xml.utf8)).root)
}

func normalize(_ name: String) throws -> (MXLScorePartwise, [MXLNormalizer.Change]) {
    let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == name })
    let (document, _) = try FixtureLoader.parse(fixture)
    let (normalized, changes) = MXLNormalizer().normalize(document)

    guard case let .scorePartwise(score) = normalized.content
    else { throw MXLNormalizerMigrationError.unsupportedContent }

    return (score, changes)
}

func normalizedDocument(_ name: String) throws -> MXLDocument {
    let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == name })
    let (document, _) = try FixtureLoader.parse(fixture)

    return MXLNormalizer().normalize(document).0
}

func note(color: MXLColor? = nil,
          xPosition: MXLXPosition = MXLXPosition()) -> MXLNote {
    let pitch = MXLPitch(step: .c,
                         octave: 4)

    return MXLNote(content: .regularNote(fullNote: MXLFullNote(isChord: false,
                                                               content: .pitch(pitch)),
                                         duration: 4,
                                         tie: []),
                   xPosition: xPosition,
                   color: color)
}

func parse(_ fixture: FixtureLoader.Fixture) throws -> MXLDocument {
    try FixtureLoader.parse(fixture).0
}

func parse(_ name: String) throws -> MXLDocument {
    let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == name })

    return try FixtureLoader.parse(fixture).0
}

// The chord kind parsed from a `<kind>` element, and what was repaired.
func parseChordKind(_ xml: String) throws -> (MXLHarmony.Chord.Kind, [MXLParser.Diagnostic]) {
    let (items, diagnostics) = try parseRepaired("<harmony><root><root-step>C</root-step></root>\(xml)</harmony>")

    guard case let .harmony(harmony) = try #require(items.first)
    else { throw MXLScoreTransformTestError.unsupportedContent }

    return try (#require(harmony.chord.first).kind, diagnostics)
}

// The items after a measure's `<attributes>`, and what was repaired. Once
// written out, the document must parse again with nothing to repair.
func parseRepaired(_ xml: String) throws -> ([MXLMusicItem], [MXLParser.Diagnostic]) {
    let (document, diagnostics) = try MXLParser().parse(Data(measureXML(xml).utf8), compressed: false)
    let (normalized, _) = MXLNormalizer().normalize(document)
    let (validated, _) = try MXLValidator().validate(normalized)
    let (reparsed, others) = try MXLParser().parse(MXLFormatter().format(validated, compressed: false), compressed: false)

    #expect(reparsed.content == validated.content)
    #expect(others.isEmpty)

    return try (Array(musicItems(partwise(document)).dropFirst()), diagnostics)
}

func partwise(_ document: MXLDocument) throws -> MXLScorePartwise {
    guard case let .scorePartwise(score) = document.content
    else { throw MXLScoreTransformTestError.unsupportedContent }

    return score
}

func partwise(_ name: String) throws -> MXLScorePartwise {
    try partwise(parse(name))
}

func partwise(xml: String) throws -> MXLScorePartwise {
    try partwise(MXLParser().parse(Data(xml.utf8),
                                   compressed: false).0)
}

func partwiseDocument(note: MXLNote,
                      partNameText: MXLPartName.Text = MXLPartName.Text()) -> MXLDocument {
    let measure = MXLScorePartwise.Part.Measure(number: "1",
                                                items: [.note(note)])
    let part = MXLScorePartwise.Part(id: "P1",
                                     measures: [measure])
    let scorePart = MXLScorePart(id: "P1",
                                 name: MXLPartName(value: "Music",
                                                   text: partNameText))
    let score = MXLScorePartwise(partList: MXLPartList(items: [.scorePart(scorePart)]),
                                 parts: [part])

    return MXLDocument(content: .scorePartwise(score),
                       isNormalized: true,
                       isValidated: true)
}

func percussionXML(_ percussion: String) -> String {
    measureXML("""
    <direction>
      <direction-type>
        <percussion>\(percussion)</percussion>
      </direction-type>
    </direction>
    """)
}

func scorePart() -> MXLPartList.Item {
    .scorePart(MXLScorePart(id: "P1",
                            name: MXLPartName(value: "Music",
                                              text: MXLPartName.Text())))
}

func scoreXML(_ rootAttributes: String) -> String {
    """
    <?xml version="1.0" encoding="UTF-8"?>
    <score-partwise \(rootAttributes)>
      <part-list>
        <score-part id="P1">
          <part-name>Music</part-name>
        </score-part>
      </part-list>
      <part id="P1">
        <measure number="1">
          <attributes>
            <divisions>1</divisions>
          </attributes>
        </measure>
      </part>
    </score-partwise>
    """
}

func staffNumber(_ value: UInt) throws -> MXLStaffNumber {
    try #require(MXLStaffNumber(uintValue: value))
}

func timewise(_ name: String) throws -> MXLScoreTimewise {
    guard case let .scoreTimewise(score) = try parse(name).content
    else { throw MXLScoreTransformTestError.unsupportedContent }

    return score
}

func validate(_ fixture: FixtureLoader.Fixture) throws -> MXLDocument {
    let (normalized, _) = try MXLNormalizer().normalize(parse(fixture))
    let (validated, _) = try MXLValidator().validate(normalized)

    return validated
}

func validate(_ name: String) throws -> (MXLDocument, [MXLValidator.Issue]) {
    let fixture = try #require(FixtureLoader.allFixtures.first { $0.name == name })
    let (document, _) = try FixtureLoader.parse(fixture)
    let (normalized, _) = MXLNormalizer().normalize(document)

    return try MXLValidator().validate(normalized)
}

func validate(_ score: MXLScorePartwise) -> (MXLDocument, [MXLValidator.Issue]) {
    let document = MXLDocument(content: .scorePartwise(score),
                               isNormalized: true,
                               isValidated: false)

    // The hand-built documents are already normalized (part-wise, version
    // current), so `validate(_:)` never throws here.
    return (try? MXLValidator().validate(document)) ?? (document, [])
}

func validate(instrumentSound: String?) -> (MXLDocument, [MXLValidator.Issue]) {
    let instrument = MXLScoreInstrument(id: "P1-I1",
                                        name: "Piano",
                                        virtualInstrumentData: MXLVirtualInstrumentData(instrumentSound: instrumentSound))
    let scorePart = MXLScorePart(id: "P1",
                                 name: MXLPartName(value: "Music",
                                                   text: MXLPartName.Text()),
                                 instrument: [instrument])
    let score = MXLScorePartwise(partList: MXLPartList(items: [.scorePart(scorePart)]),
                                 parts: [MXLScorePartwise.Part(id: "P1",
                                                               measures: [])])

    return validate(score)
}

func validate(items: [MXLMusicItem]) -> (MXLDocument, [MXLValidator.Issue]) {
    validate(measures: [MXLScorePartwise.Part.Measure(number: "1",
                                                      items: items)])
}

func validate(measures: [MXLScorePartwise.Part.Measure]) -> (MXLDocument, [MXLValidator.Issue]) {
    let scorePart = MXLScorePart(id: "P1",
                                 name: MXLPartName(value: "Music",
                                                   text: MXLPartName.Text()))
    let score = MXLScorePartwise(partList: MXLPartList(items: [.scorePart(scorePart)]),
                                 parts: [MXLScorePartwise.Part(id: "P1",
                                                               measures: measures)])

    return validate(score)
}

func verify(_ document: MXLDocument,
            against fixture: FixtureLoader.Fixture) throws {
    switch (document.content, fixture.expectation) {
    case (.opus, .opus):
        break

    case let (.scorePartwise(score), .scorePartwise(version, partCount, itemCount)):
        #expect(score.version == version)
        #expect(score.parts.count == partCount)
        #expect(try #require(score.parts.first).measures.first?.items.count == itemCount)

    case let (.scoreTimewise(score), .scoreTimewise(version, partCount, itemCount)):
        #expect(score.version == version)
        #expect(try #require(score.measures.first).parts.count == partCount)
        #expect(try #require(score.measures.first).parts.first?.items.count == itemCount)

    default:
        Issue.record("\(fixture.testDescription) parsed as an unexpected root kind")
    }
}

// The element a writer function emits, for functions that emit exactly one.
func writtenNode(_ write: (inout MXLFormatter.Writer) -> Void) -> MXLParser.Node {
    var writer = MXLFormatter.Writer()

    write(&writer)

    return MXLParser.Node(writer.document.root)
}

// The element a writer function's output is wrapped in, for functions that
// write an element's content rather than the element itself.
func writtenNode(in element: MXLElementName,
                 _ write: (inout MXLFormatter.Writer) -> Void) -> MXLParser.Node {
    var writer = MXLFormatter.Writer()

    writer.openElement(element)

    write(&writer)

    writer.closeElement()

    return MXLParser.Node(writer.document.root)
}

// Every element a writer function emits, for functions that may emit any
// number of siblings; they are collected under a throwaway `<measure>`.
func writtenNodes(_ write: (inout MXLFormatter.Writer) -> Void) -> [MXLParser.Node] {
    writtenNode(in: .measure, write).children ?? []
}

func xml(_ opus: MXLOpus) throws -> String {
    try #require(String(bytes: format(opus),
                        encoding: .utf8))
}
