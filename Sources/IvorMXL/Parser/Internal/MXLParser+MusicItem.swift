// © 2026 John Gary Pusey (see LICENSE.md)

internal import XestiTools
internal import XestiXML

extension MXLParser {

    // MARK: Internal Type Methods

    internal static func parseBackup(_ node: Node) throws -> MXLBackup {
        try MXLBackup(duration: parseDuration(node),
                      footnote: node.optionalChildElement(.footnote, parseFormattedText),
                      level: node.optionalChildElement(.level, parseLevel))
    }

    internal static func parseFeature(_ node: Node) throws -> MXLFeature {
        try MXLFeature(value: node.value ?? "",
                       kind: node.valueOfOptionalAttribute(.type))
    }

    internal static func parseForward(_ node: Node) throws -> MXLForward {
        try MXLForward(duration: parseDuration(node),
                       footnote: node.optionalChildElement(.footnote, parseFormattedText),
                       level: node.optionalChildElement(.level, parseLevel),
                       voice: node.optionalChildElement(.voice, parseVoice),
                       staff: node.optionalChildElement(.staff, parseStaff))
    }

    internal static func parseGrouping(_ node: Node) throws -> MXLGrouping {
        try MXLGrouping(id: node.valueOfOptionalAttribute(.id),
                        feature: node.optionalChildElements(.feature, parseFeature),
                        kind: node.valueOfRequiredAttribute(.type, parseStartStopSingle),
                        number: node.valueOfOptionalAttribute(.number),
                        memberOf: node.valueOfOptionalAttribute(.memberOf))
    }

    internal static func parseLevel(_ node: Node) throws -> MXLLevel {
        try MXLLevel(value: node.value ?? "",
                     isReferenceOnly: node.valueOfOptionalAttribute(.reference, parseYesNo),
                     kind: node.valueOfOptionalAttribute(.type, parseStartStopSingle),
                     display: parseLevelDisplay(node))
    }

    internal static func parseLevelDisplay(_ node: Node) throws -> MXLLevel.Display {
        try MXLLevel.Display(hasParentheses: node.valueOfOptionalAttribute(.parentheses, parseYesNo),
                             hasBracket: node.valueOfOptionalAttribute(.bracket, parseYesNo),
                             size: node.valueOfOptionalAttribute(.size, parseSymbolSize))
    }

    internal static func parseMusicItem(_ node: Node) throws -> MXLMusicItem {
        switch node.element {
        case .attributes:
            try .attributes(parseAttributes(node))

        case .backup:
            try .backup(parseBackup(node))

        case .barline:
            try .barline(parseBarline(node))

        case .bookmark:
            try .bookmark(parseBookmark(node))

        case .direction:
            try .direction(parseDirection(node))

        case .figuredBass:
            try .figuredBass(parseFiguredBass(node))

        case .forward:
            try .forward(parseForward(node))

        case .grouping:
            try .grouping(parseGrouping(node))

        case .harmony:
            try .harmony(parseHarmony(node))

        case .link:
            try .link(parseLink(node))

        case .listening:
            try .listening(parseListening(node))

        case .note:
            try .note(parseNote(node))

        case .print:
            try .print(parsePrint(node))

        case .sound:
            try .sound(parseSound(node))

        default:
            try node.unexpectedElement([.attributes,
                                        .backup,
                                        .barline,
                                        .bookmark,
                                        .direction,
                                        .figuredBass,
                                        .forward,
                                        .grouping,
                                        .harmony,
                                        .link,
                                        .listening,
                                        .note,
                                        .print,
                                        .sound])
        }
    }

    internal static func parseMusicItems(_ node: Node,
                                         _ diagnostics: inout [Diagnostic]) throws -> [MXLMusicItem] {
        let nodes = node.allChildElements([.attributes,
                                           .backup,
                                           .barline,
                                           .bookmark,
                                           .direction,
                                           .figuredBass,
                                           .forward,
                                           .grouping,
                                           .harmony,
                                           .link,
                                           .listening,
                                           .note,
                                           .print,
                                           .sound])

        var items: [MXLMusicItem] = []

        for node in nodes {
            //
            // A zero-length forward, backup or rest moves nothing, and a figured
            // bass with no figures says nothing, so drop either rather than fail
            // the whole document over it.
            //
            if _isZeroDuration(node) {
                diagnostics.append(.droppedZeroDuration(node.element?.stringValue ?? ""))
                node.markAllRead()
            } else if _isEmptyFiguredBass(node) {
                diagnostics.append(.droppedElement(MXLElementName.figuredBass.stringValue, ""))
                node.markAllRead()
            } else {
                try items.append(parseMusicItem(node))
            }
        }

        return items
    }

    internal static func parseStaff(_ node: Node) throws -> MXLStaff {
        MXLStaff(node.value.flatMap { UInt($0) } ?? 1)
    }

    internal static func parseStaffNumber(_ text: String) -> MXLStaffNumber? {
        UInt(text).flatMap(MXLStaffNumber.init(uintValue:))
    }

    internal static func parseVoice(_ node: Node) throws -> MXLVoice {
        MXLVoice(voice: node.value ?? "")
    }

    // MARK: Private Type Methods

    //
    // Looks without marking the child as read, since the node may yet be parsed.
    //
    private static func _hasChild(_ node: Node,
                                  _ element: MXLElementName) -> Bool {
        node.children?.contains { $0.isElement(element) } ?? false
    }

    private static func _isEmptyFiguredBass(_ node: Node) -> Bool {
        node.isElement(.figuredBass) && !_hasChild(node, .figure)
    }

    private static func _isZeroDuration(_ node: Node) -> Bool {
        guard node.isElement([.backup, .forward]) || (node.isElement(.note) && _hasChild(node, .rest)),
              let duration = node.children?.first(where: { $0.isElement(.duration) })?.base.value
        else { return false }

        return parseInt(duration) == 0
    }
}
