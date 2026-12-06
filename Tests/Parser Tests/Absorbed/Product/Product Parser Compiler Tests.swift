#if Product
    import Compiler_Test_Support
    import Foundation
    import Parser
    import Testing

    @Suite
    struct `Product.Parser+Compiler Tests` {

        @Test
        func `intended API remains gated without noncopyable packs`() {
            #if hasFeature(NoncopyablePacks)
                Issue.record("Remove the compiler gate and activate Product.Parser")
            #else
                #expect(Bool(true))
            #endif
        }

        @Test
        func `parameter packs cannot yet suppress element capabilities`() throws {
            let diagnostic = try typecheckFailure(
                named: "Noncopyable Parameter Pack.swift"
            )

            #expect(diagnostic.contains("cannot suppress '~Copyable'"))
            #expect(diagnostic.contains("cannot suppress '~Escapable'"))
            #expect(diagnostic.contains("each Element"))
        }

        private func typecheckFailure(named name: String) throws -> String {
            let fixture = try #require(Bundle.module.resourceURL)
                .appendingPathComponent("Fixtures")
                .appendingPathComponent("Product")
                .appendingPathComponent(name)
            let run = try Compiler.run([
                "-typecheck",
                "-D", "Product",
                "-swift-version", "6",
                "-enable-experimental-feature", "Lifetimes",
                "-enable-experimental-feature", "MoveOnlyTuples",
                "-module-name", "ProductParserCapabilityProof",
                fixture.path,
            ])

            #expect(run.rejected, "Fixture unexpectedly typechecked")
            return run.output
        }
    }
#endif
