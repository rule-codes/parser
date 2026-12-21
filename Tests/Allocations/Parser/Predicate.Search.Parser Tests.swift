#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import Parser
    import Predicate
    import Search
    import Testing

    extension Allocations {
        @Test
        func `Predicate.Parser.init(_:)`() {
            let predicate = Predicate<UInt8> { $0 == 1 }
            Self.record("Predicate.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Predicate<UInt8>.Parser<ArraySlice<UInt8>>(predicate))
            }
        }

        // CEILING: The call of the predicate's closure, which borrows its element, costs one allocation.
        @Test
        func `Predicate.Parser.parse(_:)`() {
            let parser = Predicate<UInt8>.Parser<ArraySlice<UInt8>>(Predicate<UInt8> { $0 == 1 })
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Predicate.Parser.parse(_:)", expected: 1) {
                var input = source
                do throws(Predicate<UInt8>.Parser<ArraySlice<UInt8>>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Builder.buildExpression(_: Predicate<Input.Element>)`() {
            let predicate = Predicate<UInt8> { $0 == 1 }
            Self.record("Parser::Parser.Builder.buildExpression(_: Predicate<Input.Element>)", expected: 0) {
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(predicate))
            }
        }

        @Test
        func `Search.Selection.Parser.init(_:)`() {
            let selection = Search<[UInt8]>([2]).selecting(.start)
            Self.record("Search.Selection.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Search<[UInt8]>.Selection.Parser<ArraySlice<UInt8>>(selection))
            }
        }

        @Test
        func `Search.Selection.parser(for: Input.Type)`() {
            let selection = Search<[UInt8]>([2]).selecting(.start)
            Self.record("Search.Selection.parser(for: Input.Type)", expected: 0) {
                Benchmark.consume(selection.parser(for: ArraySlice<UInt8>.self))
            }
        }

        // CEILING: The parse passes Search two closures that capture the input, and each keeps a context.
        @Test
        func `Search.Selection.Parser.parse(_:)`() {
            let parser = Search<[UInt8]>([2]).selecting(.start).parser(for: ArraySlice<UInt8>.self)
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Search.Selection.Parser.parse(_:)", expected: 4) {
                var input = source
                do throws(Search<[UInt8]>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Builder.buildExpression(_: Search<D>.Selection)`() {
            let selection = Search<[UInt8]>([2]).selecting(.start)
            Self.record("Parser::Parser.Builder.buildExpression(_: Search<D>.Selection)", expected: 0) {
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(selection))
            }
        }

        // CEILING: The parser keeps the selection in the context of its closure.
        @Test
        func `Search.Selection.parser(forCollection:)`() {
            let selection = Search<[UInt8]>([2]).selecting(.start)
            Self.record("Search.Selection.parser(forCollection:)", expected: 1) {
                Benchmark.consume(selection.parser(forCollection: Collection.Slice.Bounded<UInt8>.self))
            }
        }
    }
#endif
