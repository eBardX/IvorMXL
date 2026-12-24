// © 2026 John Gary Pusey (see LICENSE.md)

extension MXLDirection.Kind.Content {

    /// One piece of a text direction, which may mix words and musical symbols.
    public enum Words {
        /// The symbol element specifies a musical symbol using a canonical SMuFL glyph name. It is used when an
        /// occasional musical symbol is interspersed into text. It should not be used in place of semantic markup, such
        /// as metronome marks that mix text and symbols. Left justification is used if not specified. Enclosure is none
        /// if not specified.
        case symbol(MXLFormattedSymbolID)

        /// The words element specifies a standard text direction. The enclosure is none if not specified. The language
        /// is Italian (“it”) if not specified. Left justification is used if not specified.
        case words(MXLFormattedTextID)
    }
}

// MARK: - Equatable

extension MXLDirection.Kind.Content.Words: Equatable {
}

// MARK: - Hashable

extension MXLDirection.Kind.Content.Words: Hashable {
}

// MARK: - Sendable

extension MXLDirection.Kind.Content.Words: Sendable {
}
