#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parser.Consumed.init(_:slice:)`() {
            Self.record("Parser.Consumed.init(_:slice:)", expected: 0) {
                Benchmark.consume(Parser.Consumed(Nesting.Byte()) { whole, rest in whole[whole.startIndex..<rest.startIndex] })
            }
        }

        @Test
        func `Parser.Consumed.parse(_:)`() {
            let parser = Nesting.Byte().consumed()
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Consumed.parse(_:)", expected: 0) {
                var input = source
                Benchmark.consume(parser.parse(&input))
            }
        }

        @Test
        func `Parser.Within.init(outer:content:remaining:)`() {
            Self.record("Parser.Within.init(outer:content:remaining:)", expected: 0) {
                Benchmark.consume(Parser.Within(outer: Nesting.Rest(), content: Nesting.Byte()) { $0.count })
            }
        }

        @Test
        func `Parser.Within.parse(_:)`() {
            let parser = Nesting.Byte().within(Nesting.Rest())
            let source: ArraySlice<UInt8> = [1]
            Self.record("Parser.Within.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Within<Nesting.Rest, Nesting.Byte>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.consumed()`() {
            Self.record("Parsing.consumed() where Input: Swift.Collection", expected: 0) {
                Benchmark.consume(Nesting.Byte().consumed())
            }
            Self.record("Parsing.consumed() where Input: Collection.Slice.`Protocol`", expected: 0) {
                Benchmark.consume(Nesting.Bounded().consumed())
            }
        }

        @Test
        func `Parsing.within(_:)`() {
            Self.record("Parsing.within(_:) where Input: Swift.Collection", expected: 0) {
                Benchmark.consume(Nesting.Byte().within(Nesting.Rest()))
            }
            Self.record("Parsing.within(_:) where Input: Collection.Slice.`Protocol`", expected: 0) {
                Benchmark.consume(Nesting.Bounded().within(Nesting.Bounded()))
            }
        }
    }

    private enum Nesting {}

    extension Nesting {
        struct Byte: Parsing {
            func parse(_ input: inout ArraySlice<UInt8>) -> UInt8? { input.popFirst() }
        }

        struct Rest: Parsing {
            func parse(_ input: inout ArraySlice<UInt8>) -> ArraySlice<UInt8> {
                defer { input = input[input.endIndex...] }
                return input
            }
        }

        typealias Bounded = Parser.Rest<Collection.Slice.Bounded<UInt8>>
    }
#endif
