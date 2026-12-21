#if (os(macOS) || os(Linux)) && !DEBUG
    import Append
    import Benchmark
    import Either
    import Pair
    import Parser
    import Skip
    import Testing

    extension Allocations {
        @Test
        func `Either.Parser.init(_:)`() {
            Self.record("Either.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Combining.Choice.Parser(.left(Combining.Byte())))
            }
        }

        @Test
        func `Either.parser()`() {
            Self.record("Either.parser()", expected: 0) {
                let either: Combining.Choice = .left(Combining.Byte())
                Benchmark.consume(either.parser())
            }
        }

        @Test
        func `Either.Parser.parse(_:)`() {
            let parser = Combining.Choice.Parser(.left(Combining.Byte()))
            let source: ArraySlice<UInt8> = [1]
            Self.record("Either.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Either<Combining.Byte.Error, Combining.Byte.Error>) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Pair.Parser.init(_:_:firstFailure:secondFailure:)`() {
            Self.record("Pair::Pair.Parser.init(_:_:firstFailure:secondFailure:)", expected: 0) {
                Benchmark.consume(
                    Combining.Both.Parser<Combining.Byte.Error>(
                        Combining.Byte(),
                        Combining.Byte(),
                        firstFailure: { $0 },
                        secondFailure: { $0 }
                    )
                )
            }
        }

        @Test
        func `Pair.parser()`() {
            Self.record("Pair::Pair.parser()", expected: 0) {
                let pair = Combining.Both(Combining.Byte(), Combining.Byte())
                let parser: Combining.Both.Parser<Combining.Byte.Error> = pair.parser()
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Pair.Parser.parse(_:)`() {
            let parser: Combining.Both.Parser<Combining.Byte.Error> =
                Combining.Both(Combining.Byte(), Combining.Byte()).parser()
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Pair::Pair.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Combining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Skip.Parser.init(_:_:accumulatedFailure:nextFailure:)`() {
            Self.record("Skip.Parser.init(_:_:accumulatedFailure:nextFailure:)", expected: 0) {
                Benchmark.consume(
                    Skip<UInt8, UInt8>.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error>(
                        Combining.Byte(),
                        Combining.Byte(),
                        accumulatedFailure: { $0 },
                        nextFailure: { $0 }
                    )
                )
            }
        }

        @Test
        func `Skip.parser(_: A, _: N)`() {
            Self.record("Skip.parser(_: A, _: N)", expected: 0) {
                let parser: Skip<UInt8, UInt8>.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error> =
                    Skip<UInt8, UInt8>().parser(Combining.Byte(), Combining.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Skip.Parser.parse(_:)`() {
            let parser: Skip<UInt8, UInt8>.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error> =
                Skip<UInt8, UInt8>().parser(Combining.Byte(), Combining.Byte())
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Skip.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Combining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Append.Parser.init(_:_:_:accumulatedFailure:nextFailure:appendFailure:)`() {
            let append = Combining.Sum(appending: { Int($0) + Int($1) })
            Self.record("Append.Parser.init(_:_:_:accumulatedFailure:nextFailure:appendFailure:)", expected: 0) {
                Benchmark.consume(
                    Combining.Sum.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error>(
                        append,
                        Combining.Byte(),
                        Combining.Byte(),
                        accumulatedFailure: { $0 },
                        nextFailure: { $0 },
                        appendFailure: { $0 }
                    )
                )
            }
        }

        @Test
        func `Append.parser(_: A, _: N)`() {
            let append = Combining.Sum(appending: { Int($0) + Int($1) })
            Self.record("Append.parser(_: A, _: N)", expected: 0) {
                let parser: Combining.Sum.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error> =
                    append.parser(Combining.Byte(), Combining.Byte())
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Append.Parser.parse(_:)`() {
            let parser: Combining.Sum.Parser<Combining.Byte, Combining.Byte, Combining.Byte.Error> =
                Combining.Sum(appending: { Int($0) + Int($1) }).parser(Combining.Byte(), Combining.Byte())
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Append.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Combining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Combining {}

    extension Combining {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        typealias Choice = Either<Byte, Byte>

        typealias Both = Pair<Byte, Byte>

        typealias Sum = Append<UInt8, UInt8, Int, Byte.Error>
    }
#endif
