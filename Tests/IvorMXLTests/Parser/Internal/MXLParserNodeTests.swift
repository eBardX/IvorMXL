// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing
import XestiXML

struct MXLParserNodeTests {
}

// MARK: -

extension MXLParserNodeTests {
    @Test
    func allChildElements_keepsDocumentOrder() throws {
        let node = try node("<pitch><step>C</step><alter>1</alter><octave>4</octave></pitch>")

        #expect(node.allChildElements([.octave, .step]).map(\.element) == [.step, .octave])
        #expect(node.allChildElements(.alter).map(\.value) == ["1"])
        #expect(node.allChildElements(.voice).isEmpty)
    }

    @Test
    func expectElement_acceptsMatchingElement() throws {
        let node = try node("<pitch/>")

        try node.expectElement(.pitch)
        try node.expectElement([.pitch, .rest])
    }

    @Test
    func expectElement_otherElementThrows() throws {
        let node = try node("<pitch/>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.expectElement(.rest)
        }
        #expect(throws: MXLParser.Node.Error.self) {
            try node.expectElement([.rest, .unpitched])
        }
    }

    @Test
    func firstChildElement() throws {
        let node = try node("<note><dot/><voice>1</voice><voice>2</voice></note>")

        #expect(node.firstChildElement([.voice])?.value == "1")
        #expect(node.firstChildElement([.staff]) == nil)
    }

    @Test
    func hasChildElement() throws {
        let node = try node("<note><voice>1</voice></note>")

        #expect(node.hasChildElement(.voice))
        #expect(node.hasChildElement([.staff, .voice]))
        #expect(!node.hasChildElement(.staff))
    }

    @Test
    func isElement() throws {
        let node = try node("<pitch/>")

        #expect(node.isElement(.pitch))
        #expect(node.isElement([.pitch, .rest]))
        #expect(!node.isElement(.rest))
    }

    @Test
    func markAllRead_silencesWholeSubtree() throws {
        let node = try node(#"<note id="n1"><pitch color="red"><step>C</step></pitch></note>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        node.markAllRead()
        node.report(&diagnostics)

        #expect(diagnostics.isEmpty)
    }

    @Test
    func noteRepair_dropsRepeats() throws {
        let node = try node("<kind/>")
        var diagnostics: [MXLParser.Diagnostic] = []

        node.noteRepair(.droppedElement("kind", "x"))
        node.noteRepair(.droppedElement("kind", "x"))
        node.noteRepair(.droppedElement("kind", "y"))
        node.report(&diagnostics)

        #expect(diagnostics == [.droppedElement("kind", "x"), .droppedElement("kind", "y")])
    }

    @Test
    func optionalChildElement() throws {
        let node = try node("<note><voice>1</voice></note>")

        #expect(try node.optionalChildElement(.voice) { $0.value } == "1")
        #expect(try node.optionalChildElement(.staff) { $0.value } == nil)
    }

    @Test
    func optionalChildElements() throws {
        let node = try node("<note><voice>1</voice><voice>2</voice></note>")

        #expect(try node.optionalChildElements(.voice) { $0.value } == ["1", "2"])
        #expect(try node.optionalChildElements(.staff) { $0.value }.isEmpty)
    }

    @Test
    func optionalValue_invalidValueThrows() throws {
        let node = try node("<octave>four</octave>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.optionalValue { Int($0) }
        }
    }

    @Test
    func optionalValue_validValue() throws {
        #expect(try node("<octave>4</octave>").optionalValue { Int($0) } == 4)
        #expect(try node("<octave>4</octave>").optionalValue() == "4")
    }

    @Test
    func report_omitsContentsOfUnreadElement() throws {
        let node = try node(#"<note><pitch color="red"><step>C</step></pitch></note>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        node.report(&diagnostics)

        #expect(diagnostics == [.ignoredElement("pitch")])
    }

    @Test
    func report_omitsWhateverWasRead() throws {
        let node = try node(#"<note id="n1" color="red"><voice>1</voice><staff>1</staff></note>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        _ = try node.valueOfOptionalAttribute(.id)
        _ = try node.valueOfOptionalChildElement(.voice)
        node.report(&diagnostics)

        #expect(diagnostics == [.ignoredAttribute("color"), .ignoredElement("staff")])
    }

    @Test
    func report_putsRepairsFirst() throws {
        let node = try node(#"<note attack="1"><voice>1</voice><dot/></note>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        node.firstChildElement(.voice)?.noteRepair(.droppedElement("voice", "1"))
        node.noteRepair(.droppedAttribute("color", "red"))
        node.report(&diagnostics)

        #expect(diagnostics == [.droppedAttribute("color", "red"),
                                .ignoredAttribute("attack"),
                                .droppedElement("voice", "1"),
                                .ignoredElement("dot")])
    }

    @Test
    func report_sortsAttributesBeforeElements() throws {
        let node = try node(#"<note id="n1" color="red" attack="1"><voice>1</voice><dot/></note>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        node.report(&diagnostics)

        #expect(diagnostics == [.ignoredAttribute("attack"),
                                .ignoredAttribute("color"),
                                .ignoredAttribute("id"),
                                .ignoredElement("voice"),
                                .ignoredElement("dot")])
    }

    @Test
    func requiredChildElement_missingThrows() throws {
        let node = try node("<note/>")

        #expect {
            try node.requiredChildElement(.voice) { $0.value }
        } throws: { error in
            guard case let .missingRequiredChildElement(parent, names) = error as? MXLParser.Node.Error
            else { return false }

            return parent == "note" && names == ["voice"]
        }
    }

    @Test
    func requiredChildElement_present() throws {
        let node = try node("<note><voice>1</voice></note>")

        #expect(try node.requiredChildElement(.voice) { $0.value } == "1")
    }

    @Test
    func requiredChildElements_missingThrows() throws {
        let node = try node("<note/>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.requiredChildElements(.voice) { $0.value }
        }
    }

    @Test
    func requiredChildElements_present() throws {
        let node = try node("<note><voice>1</voice><voice>2</voice></note>")

        #expect(try node.requiredChildElements(.voice) { $0.value } == ["1", "2"])
    }

    @Test
    func requiredValue_invalidValueThrows() throws {
        let node = try node("<octave>four</octave>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.requiredValue { Int($0) }
        }
    }

    @Test
    func requiredValue_validValue() throws {
        #expect(try node("<octave>4</octave>").requiredValue { Int($0) } == 4)
        #expect(try node("<octave>4</octave>").requiredValue() == "4")
    }

    @Test
    func unexpectedElement_throws() throws {
        let node = try node("<pitch/>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.unexpectedElement(.rest)
        }
        #expect(throws: MXLParser.Node.Error.self) {
            try node.unexpectedElement([.rest, .unpitched])
        }
    }

    @Test
    func unexpectedRootElement_throws() throws {
        let node = try node("<pitch/>")

        #expect(throws: MXLParser.Node.Error.self) {
            try node.unexpectedRootElement()
        }
    }

    @Test
    func valueOfDroppableAttribute() throws {
        let node = try node(#"<note dynamics="80"/>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        #expect(node.valueOfDroppableAttribute(.dynamics) { Int($0) } == 80)
        #expect(node.valueOfDroppableAttribute(.attack) { Int($0) } == nil)

        node.report(&diagnostics)

        #expect(diagnostics.isEmpty)
    }

    @Test
    func valueOfDroppableAttribute_invalidIsReported() throws {
        let node = try node(#"<note dynamics="loud"/>"#)
        var diagnostics: [MXLParser.Diagnostic] = []

        #expect(node.valueOfDroppableAttribute(.dynamics) { Int($0) } == nil)

        node.report(&diagnostics)

        #expect(diagnostics == [.droppedAttribute("dynamics", "loud")])
    }

    @Test
    func valueOfOptionalAttribute() throws {
        let node = try node(#"<note dynamics="80"/>"#)

        #expect(try node.valueOfOptionalAttribute(.dynamics) { Int($0) } == 80)
        #expect(try node.valueOfOptionalAttribute(.attack) == nil)
    }

    @Test
    func valueOfOptionalAttribute_invalidValueThrows() throws {
        let node = try node(#"<note dynamics="loud"/>"#)

        #expect(throws: MXLParser.Node.Error.self) {
            try node.valueOfOptionalAttribute(.dynamics) { Int($0) }
        }
    }

    @Test
    func valueOfOptionalChildElement() throws {
        let node = try node("<note><voice>1</voice></note>")

        #expect(try node.valueOfOptionalChildElement(.voice) == "1")
        #expect(try node.valueOfOptionalChildElement(.staff) == nil)
    }

    @Test
    func valueOfRequiredAttribute() throws {
        let node = try node(#"<part id="P1"/>"#)

        #expect(try node.valueOfRequiredAttribute(.id) == "P1")
        #expect(throws: MXLParser.Node.Error.self) {
            try node.valueOfRequiredAttribute(.number)
        }
    }

    @Test
    func valueOfRequiredChildElement() throws {
        let node = try node("<note><voice>1</voice></note>")

        #expect(try node.valueOfRequiredChildElement(.voice) == "1")
        #expect(throws: MXLParser.Node.Error.self) {
            try node.valueOfRequiredChildElement(.staff)
        }
    }
}
