// © 2026 John Gary Pusey (see LICENSE.md)

/// The mordent type represents both the mordent sign with the vertical line and the inverted-mordent sign without
/// the line. The long attribute is “no” by default. The approach and departure attributes are used for compound
/// ornaments, indicating how the beginning and ending of the ornament look relative to the main part of the
/// mordent.
///
/// Maps the MusicXML `<inverted-mordent>` and `<mordent>` elements.
public struct MXLMordent {

    // MARK: Public Initializers

    /// Creates a new `MXLMordent`.
    ///
    /// - Parameter position:    For most elements, any program will compute a default x and y position. The position
    ///                          attributes let this be changed two ways.
    /// - Parameter font:        The font attribute group gathers together attributes for determining the font within a
    ///                          credit or direction. They are based on the text styles for Cascading Style Sheets. The
    ///                          font-family is a comma-separated list of font names. The font-style can be normal or
    ///                          italic. The font-size can be one of the CSS sizes or a numeric point size. The
    ///                          font-weight can be normal or bold. The default is application-dependent, but is a text
    ///                          font vs. a music font.
    /// - Parameter color:       The color attribute group indicates the color of an element.
    /// - Parameter placement:   The placement attribute indicates whether something is above or below another element,
    ///                          such as a note or a notation.
    /// - Parameter trillSound:  The trill-sound attribute group includes attributes used to guide the sound of
    ///                          trills, mordents, turns, shakes, and wavy lines.
    /// - Parameter isLong:      A Boolean value indicating whether this is a long mordent or inverted-mordent sign.
    ///                          Defaults to `false` if not specified.
    /// - Parameter approach:    The approach and departure attributes are used for compound ornaments, indicating how
    ///                          the beginning and ending of the ornament look relative to the main part of the mordent.
    /// - Parameter departure:   The approach and departure attributes are used for compound ornaments, indicating how
    ///                          the beginning and ending of the ornament look relative to the main part of the mordent.
    public init(position: MXLPosition = MXLPosition(),
                font: MXLFont = MXLFont(),
                color: MXLColor? = nil,
                placement: MXLAboveBelow? = nil,
                trillSound: MXLTrillSound = MXLTrillSound(),
                isLong: Bool? = nil,
                approach: MXLAboveBelow? = nil,
                departure: MXLAboveBelow? = nil) {
        self.approach = approach
        self.color = color
        self.departure = departure
        self.font = font
        self.isLong = isLong ?? false
        self.placement = placement
        self.position = position
        self.trillSound = trillSound
    }

    // MARK: Public Instance Properties

    /// The approach and departure attributes are used for compound ornaments, indicating how the beginning and
    /// ending of the ornament look relative to the main part of the mordent.
    ///
    /// Maps to the MusicXML `approach` attribute.
    public let approach: MXLAboveBelow?

    /// The color attribute group indicates the color of an element.
    public let color: MXLColor?

    /// The approach and departure attributes are used for compound ornaments, indicating how the beginning and
    /// ending of the ornament look relative to the main part of the mordent.
    ///
    /// Maps to the MusicXML `departure` attribute.
    public let departure: MXLAboveBelow?

    /// The font attribute group gathers together attributes for determining the font within a credit or direction. They
    /// are based on the text styles for Cascading Style Sheets. The font-family is a comma-separated list of font
    /// names. The font-style can be normal or italic. The font-size can be one of the CSS sizes or a numeric point
    /// size. The font-weight can be normal or bold. The default is application-dependent, but is a text font vs. a
    /// music font.
    public let font: MXLFont

    /// A Boolean value indicating whether this is a long mordent or inverted-mordent sign. Defaults to `false` if
    /// not specified.
    ///
    /// Maps to the MusicXML `long` attribute.
    public let isLong: Bool

    /// The placement attribute indicates whether something is above or below another element, such as a note or a
    /// notation.
    ///
    /// Maps to the MusicXML `placement` attribute.
    public let placement: MXLAboveBelow?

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

    /// The trill-sound attribute group includes attributes used to guide the sound of trills, mordents, turns,
    /// shakes, and wavy lines. The default choices are:
    ///
    /// - start-note = “upper”
    /// - trill-step = “whole”
    /// - two-note-turn = “none”
    /// - accelerate = “no”
    /// - beats = “4”
    ///
    /// Second-beat and last-beat are percentages for landing on the indicated beat, with defaults of 25 and 75
    /// respectively.
    ///
    /// For mordent and inverted-mordent elements, the defaults are different:
    ///
    /// The default start-note is “main”, not “upper”. The default for beats is “3”, not “4”. The default for
    /// second-beat is “12”, not “25”. The default for last-beat is “24”, not “75”.
    public let trillSound: MXLTrillSound
}

// MARK: - Equatable

extension MXLMordent: Equatable {
}

// MARK: - Hashable

extension MXLMordent: Hashable {
}

// MARK: - Sendable

extension MXLMordent: Sendable {
}
