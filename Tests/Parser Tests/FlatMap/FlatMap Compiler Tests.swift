#if FlatMap
    import Compiler_Test_Support
    import Parser
    import Testing

    enum `FlatMap Compiler Tests` {}

    extension `FlatMap Compiler Tests` {
        @Suite
        private struct `FlatMap parser compiler contracts` {

            @Test(arguments: ["Consumed Direct Flat Map Upstream.swift", "Consumed Fluent Flat Map Upstream.swift"])
            func `transferring an upstream owner prevents its reuse`(_ fixture: String) throws {
                let diagnostic = try Compiler.emissionFailure(named: fixture, in: "FlatMap")
                #expect(diagnostic.contains("'upstream' used after consume"))
            }

            @Test
            func `flat map results must remain escapable`() throws {
                let diagnostic = try Compiler.emissionFailure(named: "Nonescapable Flat Map Result.swift", in: "FlatMap")
                #expect(diagnostic.contains("'Scoped' conform to 'Escapable'"))
            }

            @Test
            func `a flat map with a noncopyable stored upstream cannot be copied`() throws {
                let diagnostic = try Compiler.emissionFailure(named: "Noncopyable Flat Map Copyability.swift", in: "FlatMap")
                #expect(diagnostic.contains("requireCopyable"))
                #expect(diagnostic.contains("'Owned' conform to 'Copyable'"))
            }
        }
    }
#endif
