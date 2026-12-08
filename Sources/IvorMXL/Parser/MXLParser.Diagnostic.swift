// © 2026 John Gary Pusey (see LICENSE.md)

extension MXLParser {

    /// A note about something the parser accepted but considered worth
    /// reporting.
    ///
    /// A diagnostic never means the parser recovered from an error. Malformed
    /// input throws ``MXLParser/Error``; a diagnostic accompanies a document
    /// that parsed successfully and describes something a caller may want to
    /// know about, such as a defaulted document version.
    public enum Diagnostic {

        /// The document carried no `version` attribute, so version `1.0` was
        /// assumed.
        ///
        /// This is routine rather than anomalous for older documents: the
        /// `version` attribute does not exist before MusicXML 2.0, so every
        /// conforming 1.0 and 1.1 document produces this diagnostic, and `1.0`
        /// is the schema’s own default.
        case defaultedVersion

        /// An attribute superseded by a later schema. The associated value is
        /// the attribute name.
        ///
        /// The parser does not currently report this case; it accepts
        /// deprecated attributes without a diagnostic. They are
        /// `bezier-offset`, `bezier-offset2`, `color`, `elevation`,
        /// `font-family`, `font-size`, `font-style`, `font-weight`, `justify`,
        /// `pan`, `repeater`, and `staff-spacing`, each only on certain
        /// elements.
        case deprecatedAttribute(String)

        /// An element superseded by a later schema. The associated value is the
        /// element name.
        ///
        /// The parser does not currently report this case; it accepts the
        /// deprecated elements, `directive` and `function`, without a
        /// diagnostic.
        case deprecatedElement(String)

        /// A `<forward>` or `<backup>` element with a duration of 0 was
        /// dropped. The associated value is the element name.
        ///
        /// MusicXML types the duration as `positive-divisions`, so 0 is
        /// invalid, but old Finale exports (MusicXML 0.6a) write zero-length
        /// forwards after a voice’s last note. Such an element moves nothing,
        /// so dropping it changes no timing.
        case droppedZeroDuration(String)

        /// An attribute that is not modeled by the AST. The associated value is
        /// the attribute name.
        ///
        /// The parser does not currently report this case; it drops unmodeled
        /// attributes without a diagnostic.
        case ignoredAttribute(String)

        /// An element that is not modeled by the AST. The associated value is
        /// the element name.
        ///
        /// The parser does not currently report this case; it drops unmodeled
        /// elements without a diagnostic.
        case ignoredElement(String)

        /// The `version` attribute did not parse as a `M.m` version number, so
        /// version `1.0` was assumed. The associated value is the raw attribute
        /// value.
        case malformedVersion(String)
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

        case let .deprecatedAttribute(name):
            "Deprecated attribute ‘\(name)’ accepted unchanged"

        case let .deprecatedElement(name):
            "Deprecated element ‘\(name)’ accepted unchanged"

        case let .droppedZeroDuration(name):
            "Element ‘\(name)’ with a duration of 0 was dropped"

        case let .ignoredAttribute(name):
            "Attribute ‘\(name)’ is not modelled and was ignored"

        case let .ignoredElement(name):
            "Element ‘\(name)’ is not modelled and was ignored"

        case let .malformedVersion(rawValue):
            "Malformed version attribute ‘\(rawValue)’; document version is treated as 1.0"
        }
    }
}

// MARK: - Equatable

extension MXLParser.Diagnostic: Equatable {
}

// MARK: - Sendable

extension MXLParser.Diagnostic: Sendable {
}
