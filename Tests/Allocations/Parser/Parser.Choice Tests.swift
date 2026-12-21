#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parser.Backtracking.init(_:)`() {
            Self.record("Parser.Backtracking.init(_:)", expected: 0) {
                Benchmark.consume(Parser.Backtracking(Choosing.Byte()))
            }
        }

        @Test
        func `Parser.Backtracking.parse(_:)`() {
            let parser = Parser.Backtracking(Choosing.Byte())
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Backtracking.parse(_:)", expected: 0) {
                var input = source
                do throws(Choosing.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.backtracking()`() {
            Self.record("Parsing.backtracking()", expected: 0) {
                Benchmark.consume(Choosing.Byte().backtracking())
            }
        }

        @Test
        func `Parser.Not.init(_:rejected:)`() {
            Self.record("Parser.Not.init(_:rejected:)", expected: 0) {
                Benchmark.consume(Parser.Not(Choosing.Byte(), rejected: { _ in true }))
            }
        }

        // CEILING: Not succeeds when its upstream fails; the unspecialized call passes that failure through
        //   one allocation, as Peek's failure path does.
        @Test
        func `Parser.Not.parse(_:)`() {
            let parser = Parser.Not(Choosing.Byte(), rejected: { _ in true })
            let source: ArraySlice<UInt8> = []
            Self.record("Parser.Not.parse(_:)", expected: 1) {
                var input = source
                do throws(Parser.Not<Choosing.Byte>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Parsing.not(rejected:)`() {
            Self.record("Parsing.not(rejected:)", expected: 0) {
                Benchmark.consume(Choosing.Byte().not(rejected: { _ in true }))
            }
        }

        @Test
        func `Parser.Optionally.init(_:rejected:)`() {
            Self.record("Parser.Optionally.init(_:rejected:)", expected: 0) {
                Benchmark.consume(Parser.Optionally(Choosing.Byte(), rejected: { _ in true }))
            }
        }

        @Test
        func `Parser.Optionally.init(rejected:wrapped:)`() {
            Self.record("Parser.Optionally.init(rejected:wrapped:)", expected: 0) {
                Benchmark.consume(Parser.Optionally<Choosing.Byte>(rejected: { _ in true }, wrapped: { Choosing.Byte() }))
            }
        }

        @Test
        func `Parser.Optionally.parse(_:)`() {
            let parser = Parser.Optionally(Choosing.Byte(), rejected: { _ in true })
            let source: ArraySlice<UInt8> = [1]
            Self.record("Parser.Optionally.parse(_:)", expected: 0) {
                var input = source
                do throws(Choosing.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Peek.init(_:)`() {
            Self.record("Parser.Peek.init(_:)", expected: 0) {
                Benchmark.consume(Parser.Peek(Choosing.Byte()))
            }
        }

        @Test
        func `Parser.Peek.parse(_:)`() {
            let parser = Parser.Peek(Choosing.Byte())
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Peek.parse(_:)", expected: 0) {
                var input = source
                do throws(Choosing.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.peek()`() {
            Self.record("Parsing.peek()", expected: 0) {
                Benchmark.consume(Choosing.Byte().peek())
            }
        }

        // CEILING: The four rejection closures are stored in a tuple with optional serialization closures, and
        //   each conversion keeps its closure in a context.
        @Test
        func `Parser.Choice.Two.init(_:_:rejectFirst:rejectSecond:serializationRejectFirst:serializationRejectSecond:)`() {
            Self.record(
                "Parser.Choice.Two.init(_:_:rejectFirst:rejectSecond:serializationRejectFirst:serializationRejectSecond:)",
                expected: 4
            ) {
                Benchmark.consume(
                    Parser.Choice.Two(
                        Choosing.Byte(),
                        Choosing.Byte(),
                        rejectFirst: { _ in true },
                        rejectSecond: { _ in true }
                    )
                )
            }
        }

        @Test
        func `Parser.Choice.Two.parse(_:)`() {
            let parser = Parser.Choice.Two(
                Choosing.Byte(),
                Choosing.Byte(),
                rejectFirst: { _ in true },
                rejectSecond: { _ in true }
            )
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Choice.Two.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Choice.Two<Choosing.Byte, Choosing.Byte>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Choosing {}

    extension Choosing {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }
    }
#endif
