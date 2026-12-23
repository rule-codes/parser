#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Parser.Chain.Access.left(_:combine:)`() {
            let access = Chaining.Byte().chain
            Self.record("Parser.Chain.Access.left(_:combine:)", expected: 0) {
                Benchmark.consume(access.left(Chaining.Byte(), combine: { left, _, right in left &+ right }))
            }
        }

        @Test
        func `Parser.Chain.Access.right(_:combine:)`() {
            let access = Chaining.Byte().chain
            Self.record("Parser.Chain.Access.right(_:combine:)", expected: 0) {
                Benchmark.consume(access.right(Chaining.Byte(), combine: { left, _, right in left &+ right }))
            }
        }

        @Test
        func `Parser.Chain.Left.init(operand:operator:combine:)`() {
            Self.record("Parser.Chain.Left.init(operand:operator:combine:)", expected: 0) {
                Benchmark.consume(
                    Parser.Chain.Left(operand: Chaining.Byte(), operator: Chaining.Byte(), combine: { left, _, right in left &+ right })
                )
            }
        }

        @Test
        func `Parser.Chain.Right.init(operand:operator:combine:)`() {
            Self.record("Parser.Chain.Right.init(operand:operator:combine:)", expected: 0) {
                Benchmark.consume(
                    Parser.Chain.Right(operand: Chaining.Byte(), operator: Chaining.Byte(), combine: { left, _, right in left &+ right })
                )
            }
        }

        // CEILING: The end of input that stops the chain costs one allocation in the unspecialized call, as
        //   Peek's failure path does.
        @Test
        func `Parser.Chain.Left.parse(_:)`() {
            let parser = Parser.Chain.Left(operand: Chaining.Byte(), operator: Chaining.Byte(), combine: { left, _, right in left &+ right })
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Chain.Left.parse(_:)", expected: 1) {
                var input = source
                do throws(Chaining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        // CEILING: The end of input that stops the chain costs one allocation in the unspecialized call, as
        //   Peek's failure path does.
        @Test
        func `Parser.Chain.Right.parse(_:)`() {
            let parser = Parser.Chain.Right(operand: Chaining.Byte(), operator: Chaining.Byte(), combine: { left, _, right in left &+ right })
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Chain.Right.parse(_:)", expected: 1) {
                var input = source
                do throws(Chaining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        // CEILING: Climbing keeps its operators sorted by precedence in a new array.
        @Test
        func `Parser.Expression.Climbing.init(atom:operators:prefix:postfix:ternary:)`() {
            let operators = [Chaining.plus]
            Self.record("Parser.Expression.Climbing.init(atom:operators:prefix:postfix:ternary:)", expected: 1) {
                Benchmark.consume(Parser.Expression.Climbing(atom: Chaining.Byte(), operators: operators))
            }
        }

        // CEILING: The end of input that stops the chain costs one allocation in the unspecialized call, as
        //   Peek's failure path does.
        @Test
        func `Parser.Expression.Climbing.parse(_:)`() {
            let parser = Parser.Expression.Climbing(atom: Chaining.Byte(), operators: [Chaining.plus])
            let source: ArraySlice<UInt8> = [1, 2, 3]
            Self.record("Parser.Expression.Climbing.parse(_:)", expected: 1) {
                var input = source
                do throws(Chaining.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Chaining {}

    extension Chaining {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        static var plus: Parser.Expression.Operator<UInt8, Byte> {
            .init(parser: Byte(), precedence: .one, associativity: .left, apply: { $0 &+ $1 })
        }
    }
#endif
