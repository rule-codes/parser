#if (os(macOS) || os(Linux)) && !DEBUG
    import Append
    import Benchmark
    import Either
    import Parser
    import Skip
    import Testing

    extension Allocations {
        @Test
        func `Parser.Builder.buildExpression(_: Either<L, R>)`() {
            Self.record("Parser::Parser.Builder.buildExpression(_: Either<L, R>)", expected: 0) {
                let either: Either<Building.Byte, Building.Byte> = .left(Building.Byte())
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(either))
            }
        }

        @Test
        func `Parser.Builder.buildEither(first:)`() {
            Self.record("Parser::Parser.Builder.buildEither(first:)", expected: 0) {
                let parser: Either<Building.Byte, Building.Byte>.Parser =
                    Parser.Builder<ArraySlice<UInt8>>.buildEither(first: Building.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Parser.Builder.buildEither(second:)`() {
            Self.record("Parser::Parser.Builder.buildEither(second:)", expected: 0) {
                let parser: Either<Building.Byte, Building.Byte>.Parser =
                    Parser.Builder<ArraySlice<UInt8>>.buildEither(second: Building.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Parser.Builder.buildPartialBlock(accumulated:next:) appending`() {
            Self.record("Parser::Parser.Builder.buildPartialBlock(accumulated: A, next: N)", expected: 0) {
                let parser:
                    Append<UInt8, UInt8, (UInt8, UInt8), Never>.Parser<
                        Building.Byte, Building.Byte, Either<Building.Byte.Error, Building.Byte.Error>
                    > = Parser.Builder<ArraySlice<UInt8>>.buildPartialBlock(accumulated: Building.Byte(), next: Building.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Parser.Builder.buildPartialBlock(accumulated:next:) appending with one failure`() {
            Self.record("Parser::Parser.Builder.buildPartialBlock(accumulated: A, next: N)", expected: 0) {
                let parser: Append<UInt8, UInt8, (UInt8, UInt8), Never>.Parser<Building.Byte, Building.Byte, Building.Byte.Error> =
                    Parser.Builder<ArraySlice<UInt8>>.buildPartialBlock(accumulated: Building.Byte(), next: Building.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Parser.Builder.buildPartialBlock(accumulated:next:) skipping`() {
            Self.record("Parser::Parser.Builder.buildPartialBlock(accumulated: A, next: N)", expected: 0) {
                let parser:
                    Skip<UInt8, Void>.Parser<
                        Building.Byte, Building.Skipped, Either<Building.Byte.Error, Building.Byte.Error>
                    > = Parser.Builder<ArraySlice<UInt8>>.buildPartialBlock(accumulated: Building.Byte(), next: Building.Skipped())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Parser.Builder.buildPartialBlock(accumulated:next:) skipping with one failure`() {
            Self.record("Parser::Parser.Builder.buildPartialBlock(accumulated: A, next: N)", expected: 0) {
                let parser: Skip<UInt8, Void>.Parser<Building.Byte, Building.Skipped, Building.Byte.Error> =
                    Parser.Builder<ArraySlice<UInt8>>.buildPartialBlock(accumulated: Building.Byte(), next: Building.Skipped())
                Benchmark.consume(parser)
            }
        }

        // CEILING: A witness stores its parse as a closure, which keeps its composition in one context.
        @Test
        func `Parser.Witness.init(_:build:) with a throwing transform`() {
            Self.record(
                "Parser.Witness.init(_: (consuming P.Output) throws(Failure) -> Output, build: () -> P)",
                expected: 1
            ) {
                Benchmark.consume(
                    Parser.Witness<ArraySlice<UInt8>, Int, Building.Byte.Error>(
                        { (byte: UInt8) throws(Building.Byte.Error) in Int(byte) },
                        build: { Building.Never() }
                    )
                )
            }
        }

        // CEILING: A witness stores its parse as a closure, which keeps its composition in one context.
        @Test
        func `Parser.Witness.init(_:build:) with a transform`() {
            Self.record(
                "Parser.Witness.init(_: (consuming P.Output) -> Output, build: () -> P) where Output: Escapable, P.Failure == Failure, P.Input == Input, P: Parsing",
                expected: 1
            ) {
                Benchmark.consume(
                    Parser.Witness<ArraySlice<UInt8>, Int, Building.Byte.Error>(
                        { (byte: UInt8) in Int(byte) },
                        build: { Building.Never() }
                    )
                )
            }
        }

        @Test
        func `Parsing.map(_:) with a throwing transform`() {
            Self.record(
                "Parsing.map(_: (consuming Output) throws(TransformFailure) -> NewOutput) where NewOutput: Escapable, TransformFailure: Error",
                expected: 0
            ) {
                Benchmark.consume(Building.Byte().map { (byte: UInt8) throws(Building.Byte.Error) in Int(byte) })
            }
        }

        @Test
        func `Parsing.map(_:) with a throwing transform on a parser that cannot fail`() {
            Self.record(
                "Parsing.map(_: (consuming Output) throws(TransformFailure) -> NewOutput) where Failure == Never, NewOutput: Escapable, TransformFailure: Error",
                expected: 0
            ) {
                Benchmark.consume(Building.Never().map { (byte: UInt8) throws(Building.Byte.Error) in Int(byte) })
            }
        }
    }

    private enum Building {}

    extension Building {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        struct Skipped: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) throws(Byte.Error) {
                guard input.popFirst() != nil else { throw .endOfInput }
            }
        }

        struct Never: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) -> UInt8 {
                input.popFirst() ?? 0
            }
        }
    }
#endif
