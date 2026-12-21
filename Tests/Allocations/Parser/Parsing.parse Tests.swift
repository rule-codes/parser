#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import Either
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parsing.parse(_:) through its body`() {
            let parser = Whole.Wrapped()
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parsing.parse(_: inout Body.Input)", expected: 0) {
                var input = source
                do throws(Whole.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        // CEILING: The parse returns the rest of the input as a collection.
        @Test
        func `Parsing.parse(_:) of a whole input`() {
            let parser = Parser.Rest<Collection.Slice.Bounded<UInt8>>()
            let source = Collection.Slice.Bounded<UInt8>([1, 2])
            Self.record("Parsing.parse(_: Input)", expected: 1) {
                do throws(Either<Never, Parser.End<Collection.Slice.Bounded<UInt8>>.Error>) {
                    Benchmark.consume(try parser.parse(source))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Profile.parse(_:)`() {
            let parser = Parser.Profile(Whole.Byte(), label: "a")
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Profile.parse(_:)", expected: 0) {
                var input = source
                do throws(Whole.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Whole {}

    extension Whole {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        struct Wrapped: Parsing, Sendable {
            typealias Input = ArraySlice<UInt8>

            typealias Output = UInt8

            typealias Failure = Byte.Error

            var body: Byte {
                Byte()
            }
        }
    }
#endif
