// © 2026 John Gary Pusey (see LICENSE.md)

internal import XestiXML

extension MXLParser {

    // MARK: Internal Nested Types

    // An XML node that notes which of its attributes and child elements the
    // parser reads, so that whatever is left at the end can be reported as
    // ignored. It also keeps the diagnostics for whatever the parser repairs in
    // it, to be reported then too.
    internal final class Node {

        // MARK: Internal Initializers

        internal init(_ base: BaseNode) {
            self.base = base
            self.children = base.children?.map { Node($0) }
        }

        // MARK: Internal Instance Properties

        internal let base: BaseNode
        internal let children: [Node]?

        // MARK: Private Instance Properties

        private var isRead = false
        private var readAttributes: Set<MXLAttributeName> = []
        private var repairs: [MXLParser.Diagnostic] = []
    }
}

// MARK: -

extension MXLParser.Node {

    // MARK: Internal Type Aliases

    internal typealias Error = MXLParser.BaseNode.Error

    // MARK: Internal Instance Properties

    internal var element: MXLElementName? {
        base.element
    }

    internal var name: String? {
        base.name
    }

    internal var value: String? {
        isRead = true

        return base.value
    }

    // MARK: Internal Instance Methods

    internal func allChildElements(_ elem: MXLElementName) -> [MXLParser.Node] {
        allChildElements([elem])
    }

    internal func allChildElements(_ elems: [MXLElementName]) -> [MXLParser.Node] {
        let nodes = children?.filter { $0.isElement(elems) } ?? []

        nodes.forEach { $0.isRead = true }

        return nodes
    }

    internal func expectElement(_ elem: MXLElementName) throws(Error) {
        try base.expectElement(elem)
    }

    internal func expectElement(_ elems: [MXLElementName]) throws(Error) {
        try base.expectElement(elems)
    }

    internal func firstChildElement(_ elems: [MXLElementName]) -> MXLParser.Node? {
        let node = children?.first { $0.isElement(elems) }

        node?.isRead = true

        return node
    }

    internal func hasChildElement(_ elem: MXLElementName) -> Bool {
        hasChildElement([elem])
    }

    internal func hasChildElement(_ elems: [MXLElementName]) -> Bool {
        firstChildElement(elems) != nil
    }

    internal func isElement(_ elem: MXLElementName) -> Bool {
        base.isElement(elem)
    }

    internal func isElement(_ elems: [MXLElementName]) -> Bool {
        base.isElement(elems)
    }

    // Counts everything in this node as read, for a node that is dropped
    // whole and reported in its own right.
    internal func markAllRead() {
        isRead = true
        readAttributes.formUnion((base.attributes ?? [:]).keys)
        children?.forEach { $0.markAllRead() }
    }

    // Keeps the diagnostic for a repair to this node. A node can be parsed more
    // than once, so a repeat of the same repair is dropped.
    internal func noteRepair(_ diagnostic: MXLParser.Diagnostic) {
        if !repairs.contains(diagnostic) {
            repairs.append(diagnostic)
        }
    }

    internal func optionalChildElement<T>(_ elem: MXLElementName,
                                          _ transform: (MXLParser.Node) throws -> T) throws -> T? {
        try optionalChildElement([elem], transform)
    }

    internal func optionalChildElement<T>(_ elems: [MXLElementName],
                                          _ transform: (MXLParser.Node) throws -> T) throws -> T? {
        try firstChildElement(elems).map(transform)
    }

    internal func optionalChildElements<T>(_ elem: MXLElementName,
                                           _ transform: (MXLParser.Node) throws -> T) throws -> [T] {
        try optionalChildElements([elem], transform)
    }

    internal func optionalChildElements<T>(_ elems: [MXLElementName],
                                           _ transform: (MXLParser.Node) throws -> T) throws -> [T] {
        try allChildElements(elems).map(transform)
    }

    internal func optionalValue<T>(_ validate: (String) -> T? = { $0 }) throws(Error) -> T? {
        isRead = true

        return try base.optionalValue(validate)
    }

