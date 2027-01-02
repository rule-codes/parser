#if (os(macOS) || os(Linux)) && !DEBUG
    import Always
    import Benchmark
    import Cardinal
    import Iterator
    import Map
    import Parser
    import Predicate
    import Repetition
    import Search
    import Testing

    extension Allocations {
        @Test
        func `Parser.First.Element.init()`() {
            Self.record("Parser::Parser.First.Element.init()", expected: 0) {
                Benchmark.consume(Parser.First.Element<Iterating.Bytes>())
            }
        }

        @Test
        func `Parser.First.Element.parse(_:)`() {
            let parser = Parser.First.Element<Iterating.Bytes>()
            let source = Iterating.Bytes([1, 2])
            Self.record("Parser::Parser.First.Element.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.First.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.First.Where.init(expected:_:)`() {
            Self.record("Parser::Parser.First.Where.init(expected:_:)", expected: 0) {
                Benchmark.consume(Parser.First.Where<Iterating.Bytes>(expected: "one") { $0 == 1 })
            }
        }

        @Test
        func `Parser.First.Where.parse(_:)`() {
            let parser = Parser.First.Where<Iterating.Bytes>(expected: "one") { $0 == 1 }
            let source = Iterating.Bytes([1, 2])
            Self.record("Parser::Parser.First.Where.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.First.Where<Iterating.Bytes>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Literal.init(_:)`() {
            let elements: [UInt8] = [1, 2]
            Self.record("Parser.Literal.init(_:)", expected: 0) {
                Benchmark.consume(Parser.Literal<Iterating.Bytes>(elements))
            }
        }

        @Test
        func `Parser.Literal.parse(_:)`() {
            let parser = Parser.Literal<Iterating.Bytes>([1, 2])
            let source = Iterating.Bytes([1, 2, 3])
            Self.record("Parser.Literal.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Literal<Iterating.Bytes>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        // CEILING: The parser keeps the predicate in the context of its closure.
        @Test
        func `Predicate.parser(for:)`() {
            let predicate = Predicate<UInt8> { $0 == 1 }
            Self.record("Predicate.parser(for:)", expected: 1) {
                Benchmark.consume(predicate.parser(for: Iterating.Bytes.self))
            }
        }

        // CEILING: The parser keeps the range in the context of its closure.
        @Test
        func `Cardinal.Limits.parser(for: Iterator.Buffered.Type)`() {
            let range = Cardinal.one...
            Self.record("Cardinal.Limits.parser(for: Iterator::Iterator.Buffered<I, I.Element, I.Failure>.Type)", expected: 1) {
                Benchmark.consume(range.parser(for: Iterating.Buffer.self))
            }
        }

        // CEILING: The parser keeps the repetition in the context of its closure.
        @Test
        func `Repetition.parser(for: Iterator.Buffered.Type)`() {
            let repetition = Repetition((Cardinal.zero...), operation: Predicate<UInt8> { $0 == 1 })
            Self.record("Repetition.parser(for: Iterator::Iterator.Buffered<I, I.Element, I.Failure>.Type)", expected: 1) {
                Benchmark.consume(repetition.parser(for: Iterating.Buffer.self))
            }
        }

        // CEILING: The parser keeps the selection in the context of its closure.
        @Test
        func `Search.Selection.parser(for: Iterator.Buffered.Type)`() {
            let selection = Search<[UInt8]>([2]).selecting(.start)
            Self.record("Search.Selection.parser(for: Iterator::Iterator.Buffered<I, I.Element, I.Failure>.Type)", expected: 1) {
                Benchmark.consume(selection.parser(for: Iterating.Buffer.self))
            }
        }

        @Test
        func `Always.parser()`() {
            let always = Always(1)
            Self.record("Always::Always.parser()", expected: 0) {
                let parser: Always<Int>.Parser<ArraySlice<UInt8>> = always.parser()
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Map.parser(_:)`() {
            let map = Map<UInt8, Int, Iterating.Byte.Error>({ Int($0) })
            Self.record("Map.parser(_:)", expected: 0) {
                Benchmark.consume(map.parser(Iterating.Byte()))
            }
        }

        @Test
        func `Map.parser(_:failure:)`() {
            let map = Map<UInt8, Int, Iterating.Byte.Error>({ Int($0) })
            Self.record("Map.parser(_:failure:)", expected: 0) {
                Benchmark.consume(map.parser(Iterating.Byte(), failure: { $0 }))
            }
        }
    }

    private enum Iterating {}

    extension Iterating {
        struct Bytes: Iterator.`Protocol`, Sendable {
            let bytes: [UInt8]
            var position: Int

            init(_ bytes: [UInt8]) {
                self.bytes = bytes
                self.position = 0
            }

            mutating func next() -> UInt8? {
                guard position < bytes.count else { return nil }
                defer { position += 1 }
                return bytes[position]
            }
        }

        typealias Buffer = Iterator.Buffered<Bytes, UInt8, Never>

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
