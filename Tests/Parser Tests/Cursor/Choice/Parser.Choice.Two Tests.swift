#if Choice && Repetition && IteratorLeaves && Always && Map && FlatMap && Either
    import Parser
    import Checkpoint
    import Cursor
    import Testing

    enum `Parser.Choice.Two Tests` {}

    extension `Parser.Choice.Two Tests` {
        @Suite
        struct `Parser.Choice.Two` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `Parser.Choice.Two Tests`.`Parser.Choice.Two`.Unit {
        @Test
        func `returns first parser result when it succeeds`() throws(any Swift::Error) {
            let parser = Parser::Parser.Choice.Two(
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x41 }.map { _ in "A" },
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x42 }.map { _ in "B" },
                rejectFirst: { _ in true },
                rejectSecond: { _ in true }
            )
            var input = ArraySlice<UInt8>([0x41])

            let result = try parser.parse(&input)

            #expect(result == "A")
        }

        @Test
        func `falls back to second parser when first fails`() throws(any Swift::Error) {
            let parser = Parser::Parser.Choice.Two(
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x41 }.map { _ in "A" },
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x42 }.map { _ in "B" },
                rejectFirst: { _ in true },
                rejectSecond: { _ in true }
            )
            var input = ArraySlice<UInt8>([0x42])

            let result = try parser.parse(&input)

            #expect(result == "B")
        }
    }

    extension `Parser.Choice.Two Tests`.`Parser.Choice.Two`.`Edge Case` {
        @Test
        func `fails when both alternatives fail`() {
            let parser = Parser::Parser.Choice.Two(
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x41 },
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0x42 },
                rejectFirst: { _ in true },
                rejectSecond: { _ in true }
            )
            var input = ArraySlice<UInt8>([0x43])

            #expect(throws: (any Swift::Error).self) {
                try parser.parse(&input)
            }
        }

        @Test
        func `backtracks first attempt before trying second`() throws(any Swift::Error) {
            let parser = Parser::Parser.Choice.Two(
                Parser::Parser.First.Where<ArraySlice<UInt8>> { $0 == 0xFF }.map { _ in "first" },
                Parser::Parser.First.Element<ArraySlice<UInt8>>().map { _ in "second" },
                rejectFirst: { _ in true },
                rejectSecond: { _ in true }
            )
            var input = ArraySlice<UInt8>([0x42])

            let result = try parser.parse(&input)

            #expect(result == "second")
            #expect(input.isEmpty)
        }
    }

    extension `Parser.Choice.Two Tests`.`Parser.Choice.Two`.`Edge Case` {
        @Test
        func `a failure that is no rejection ends the choice where it stands`() {
            func failure(first: Bool, second: Bool) -> (part: Int, rest: ArraySlice<UInt8>) {
                let parser = Parser::Parser.Choice.Two(
                    CursorParserTest.Take(2),
                    CursorParserTest.Take(3),
                    rejectFirst: { _ in first },
                    rejectSecond: { _ in second }
                )
                var input = ArraySlice<UInt8>([1])
                do throws(Parser::Parser.Choice.Two<CursorParserTest.Take, CursorParserTest.Take>.Error) {
                    _ = try parser.parse(&input)
                    return (0, input)
                } catch {
                    switch error {
                    case .first: return (1, input)
                    case .second: return (2, input)
                    case .rejected: return (3, input)
                    }
                }
            }
            #expect(failure(first: false, second: true) == (1, []))
            #expect(failure(first: true, second: false) == (2, []))
            #expect(failure(first: true, second: true) == (3, [1]))
        }
    }
#endif
