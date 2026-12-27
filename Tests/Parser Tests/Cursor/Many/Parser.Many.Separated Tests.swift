#if Choice && Repetition && IteratorLeaves && Always && Map && FlatMap && Either
    import Parser
    import Checkpoint
    import Cursor
    import Testing

    enum `Parser.Many.Separated Tests` {}

    private struct NoSeparator: Swift::Error {}

    extension `Parser.Many.Separated Tests` {
        @Suite
        struct `Parser.Many.Separated` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `Parser.Many.Separated Tests`.`Parser.Many.Separated`.Unit {
        @Test
        func `parses comma-separated bytes`() throws(any Swift::Error) {
            let parser = Parser::Parser.Many.Separated(
                rejected: { _ in true },
                separatorRejected: { _ in true },
                element: {
                    Parser::Parser.First.Element<ArraySlice<UInt8>>()
                },
                separator: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: ",") }
                }
            )
            var input = Array("a,b,c".utf8)[...]

            let result = try parser.parse(&input)

            #expect(result.count == 3)
            #expect(result[0] == UInt8(ascii: "a"))
            #expect(result[1] == UInt8(ascii: "b"))
            #expect(result[2] == UInt8(ascii: "c"))
        }

        @Test
        func `single element without separator`() throws(any Swift::Error) {
            let parser = Parser::Parser.Many.Separated(
                rejected: { _ in true },
                separatorRejected: { _ in true },
                element: {
                    Parser::Parser.First.Element<ArraySlice<UInt8>>()
                },
                separator: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: ",") }
                }
            )
            var input = ArraySlice<UInt8>([0x42])

            let result = try parser.parse(&input)

            #expect(result == [0x42])
        }
    }

    extension `Parser.Many.Separated Tests`.`Parser.Many.Separated`.`Edge Case` {
        @Test
        func `empty input returns empty array`() throws(any Swift::Error) {
            let parser = Parser::Parser.Many.Separated(
                rejected: { _ in true },
                separatorRejected: { _ in true },
                element: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x41 }
                },
                separator: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: ",") }
                }
            )
            var input = ArraySlice<UInt8>([])

            let result = try parser.parse(&input)

            #expect(result.isEmpty)
        }

        @Test
        func `an empty first element is accepted like a later one`() throws(any Swift::Error) {
            let element = Parser::Parser.Witness<ArraySlice<UInt8>, Int, NoSeparator> { input throws(NoSeparator) in
                let count = input.prefix { $0 != UInt8(ascii: ",") }.count
                input.removeFirst(count)
                return count
            }
            let separator = Parser::Parser.Witness<ArraySlice<UInt8>, Void, NoSeparator> { input throws(NoSeparator) in
                guard input.first == UInt8(ascii: ",") else { throw NoSeparator() }
                input.removeFirst()
            }
            let parser = Parser::Parser.Many.Separated(element, separator: separator, rejected: { _ in true }, separatorRejected: { _ in true })

            for (text, expected) in [("", [0]), (",", [0, 0]), (",a", [0, 1]), ("a,", [1, 0]), ("a,,b", [1, 0, 1])] {
                var input = Array(text.utf8)[...]
                #expect(try parser.parse(&input) == expected)
                #expect(input.isEmpty)
            }
        }

        @Test
        func `trailing separator not consumed`() throws(any Swift::Error) {
            let parser = Parser::Parser.Many.Separated(
                rejected: { _ in true },
                separatorRejected: { _ in true },
                element: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: "x") }
                },
                separator: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: ",") }
                }
            )
            var input = Array("x,x,".utf8)[...]

            let result = try parser.parse(&input)

            #expect(result.count == 2)
            #expect(input.first == UInt8(ascii: ","))
        }

        @Test
        func `minimum count enforcement`() {
            let parser = Parser::Parser.Many.Separated(
                3...,
                rejected: { _ in true },
                separatorRejected: { _ in true },
                element: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: "a") }
                },
                separator: {
                    Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == UInt8(ascii: ",") }
                }
            )
            var input = Array("a,a".utf8)[...]

            #expect(
                throws: Parser::Parser.Many<ArraySlice<UInt8>, Parser::Parser.First.Where<ArraySlice<UInt8>>>
                    .Separated<Parser::Parser.First.Where<ArraySlice<UInt8>>>.Error.self
            ) {
                try parser.parse(&input)
            }
        }
    }

    private struct Seen: Equatable {
        let error: String
        let rest: ArraySlice<UInt8>
    }

    extension `Parser.Many.Separated Tests`.`Parser.Many.Separated`.`Edge Case` {
        private typealias Take = CursorParserTest.Take

        @Test
        func `half a separator is given back when it is rejected`() throws {
            let parser = Parser::Parser.Many.Separated(Take(1), separator: Take(2), rejected: { _ in true }, separatorRejected: { _ in true })
            var input: ArraySlice<UInt8> = [1, 0, 0, 2, 9]
            #expect(try parser.parse(&input) == [[1], [2]])
            #expect(input == [9])
        }

        @Test
        func `each failure that is no rejection says which part failed`() {
            func seen(_ range: ClosedRange<Int>, _ input: ArraySlice<UInt8>) -> Seen? {
                let parser = Parser::Parser.Many.Separated(
                    range,
                    Take(1),
                    separator: Take(2),
                    rejected: { _ in false },
                    separatorRejected: { _ in false }
                )
                var input = input
                do throws(Parser::Parser.Many<ArraySlice<UInt8>, Take>.Separated<Take>.Error) {
                    _ = try parser.parse(&input)
                    return nil
                } catch {
                    switch error {
                    case .invalidBounds: return Seen(error: "bounds", rest: input)
                    case .noProgress: return Seen(error: "progress", rest: input)
                    case .countTooLow: return Seen(error: "count", rest: input)
                    case .element: return Seen(error: "element", rest: input)
                    case .separator: return Seen(error: "separator", rest: input)
                    }
                }
            }
            #expect(seen(0...2, [1, 0, 0, 2]) == nil)
            #expect(seen(0...2, []) == Seen(error: "element", rest: []))
            #expect(seen(0...2, [1, 0, 0]) == Seen(error: "element", rest: []))
            #expect(seen(0...2, [1, 0]) == Seen(error: "separator", rest: []))
            #expect(seen(-1...2, [1]) == Seen(error: "bounds", rest: [1]))
        }

        @Test
        func `bounds in the wrong order are refused`() {
            var input: ArraySlice<UInt8> = [1]
            let separated = Parser::Parser.Many.Separated(
                minimum: 2,
                maximum: 1,
                element: Take(1),
                separator: Take(1),
                rejected: { _ in true },
                separatorRejected: { _ in true }
            )
            #expect(throws: Parser::Parser.Many<ArraySlice<UInt8>, Take>.Separated<Take>.Error.invalidBounds) { try separated.parse(&input) }
            let many = Parser::Parser.Many<ArraySlice<UInt8>, Take>(minimum: 2, maximum: 1, element: Take(1), rejected: { _ in true })
            #expect(throws: Parser::Parser.Many<ArraySlice<UInt8>, Take>.Error.invalidBounds) { try many.parse(&input) }
            #expect(input == [1])
        }
    }
#endif
