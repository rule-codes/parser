#if Machine
    import Cardinal
    import Parser
    import Testing

    private enum Fault: Swift::Error {
        case deep
    }

    @Suite
    struct `Parser.Machine.Limit Tests` {

        @Test
        func `a limit admits what fits below the depth, up to the largest height`() {
            var depth = Parser.Machine.Depth()
            let limit = Parser.Machine.Limit<Fault>(depth: 3) { .deep }
            let open = Parser.Machine.Limit<Fault>(depth: Cardinal(UInt.max)) { .deep }
            #expect(limit.admits(height: 3, at: depth))
            #expect(!limit.admits(height: 4, at: depth))
            #expect(open.admits(height: .max, at: depth))
            depth.descend()
            #expect(depth.count == 1)
            #expect(limit.admits(height: 2, at: depth))
            #expect(!limit.admits(height: 3, at: depth))
            #expect(!open.admits(height: .max, at: depth))
            depth.ascend()
            #expect(depth.count == 0)
        }
    }
#endif
