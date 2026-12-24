// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import XestiXML

extension MXLParser.Node {

    // MARK: Internal Instance Properties

    internal var attributes: [MXLAttributeName: String]? {
        base.attributes
    }

    // MARK: Internal Instance Methods

    internal func firstChildElement(_ elem: MXLElementName) -> MXLParser.Node? {
        firstChildElement([elem])
    }
}
