#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parser.End.parse(_:)`() {
            let parser = Parser.End<Collection.Slice.Bounded<UInt8>>()
            let source = Collection.Slice.Bounded<UInt8>([])
            Self.record("Parser.End.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.End<Collection.Slice.Bounded<UInt8>>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Parser.Rest.parse(_:)`() {
            let parser = Parser.Rest<Collection.Slice.Bounded<UInt8>>()
            let source = Collection.Slice.Bounded<UInt8>([1, 2])
            Self.record("Parser.Rest.parse(_:)", expected: 0) {
                var input = source
                Benchmark.consume(parser.parse(&input))
            }
        }

        @Test
        func `Parser.Prefix.Before.parse(_:)`() {
            let parser = Parser.Prefix.Before<Collection.Slice.Bounded<UInt8>>([2])
            let source = Collection.Slice.Bounded<UInt8>([1, 2, 3])
            Self.record("Parser::Parser.Prefix.Before.parse(_:)", expected: 0) {
                var input = source
                Benchmark.consume(parser.parse(&input))
            }
        }

        @Test
        func `Parser.Prefix.Through.parse(_:)`() {
            let parser = Parser.Prefix.Through<Collection.Slice.Bounded<UInt8>>([2])
            let source = Collection.Slice.Bounded<UInt8>([1, 2, 3])
            Self.record("Parser::Parser.Prefix.Through.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Prefix.Through<Collection.Slice.Bounded<UInt8>>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Prefix.While.parse(_:)`() {
            let parser = Parser.Prefix.While<Collection.Slice.Bounded<UInt8>> { $0 == 1 }
            let source = Collection.Slice.Bounded<UInt8>([1, 2, 3])
            Self.record("Parser::Parser.Prefix.While.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Prefix.While<Collection.Slice.Bounded<UInt8>>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
