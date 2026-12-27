#if Machine
    import Parser
    import Testing

    @Suite
    struct `Parser.Machine.Observation Tests` {

        @Test
        func `an observation grows to the furthest reach and the largest height`() {
            var observed = Parser.Machine.Observation(reach: 2)
            observed.absorb(reach: 5, height: 3)
            #expect(observed.reach == 5)
            #expect(observed.height == 3)
            observed.absorb(reach: 4, height: 1)
            observed.ascend()
            #expect(observed.reach == 5)
            #expect(observed.height == 4)
            observed.height = .max
            observed.ascend()
            #expect(observed.height == .max)
            observed.absorb(reach: nil, height: nil)
            observed.absorb(reach: 9, height: 9)
            observed.ascend()
            #expect(observed.reach == nil)
            #expect(observed.height == nil)
        }
    }
#endif
