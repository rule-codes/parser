#if Map
    import Compiler_Test_Support
    import Parser
    import Testing

    enum `Map.Flat Compiler Tests` {}

    extension `Map.Flat Compiler Tests` {
        @Suite
        private struct `Map.Flat parser compiler contracts` {

            @Test(arguments: ["Consumed Direct Flat Map Upstream.swift", "Consumed Fluent Flat Map Upstream.swift"])
            func `transferring an upstream owner prevents its reuse`(_ fixture: String) throws {
                let diagnostic = try Compiler.emissionFailure(named: fixture, in: "Map.Flat")
                #expect(diagnostic.contains("'upstream' used after consume"))
            }

            @Test
            func `flat map results must remain escapable`() throws {
                let diagnostic = try Compiler.emissionFailure(named: "Nonescapable Flat Map Result.swift", in: "Map.Flat")
                #expect(diagnostic.contains("'Scoped' conform to 'Escapable'"))
            }

            @Test
            func `a flat map with a noncopyable stored upstream cannot be copied`() throws {
                let diagnostic = try Compiler.emissionFailure(named: "Noncopyable Flat Map Copyability.swift", in: "Map.Flat")
                #expect(diagnostic.contains("requireCopyable"))
                #expect(diagnostic.contains("'Owned' conform to 'Copyable'"))
            }
        }
    }
#endif
