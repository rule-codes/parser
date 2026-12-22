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
#endif
