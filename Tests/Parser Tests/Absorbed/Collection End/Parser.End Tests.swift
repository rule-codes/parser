#if CollectionLeaves
    import Collection
    import Parser
    import Testing

    enum `Parser.End Tests` {}

    extension `Parser.End Tests` {
        @Suite
        struct `Parser::End` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `Parser.End Tests`.`Parser::End`.Unit {
        @Test
        func `succeeds on empty input`() throws(any Swift::Error) {
            let parser = Parser::Parser.End<CollectionParserTest.Input>()
            var input: CollectionParserTest.Input = []

            try parser.parse(&input)
        }
    }

    extension `Parser.End Tests`.`Parser::End`.`Edge Case` {
        @Test
        func `fails with remaining input`() {
            let parser = Parser::Parser.End<CollectionParserTest.Input>()
            var input: CollectionParserTest.Input = [0x01, 0x02]

            #expect(throws: Parser::Parser.End<CollectionParserTest.Input>.Error.self) {
                try parser.parse(&input)
            }
        }

        @Test
        func `fails with single remaining byte`() {
            let parser = Parser::Parser.End<CollectionParserTest.Input>()
            var input: CollectionParserTest.Input = [0xFF]

            #expect(throws: Parser::Parser.End<CollectionParserTest.Input>.Error.self) {
                try parser.parse(&input)
            }
        }
    }

    private struct Head: Parsing {
        enum Error: Swift::Error { case empty }

        func parse(_ input: inout CollectionParserTest.Input) throws(Error) -> UInt8 {
            guard let first = input.first else { throw .empty }
            input = input[input.index(after: input.startIndex)...]
            return first
        }
    }

    extension `Parser.End Tests`.`Parser::End`.Unit {
        private typealias End = Parser::Parser.End<CollectionParserTest.Input>.Error

        @Test
        func `a whole input gives the value, the parser's failure or what remains`() throws(any Swift::Error) {
            #expect(try Head().parse([7]) == 7)
            #expect(throws: Either<Head.Error, End>.left(.empty)) { try Head().parse([]) }
            #expect(throws: Either<Head.Error, End>.right(.expectedEnd(remaining: 2))) { try Head().parse([7, 8, 9]) }
        }

        @Test
        func `a parser that fails as the end does keeps one kind of failure`() {
            let none = Parser::Parser.Witness<CollectionParserTest.Input, Int, End> { _ in 1 }
            #expect(throws: End.expectedEnd(remaining: 2)) { try none.parse([8, 9]) }
        }
    }
#endif