    // Reports each repair, and each attribute and child element that was never
    // read, in document order except that a node's repairs come first, then its
    // unread attributes, which have no order, sorted by name. The contents of
    // an unread element are not reported separately.
    internal func report(_ diagnostics: inout [MXLParser.Diagnostic]) {
        diagnostics += repairs

        let unreadAttributes = (base.attributes ?? [:]).keys.filter { !readAttributes.contains($0) }

        diagnostics += unreadAttributes.map(\.stringValue).sorted().map { .ignoredAttribute($0) }

        for child in children ?? [] {
            guard let element = child.element
            else { continue }

            if child.isRead {
                child.report(&diagnostics)
            } else {
                diagnostics.append(.ignoredElement(element.stringValue))
            }
        }
    }

    internal func requiredChildElement<T>(_ elem: MXLElementName,
                                          _ transform: (MXLParser.Node) throws -> T) throws -> T {
        try requiredChildElement([elem], transform)
    }

    internal func requiredChildElement<T>(_ elems: [MXLElementName],
                                          _ transform: (MXLParser.Node) throws -> T) throws -> T {
        guard let node = firstChildElement(elems)
        else { throw _missingChildElement(elems) }

        return try transform(node)
    }

    internal func requiredChildElements<T>(_ elem: MXLElementName,
                                           _ transform: (MXLParser.Node) throws -> T) throws -> [T] {
        try requiredChildElements([elem], transform)
    }

    internal func requiredChildElements<T>(_ elems: [MXLElementName],
                                           _ transform: (MXLParser.Node) throws -> T) throws -> [T] {
        let nodes = allChildElements(elems)

        guard !nodes.isEmpty
        else { throw _missingChildElement(elems) }

        return try nodes.map(transform)
    }

    internal func requiredValue<T>(_ validate: (String) -> T? = { $0 }) throws(Error) -> T {
        isRead = true

        return try base.requiredValue(validate)
    }

    internal func unexpectedElement(_ elem: MXLElementName) throws(Error) -> Never {
        try base.unexpectedElement(elem)
    }

    internal func unexpectedElement(_ elems: [MXLElementName]) throws(Error) -> Never {
        try base.unexpectedElement(elems)
    }

    internal func unexpectedRootElement() throws(Error) -> Never {
        try base.unexpectedRootElement()
    }

    // The value of an attribute that's worth less than the document: an
    // invalid value is dropped and noted as a repair.
    internal func valueOfDroppableAttribute<T>(_ attr: MXLAttributeName,
                                               _ validate: (String) -> T?) -> T? {
        readAttributes.insert(attr)

        guard let rawValue = base.attributes?[attr]
        else { return nil }

        guard let value = try? base.valueOfOptionalAttribute(attr, validate)
        else {
            noteRepair(.droppedAttribute(attr.stringValue, rawValue))

            return nil
        }

        return value
    }

    internal func valueOfOptionalAttribute<T>(_ attr: MXLAttributeName,
                                              _ validate: (String) -> T? = { $0 }) throws(Error) -> T? {
        readAttributes.insert(attr)

        return try base.valueOfOptionalAttribute(attr, validate)
    }

    internal func valueOfOptionalChildElement<T>(_ elem: MXLElementName,
                                                 _ validate: (String) -> T? = { $0 }) throws(Error) -> T? {
        _ = firstChildElement([elem])

        return try base.valueOfOptionalChildElement(elem, validate)
    }

    internal func valueOfRequiredAttribute<T>(_ attr: MXLAttributeName,
                                              _ validate: (String) -> T? = { $0 }) throws(Error) -> T {
        readAttributes.insert(attr)

        return try base.valueOfRequiredAttribute(attr, validate)
    }

    internal func valueOfRequiredChildElement<T>(_ elem: MXLElementName,
                                                 _ validate: (String) -> T? = { $0 }) throws(Error) -> T {
        _ = firstChildElement([elem])

        return try base.valueOfRequiredChildElement(elem, validate)
    }

    // MARK: Private Instance Methods

    private func _missingChildElement(_ elems: [MXLElementName]) -> Error {
        guard let name
        else { return .internalFailure }

        return .missingRequiredChildElement(name, elems.map { $0.name })
    }
}
