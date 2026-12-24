// © 2026 John Gary Pusey (see LICENSE.md)

/// The principal-voice type represents principal and secondary voices in a score, either for analysis or for
/// square bracket symbols that appear in a score. The element content is used for analysis and may be any text
/// value. The symbol attribute indicates the type of symbol used. When used for analysis separate from any
/// printed score markings, it should be set to none. Otherwise if the type is stop it should be set to plain.
///
/// Maps the MusicXML `<principal-voice>` element.
public struct MXLPrincipalVoice {

    // MARK: Public Initializers

    /// Creates a new `MXLPrincipalVoice`.
    ///
    /// - Parameter id:        The optional-unique-id attribute group allows an element to optionally specify an ID that
    ///                        is unique to the entire document. This attribute group is not used for a required id
    ///                        attribute, or for an id attribute that specifies an id reference.
    /// - Parameter value:     The value of this element.
    /// - Parameter kind:      The part of the principal voice marking that this element marks: the start or the stop.
    /// - Parameter symbol:    The type of symbol used to indicate the principal or secondary voice.
    /// - Parameter position:  For most elements, any program will compute a default x and y position. The position
    ///                        attributes let this be changed two ways.
    /// - Parameter font:      The font attribute group gathers together attributes for determining the font within a
    ///                        credit or direction. They are based on the text styles for Cascading Style Sheets. The
    ///                        font-family is a comma-separated list of font names. The font-style can be normal or
    ///                        italic. The font-size can be one of the CSS sizes or a numeric point size. The
    ///                        font-weight can be normal or bold. The default is application-dependent, but is a text
    ///                        font vs. a music font.
    /// - Parameter color:     The color attribute group indicates the color of an element.
    /// - Parameter halign:    In cases where text extends over more than one line, horizontal alignment and justify
    ///                        values can be different.
    /// - Parameter valign:    The valign attribute is used to indicate vertical alignment to the top, middle, bottom,
    ///                        or baseline of the text. Defaults are implementation-dependent.
    public init(id: String? = nil,
                value: String,
                kind: MXLStartStop,
                symbol: Symbol,
                position: MXLPosition = MXLPosition(),
                font: MXLFont = MXLFont(),
                color: MXLColor? = nil,
                halign: MXLLeftCenterRight? = nil,
                valign: MXLValign? = nil) {
        self.color = color
        self.font = font
        self.halign = halign
        self.id = id
        self.position = position
        self.symbol = symbol
        self.valign = valign
        self.kind = kind
        self.value = value
    }

    // MARK: Public Instance Properties

    /// The color attribute group indicates the color of an element.
    public let color: MXLColor?

    /// The font attribute group gathers together attributes for determining the font within a credit or direction. They
    /// are based on the text styles for Cascading Style Sheets. The font-family is a comma-separated list of font
    /// names. The font-style can be normal or italic. The font-size can be one of the CSS sizes or a numeric point
    /// size. The font-weight can be normal or bold. The default is application-dependent, but is a text font vs. a
    /// music font.
    public let font: MXLFont

    /// In cases where text extends over more than one line, horizontal alignment and justify values can be different.
    /// The most typical case is for credits, such as:
    ///
    /// ```
    /// Words and music
    /// by Pat Songwriter
    /// ```
    ///
    /// Typically this type of credit is aligned to the right, so that the position information refers to the
    /// right-most part of the text. But in this example, the text is center-justified, not right-justified.
    ///
    /// The halign attribute is used in these situations. If it is not present, its value is the same as for the
    /// justify attribute. For elements where a justify attribute is not allowed, the default is
    /// implementation-dependent.
    ///
    /// Maps to the MusicXML `halign` attribute.
    public let halign: MXLLeftCenterRight?

    /// The optional-unique-id attribute group allows an element to optionally specify an ID that is unique to the
    /// entire document. This attribute group is not used for a required id attribute, or for an id attribute that
    /// specifies an id reference.
    ///
    /// Maps to the MusicXML `id` attribute.
    public let id: String?

    /// The part of the principal voice marking that this element marks: the start or the stop.
    ///
    /// Maps to the MusicXML `type` attribute.
    public let kind: MXLStartStop

    /// For most elements, any program will compute a default x and y position. The position attributes let this be
    /// changed two ways.
    ///
    /// The default-x and default-y attributes change the computation of the default position. For most elements, the
    /// origin is changed relative to the left-hand side of the note or the musical position within the bar (x) and
    /// the top line of the staff (y).
    ///
    /// For the following elements, the default-x value changes the origin relative to the start of the current
    /// measure:
    ///
    /// - note
    /// - figured-bass
    /// - harmony
    /// - link
    /// - directive
    /// - measure-numbering
    /// - all descendants of the part-list element
    /// - all children of the direction-type element
    ///
    /// This origin is from the start of the entire measure, at either the left barline or the start of the system.
    ///
    /// When the default-x attribute is used within a child element of the part-name-display,
    /// part-abbreviation-display, group-name-display, or group-abbreviation-display elements, it changes the origin
    /// relative to the start of the first measure on the system. These values are used when the current measure or a
    /// succeeding measure starts a new system. The same change of origin is used for the group-symbol element.
    ///
    /// For the note, figured-bass, and harmony elements, the default-x value is considered to have adjusted the
    /// musical position within the bar for its descendant elements.
    ///
    /// Since the credit-words and credit-image elements are not related to a measure, in these cases the default-x
    /// and default-y attributes adjust the origin relative to the bottom left-hand corner of the specified page.
    ///
    /// The relative-x and relative-y attributes change the position relative to the default position, either as
    /// computed by the individual program, or as overridden by the default-x and default-y attributes.
    ///
    /// Positive x is right, negative x is left; positive y is up, negative y is down. All units are in tenths of
    /// interline space. For stems, positive relative-y lengthens a stem while negative relative-y shortens it.
    ///
    /// The default-x and default-y position attributes provide higher-resolution positioning data than related
    /// features such as the placement attribute and the offset element. Applications reading a MusicXML file that can
    /// understand both features should generally rely on the default-x and default-y attributes for their greater
    /// accuracy. For the relative-x and relative-y attributes, the offset element, placement attribute, and directive
    /// attribute provide context for the relative position information, so the two features should be interpreted
    /// together.
    ///
    /// As elsewhere in the MusicXML format, tenths are the global tenths defined by the scaling element, not the
    /// local tenths of a staff resized by the staff-size element.
    public let position: MXLPosition

    /// The type of symbol used to indicate the principal or secondary voice.
    ///
    /// Maps to the MusicXML `symbol` attribute.
    public let symbol: Symbol

    /// The valign attribute is used to indicate vertical alignment to the top, middle, bottom, or baseline of the
    /// text. Defaults are implementation-dependent.
    ///
    /// Maps to the MusicXML `valign` attribute.
    public let valign: MXLValign?

    /// The value of this element.
    public let value: String
}

// MARK: - Equatable

extension MXLPrincipalVoice: Equatable {
}

// MARK: - Hashable

extension MXLPrincipalVoice: Hashable {
}

// MARK: - Sendable

extension MXLPrincipalVoice: Sendable {
}
