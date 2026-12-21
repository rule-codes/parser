#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parser.Between.init(open:content:close:)`() {
            Self.record("Parser.Between.init(open:content:close:)", expected: 0) {
                Benchmark.consume(Parser.Between(open: Grammar.Byte(), content: Grammar.Byte(), close: Grammar.Byte()))
            }
        }

        @Test
        func `Parser.Between.parse(_:)`() {
            let parser = Parser.Between(open: Grammar.Byte(), content: Grammar.Byte(), close: Grammar.Byte())
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Between.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Between<Grammar.Byte, Grammar.Byte, Grammar.Byte>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.between(_:_:)`() {
            Self.record("Parsing.between(_:_:)", expected: 0) {
                Benchmark.consume(Grammar.Byte().between(Grammar.Byte(), Grammar.Byte()))
            }
        }

        @Test
        func `Parser.Surrounded.init(delimiter:content:)`() {
            Self.record("Parser.Surrounded.init(delimiter:content:)", expected: 0) {
                Benchmark.consume(Parser.Surrounded(delimiter: Grammar.Byte(), content: Grammar.Byte()))
            }
        }

        @Test
        func `Parser.Surrounded.parse(_:)`() {
            let parser = Parser.Surrounded(delimiter: Grammar.Byte(), content: Grammar.Byte())
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Surrounded.parse(_:)", expected: 0) {
                var input = source
                do throws(Parser.Surrounded<Grammar.Byte, Grammar.Byte>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.surrounded(by:)`() {
            Self.record("Parsing.surrounded(by:)", expected: 0) {
                Benchmark.consume(Grammar.Byte().surrounded(by: Grammar.Byte()))
            }
        }

        @Test
        func `Parser.Separated.init(element:separator:minimum:maximum:trailing:)`() {
            Self.record("Parser.Separated.init(element:separator:minimum:maximum:trailing:)", expected: 0) {
                Benchmark.consume(Parser.Separated(element: Grammar.Byte(), separator: Grammar.Byte()))
            }
        }

        // CEILING: Separated returns its elements in an array, which grows once as the second element is appended.
        @Test
        func `Parser.Separated.parse(_:)`() {
            let parser = Parser.Separated(element: Grammar.Byte(), separator: Grammar.Byte())
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Separated.parse(_:)", expected: 2) {
                var input = source
                do throws(Parser.Separated<Grammar.Byte, Grammar.Byte>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.separated(by:trailing:)`() {
            Self.record("Parsing.separated(by:trailing:)", expected: 0) {
                Benchmark.consume(Grammar.Byte().separated(by: Grammar.Byte()))
            }
        }

        @Test
        func `Parser.Trace.init(_:label:output:)`() {
            Self.record("Parser.Trace.init(_:label:output:)", expected: 0) {
                Benchmark.consume(Parser.Trace(Grammar.Byte(), label: "a", output: { _ in }))
            }
        }

        // CEILING: Trace builds a message on entry and one on success by string interpolation, which allocates
        //   the strings it writes to its output.
        @Test
        func `Parser.Trace.parse(_:)`() {
            let parser = Parser.Trace(Grammar.Byte(), label: "a", output: { _ in })
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Trace.parse(_:)", expected: 3) {
                var input = source
                do throws(Grammar.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.trace(_:output:)`() {
            Self.record("Parsing.trace(_:output:)", expected: 0) {
                Benchmark.consume(Grammar.Byte().trace("a", output: { _ in }))
            }
        }
    }

    private enum Grammar {}

    extension Grammar {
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
