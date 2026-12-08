// © 2026 John Gary Pusey (see LICENSE.md)

/// The metronome type represents metronome marks and other metric relationships. The beat-unit group and per-minute
/// element specify regular metronome marks. The metronome-note and metronome-relation elements allow for the
/// specification of metric modulations and other metric relationships, such as swing tempo marks where two eighths
/// are equated to a quarter note / eighth note triplet. Tied notes can be represented in both types of metronome
/// marks by using the beat-unit-tied and metronome-tied elements. The parentheses attribute indicates whether or not
/// to put the metronome mark in parentheses; its value is no if not specified. The print-object attribute is set to
/// no in cases where the metronome element represents a relationship or range that is not displayed in the music
/// notation.
///
/// Maps the MusicXML `<metronome>` element.
public struct MXLMetronome {

    // MARK: Public Initializers

    /// Creates a new `MXLMetronome`.
    ///
    /// - Parameter id:              The optional-unique-id attribute group allows an element to optionally specify an
    ///                              ID that is unique to the entire document. This attribute group is not used for a
    ///                              required id attribute, or for an id attribute that specifies an id reference.
    /// - Parameter content:         One of the alternatives for Metronome.
    /// - Parameter position:        For most elements, any program will compute a default x and y position. The
    ///                              position attributes let this be changed two ways.
    /// - Parameter font:            The font attribute group gathers together attributes for determining the font
    ///                              within a credit or direction. They are based on the text styles for Cascading Style
    ///                              Sheets. The font-family is a comma-separated list of font names. The font-style can
    ///                              be normal or italic. The font-size can be one of the CSS sizes or a numeric point
    ///                              size. The font-weight can be normal or bold. The default is application-dependent,
    ///                              but is a text font vs. a music font.
    /// - Parameter color:           The color attribute group indicates the color of an element.
    /// - Parameter halign:          In cases where text extends over more than one line, horizontal alignment and
    ///                              justify values can be different.
    /// - Parameter valign:          The valign attribute is used to indicate vertical alignment to the top, middle,
    ///                              bottom, or baseline of the text. Defaults are implementation-dependent.
    /// - Parameter printsObject:    A Boolean value indicating whether to print an object (e.g. a note or a rest).
    ///                              Defaults to `true` if not specified.
    /// - Parameter justify:         The justify attribute is used to indicate left, center, or right justification. The
    ///                              default value varies for different elements. For elements where the justify
    ///                              attribute is present but the halign attribute is not, the justify attribute
    ///                              indicates horizontal alignment as well as justification.
    /// - Parameter hasParentheses:  A Boolean value indicating whether to enclose the metronome mark in parentheses.
    ///                              Defaults to `false` if not specified.
    public init(id: String? = nil,
                content: Content,
                position: MXLPosition = MXLPosition(),
                font: MXLFont = MXLFont(),
                color: MXLColor? = nil,
                halign: MXLLeftCenterRight? = nil,
                valign: MXLValign? = nil,
                printsObject: Bool? = nil,
                justify: MXLLeftCenterRight? = nil,
                hasParentheses: Bool? = nil) {
        self.color = color
        self.content = content
        self.font = font
        self.halign = halign
        self.id = id
        self.justify = justify
        self.hasParentheses = hasParentheses ?? false
        self.position = position
        self.printsObject = printsObject
        self.valign = valign
    }

    // MARK: Public Instance Properties

    /// The color attribute group indicates the color of an element.
    public let color: MXLColor?

    /// One of the alternatives for Metronome.
    public let content: Content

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

    /// A Boolean value indicating whether to enclose the metronome mark in parentheses. Defaults to `false` if not
    /// specified.
    ///
    /// Maps to the MusicXML `parentheses` attribute.
    public let hasParentheses: Bool

    /// The optional-unique-id attribute group allows an element to optionally specify an ID that is unique to the
    /// entire document. This attribute group is not used for a required id attribute, or for an id attribute that
    /// specifies an id reference.
    ///
    /// Maps to the MusicXML `id` attribute.
    public let id: String?

    /// The justify attribute is used to indicate left, center, or right justification. The default value varies for
    /// different elements. For elements where the justify attribute is present but the halign attribute is not, the
    /// justify attribute indicates horizontal alignment as well as justification.
    ///
    /// Maps to the MusicXML `justify` attribute.
    public let justify: MXLLeftCenterRight?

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

    /// A Boolean value indicating whether to print an object (e.g. a note or a rest). Defaults to `true` if not
    /// specified.
    ///
    /// Maps to the MusicXML `print-object` attribute.
    public let printsObject: Bool?

    /// The valign attribute is used to indicate vertical alignment to the top, middle, bottom, or baseline of the
    /// text. Defaults are implementation-dependent.
    ///
    /// Maps to the MusicXML `valign` attribute.
    public let valign: MXLValign?
}

// MARK: - Equatable

extension MXLMetronome: Equatable {
}

// MARK: - Hashable

extension MXLMetronome: Hashable {
}

// MARK: - Sendable

extension MXLMetronome: Sendable {
}
