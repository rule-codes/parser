#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Either
    import Optic
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parsing.map(forward:) with an adapter that cannot fail forward`() {
            let adapter = Optics.Widen.Adapter<Never, Never>(forward: { Int($0) }, backward: { UInt8(truncatingIfNeeded: $0) })
            Self.record(
                "Parser::Parsing.map(forward: Optic::Optic<Source, Target, Focus, Replacement>.Adapter<Never, BackwardFailure>)",
                expected: 0
            ) {
                Benchmark.consume(Optics.Byte().map(forward: adapter))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(forward:) on a parser that can fail`() {
            let adapter = Optics.Widen.Adapter<Never, Never>(forward: { Int($0) }, backward: { UInt8(truncatingIfNeeded: $0) })
            Self.record(
                "Parser::Parsing.map(forward: Optic::Optic<Source, Target, Focus, Replacement>.Adapter<Never, BackwardFailure>) where BackwardFailure: Error, Focus: Escapable, Output == Source, Target: Escapable",
                expected: 1
            ) {
                Benchmark.consume(Optics.Refusing().map(forward: adapter))
            }
        }

        @Test
        func `Parsing.map(forward:) with an adapter that can fail forward`() {
            let adapter = Optics.Widen.Adapter<Optics.Refused, Never>(
                forward: { (byte: UInt8) throws(Optics.Refused) in Int(byte) },
                backward: { UInt8(truncatingIfNeeded: $0) }
            )
            Self.record(
                "Parser::Parsing.map(forward: Optic::Optic<Source, Target, Focus, Replacement>.Adapter<ForwardFailure, BackwardFailure>)",
                expected: 0
            ) {
                Benchmark.consume(Optics.Byte().map(forward: adapter))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(forward:) with an isomorphism`() {
            let isomorphism = Optics.Widen.Isomorphism(forward: { Int($0) }, backward: { UInt8(truncatingIfNeeded: $0) })
            Self.record(
                "Parser::Parsing.map(forward: Optic::Optic<Source, Target, Focus, Replacement>.Isomorphism)",
                expected: 1
            ) {
                Benchmark.consume(Optics.Byte().map(forward: isomorphism))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(matching:)`() {
            let prism = Optics.prism
            Self.record("Parser::Parsing.map(matching:)", expected: 1) {
                Benchmark.consume(Optics.Byte().map(matching: prism))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(matching:failure:) with a failure that never returns`() {
            let prism = Optics.prism
            Self.record(
                "Parser::Parsing.map(matching: Optic::Optic<Source, Target, Focus, Replacement>.Prism, failure: (consuming Target) -> Never)",
                expected: 1
            ) {
                Benchmark.consume(Optics.Byte().map(matching: prism, failure: { _ in fatalError("unreachable: the prism always matches") }))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(matching:failure:) with a failure value`() {
            let prism = Optics.prism
            Self.record(
                "Parser::Parsing.map(matching: Optic::Optic<Source, Target, Focus, Replacement>.Prism, failure: (consuming Target) -> MatchFailure)",
                expected: 1
            ) {
                Benchmark.consume(Optics.Byte().map(matching: prism, failure: { _ in Optics.Refused.refused }))
            }
        }

        // CEILING: The map keeps the optic in the context of its transform.
        @Test
        func `Parsing.map(embedding:)`() {
            let prism = Optics.prism
            Self.record("Parser::Parsing.map(embedding:)", expected: 1) {
                Benchmark.consume(Optics.Number().map(embedding: prism))
            }
        }
    }

    private enum Optics {}

    extension Optics {
        struct Byte: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) -> UInt8 {
                input.popFirst() ?? 0
            }
        }

        struct Refusing: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) throws(Refused) -> UInt8 {
                guard let byte = input.popFirst() else { throw .refused }
                return byte
            }
        }

        struct Number: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) -> Int {
                Int(input.popFirst() ?? 0)
            }
        }

        enum Refused: Swift::Error, Sendable {
            case refused
        }

        typealias Widen = Optic<UInt8, UInt8, Int, Int>

        static var prism: Widen.Prism {
            .init(match: { .right(Int($0)) }, embed: { UInt8(truncatingIfNeeded: $0) })
        }
    }
#endif
