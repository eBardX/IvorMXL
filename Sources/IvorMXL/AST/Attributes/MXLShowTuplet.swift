// © 2026 John Gary Pusey (see LICENSE.md)

/// The show-tuplet type indicates whether to show a part of a tuplet relating to the tuplet-actual element, both
/// the tuplet-actual and tuplet-normal elements, or neither.
public enum MXLShowTuplet {

    /// The tuplet-actual element only.
    case actual

    /// Both the tuplet-actual and tuplet-normal elements.
    case both

    /// Neither the tuplet-actual nor the tuplet-normal element.
    case neither
}

// MARK: - Equatable

extension MXLShowTuplet: Equatable {
}

// MARK: - Hashable

extension MXLShowTuplet: Hashable {
}

// MARK: - Sendable

extension MXLShowTuplet: Sendable {
}
