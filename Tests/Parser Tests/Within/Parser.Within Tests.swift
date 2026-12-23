#if CollectionLeaves && Choice
    import Collection
    import Parser
    import Testing

    @Suite
    struct `Parser.Within Tests` {

        @Test
        func `parses the whole output of the outer parser`() throws {
            var input: Substring = "'42',7"
            #expect(try Digits().within(Quoted()).parse(&input) == 42)
            #expect(input == ",7")
        }

        @Test
        func `a failure of the outer parser leaves the input where that parser left it`() {
            var input: Substring = "'42"
            #expect(throws: Nested.Error.outer(.close)) { try Digits().within(Quoted()).parse(&input) }
            #expect(input == "42")
        }

        @Test
        func `an empty input fails in the outer parser`() {
            var input: Substring = ""
            #expect(throws: Nested.Error.outer(.open)) { try Digits().within(Quoted()).parse(&input) }
            #expect(input.isEmpty)
        }

        @Test
        func `a failure of the content leaves the input after the outer parser`() {
            var input: Substring = "'x',7"
            #expect(throws: Nested.Error.content(.digit)) { try Digits().within(Quoted()).parse(&input) }
            #expect(input == ",7")
        }

        @Test
        func `content that is partly unread says how much is left`() {
            var input: Substring = "'42ab',7"
            #expect(throws: Nested.Error.expectedEnd(remaining: 2)) { try Digits().within(Quoted()).parse(&input) }
            #expect(input == ",7")
        }

        @Test(arguments: ["'42", "'x',7", "'42ab',7"])
        func `each failure gives the input back under backtracking`(text: String) {
            var input = Substring(text)
            #expect(throws: Nested.Error.self) { try Digits().within(Quoted()).backtracking().parse(&input) }
            #expect(input == text)
        }

        @Test
        func `content that consumes nothing fits only an empty output`() throws {
            var empty: Substring = "'',7"
            try Nothing().within(Quoted()).parse(&empty)
            #expect(empty == ",7")

            var full: Substring = "'a'"
            #expect(throws: Parser::Parser.Within<Quoted, Nothing>.Error.expectedEnd(remaining: 1)) {
                try Nothing().within(Quoted()).parse(&full)
            }
        }

        @Test
        func `an outer parser that consumes nothing gives the content an empty output`() {
            var input: Substring = "42"
            #expect(throws: Parser::Parser.Within<Blank, Digits>.Error.content(.digit)) {
                try Digits().within(Blank()).parse(&input)
            }
            #expect(input == "42")
        }

        @Test
        func `parses within a collection slice`() throws {
            typealias Before = Parser::Parser.Prefix.Before<CollectionParserTest.Input>
            var input: CollectionParserTest.Input = [1, 2, 3]
            #expect(try Before([4]).within(Before([3])).parse(&input) == [1, 2])
            #expect(input == [3])

            var unread: CollectionParserTest.Input = [1, 2, 3]
            #expect(throws: Parser::Parser.Within<Before, Before>.Error.expectedEnd(remaining: 1)) {
                try Before([2]).within(Before([3])).parse(&unread)
            }
        }
    }

    private typealias Nested = Parser::Parser.Within<Quoted, Digits>

    private struct Quoted: Parsing {
        enum Error: Swift::Error { case open, close }

        func parse(_ input: inout Substring) throws(Error) -> Substring {
            guard input.first == "'" else { throw .open }
            input.removeFirst()
            guard let end = input.firstIndex(of: "'") else { throw .close }
            let content = input[..<end]
            input = input[input.index(after: end)...]
            return content
        }
    }

    private struct Digits: Parsing {
        enum Error: Swift::Error { case digit }

        func parse(_ input: inout Substring) throws(Error) -> Int {
            let digits = input.prefix { $0.isNumber }
            guard let value = Int(digits) else { throw .digit }
            input = input[digits.endIndex...]
            return value
        }
    }

    private struct Nothing: Parsing {
        func parse(_ input: inout Substring) {}
    }

    private struct Blank: Parsing {
        func parse(_ input: inout Substring) -> Substring { input.prefix(0) }
    }
#endif
