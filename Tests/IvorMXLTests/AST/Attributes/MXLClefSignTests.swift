// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorMXL
import Testing

struct MXLClefSignTests {
}

// MARK: -

extension MXLClefSignTests {
    @Test
    func equality() {
        #expect(MXLClef.Sign.g == .g)
        #expect(MXLClef.Sign.tab == .tab)
    }

    @Test
    func hashable() {
        let values: Set<MXLClef.Sign> = [.c, .c, .f, .g, .invisible, .jianpu, .percussion, .tab]

        #expect(values.count == 7)
    }

    @Test
    func inequality() {
        #expect(MXLClef.Sign.g != .f)
    }
}
