// © 2026 John Gary Pusey (see LICENSE.md)

extension MXLParser {

    /// A note about something the parser accepted but considered worth
    /// reporting.
    ///
    /// A diagnostic accompanies a document that parsed successfully. It
    /// describes something a caller may want to know about: something the
    /// parser ignored, a document version it defaulted, or a mistake it
    /// repaired. The parser repairs only a few common mistakes, ones that real
    /// files make and whose repair doesn’t change the notes. Most other
    /// invalid input throws ``MXLParser/Error``, but an invalid number in the
    /// content of some elements, such as `<staff>`, is read as a default value
    /// without a diagnostic.
    public enum Diagnostic {

        /// The document carried no `version` attribute, so version `1.0` was
        /// assumed.
        ///
        /// This is routine rather than anomalous for older documents: the
        /// `version` attribute does not exist before MusicXML 2.0, so every
        /// conforming 1.0 and 1.1 document produces this diagnostic, and `1.0`
        /// is the schema’s own default.
        case defaultedVersion

        /// An attribute was dropped because its value is invalid. The associated
        /// values are the attribute name and the raw value.
        ///
        /// Only the attributes for color, font and position are dropped, since
        /// they affect nothing but looks.
        case droppedAttribute(String, String)

        /// An element was dropped because its value is invalid. The associated
        /// values are the element name and the raw value, which is empty for an
        /// element that lacks required content.
        ///
        /// This happens to a `<midi-program>` of 0, where programs count from
        /// 1, and to a `<figured-bass>` with no `<figure>`.
        case droppedElement(String, String)

        /// A `<forward>`, a `<backup>` or a rest with a duration of 0 was
        /// dropped. The associated value is the element name, which is `note`
        /// for a rest.
        ///
        /// MusicXML types the duration as `positive-divisions`, so 0 is
        /// invalid, but old Finale exports (MusicXML 0.6a) write zero-length
        /// forwards after a voice’s last note. Such an element moves nothing,
        /// so dropping it changes no timing.
        case droppedZeroDuration(String)

        /// An attribute was dropped because the parser had no use for it where
        /// it was. The associated value is the attribute name.
        case ignoredAttribute(String)

        /// An element was dropped, with everything in it, because the parser
        /// had no use for it where it was. The associated value is the element
        /// name.
        ///
        /// This includes a second element where MusicXML allows only one.
        case ignoredElement(String)

        /// The `version` attribute did not parse as a `M.m` version number, so
        /// version `1.0` was assumed. The associated value is the raw attribute
        /// value.
        case malformedVersion(String)

        /// The container of a compressed document was missing, or didn’t lead to
        /// a score, so the archive’s only score was read instead. The associated
        /// value is the path of that score in the archive.
        case repairedContainer(String)

        /// The invalid value of an element was read as a valid one. The
        /// associated values are the element name, the raw value and the value
        /// it was read as.
        ///
        /// This happens to the `<kind>` of a chord: `minor-major` is read as
        /// `major-minor`, and any other invalid value as `other`.
        case replacedValue(String, String, String)
    }
}

// MARK: -

extension MXLParser.Diagnostic {

    // MARK: Public Instance Properties

    /// A human-readable description of this diagnostic.
    public var message: String {
        switch self {
        case .defaultedVersion:
            "No version attribute; document version is treated as 1.0"

        case let .droppedAttribute(name, rawValue):
            "Attribute ‘\(name)’ with the invalid value ‘\(rawValue)’ was dropped"

        case let .droppedElement(name, rawValue):
            rawValue.isEmpty
                ? "Empty element ‘\(name)’ was dropped"
                : "Element ‘\(name)’ with the invalid value ‘\(rawValue)’ was dropped"

        case let .droppedZeroDuration(name):
            "Element ‘\(name)’ with a duration of 0 was dropped"

        case let .ignoredAttribute(name):
            "Attribute ‘\(name)’ was ignored"

        case let .ignoredElement(name):
            "Element ‘\(name)’ was ignored"

        case let .malformedVersion(rawValue):
            "Malformed version attribute ‘\(rawValue)’; document version is treated as 1.0"

        case let .repairedContainer(path):
            "The archive’s container is missing or invalid; its only score, ‘\(path)’, was read"

        case let .replacedValue(name, rawValue, value):
            "Invalid value ‘\(rawValue)’ of element ‘\(name)’ was read as ‘\(value)’"
        }
    }
}

// MARK: - Equatable

extension MXLParser.Diagnostic: Equatable {
}

// MARK: - Sendable

extension MXLParser.Diagnostic: Sendable {
}
