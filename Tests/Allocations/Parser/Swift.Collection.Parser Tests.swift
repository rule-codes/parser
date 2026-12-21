#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Swift.Array.Parser.init(_:)`() {
            let literal: [UInt8] = [1, 2]
            Self.record("Swift.Array.Parser.init(_:)", expected: 0) {
                Benchmark.consume([UInt8].Parser<ArraySlice<UInt8>>(literal))
            }
        }

        @Test
        func `Swift.Array.Parser.parse(_:)`() {
            let parser = [UInt8].Parser<ArraySlice<UInt8>>([1, 2])
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Swift.Array.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws([UInt8].Parser<ArraySlice<UInt8>>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Parser.Builder.buildExpression(_: [Input.Element])`() {
            let literal: [UInt8] = [1, 2]
            Self.record("Parser::Parser.Builder.buildExpression(_: [Input.Element])", expected: 0) {
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(literal))
            }
        }

        @Test
        func `Swift.ArraySlice.Parser.init(_:)`() {
            let literal: ArraySlice<UInt8> = [1, 2]
            Self.record("Swift::ArraySlice.Parser.init(_:)", expected: 0) {
                Benchmark.consume(ArraySlice<UInt8>.Parser<ArraySlice<UInt8>>(literal))
            }
        }

        @Test
        func `Swift.ArraySlice.Parser.parse(_:)`() {
            let parser = ArraySlice<UInt8>.Parser<ArraySlice<UInt8>>([1, 2])
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Swift::ArraySlice.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(ArraySlice<UInt8>.Parser<ArraySlice<UInt8>>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Parser.Builder.buildExpression(_: ArraySlice<Input.Element>)`() {
            let literal: ArraySlice<UInt8> = [1, 2]
            Self.record(
                "Parser::Parser.Builder.buildExpression(_: Swift::ArraySlice<Input.Element>)",
                expected: 0
            ) {
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(literal))
            }
        }

        @Test
        func `Swift.Slice.Parser.init(_:)`() {
            let literal: [UInt8] = [1, 2]
            let slice = Slice(base: literal, bounds: 0..<2)
            Self.record("Swift::Slice.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Slice<[UInt8]>.Parser<ArraySlice<UInt8>>(slice))
            }
        }

        @Test
        func `Swift.Slice.Parser.parse(_:)`() {
            let parser = [UInt8]([1, 2]).parser(for: ArraySlice<UInt8>.self)
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Swift::Slice.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Slice<[UInt8]>.Parser<ArraySlice<UInt8>>.Error) {
                    try parser.parse(&input)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Swift.Collection.parser(for:)`() {
            let literal: [UInt8] = [1, 2]
            Self.record("Swift::Collection.parser(for:)", expected: 0) {
                Benchmark.consume(literal.parser(for: ArraySlice<UInt8>.self))
            }
        }

        @Test
        func `Parser.Builder.buildExpression(_: Literal)`() {
            let literal: [UInt8] = [1, 2]
            Self.record("Parser::Parser.Builder.buildExpression(_: Literal)", expected: 0) {
                Benchmark.consume(Parser.Builder<ArraySlice<UInt8>>.buildExpression(literal[...].lazy))
            }
        }
    }
#endif
