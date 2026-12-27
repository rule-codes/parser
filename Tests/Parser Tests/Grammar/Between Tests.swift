#if Either
    import Parser
    import Testing

    enum `Parser.Between Tests` {}

    extension `Parser.Between Tests` {
        @Suite
        struct `Between` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    private struct CharParser: Parsing, Sendable {

        let byte: UInt8
    }

    extension CharParser {
        typealias Input = Substring.UTF8View
        typealias Output = Void
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) {
            guard input.first == byte else {
                throw .predicateFailed(description: "\(byte)")
            }
            input.removeFirst()
        }
    }

    private struct ContentParser: Parsing, Sendable {
    }

    extension ContentParser {
        typealias Input = Substring.UTF8View
        typealias Output = Int
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) -> Int {
            var count = 0
            while let byte = input.first, byte != UInt8(ascii: ")"), byte != UInt8(ascii: "]") {
                input.removeFirst()
                count += 1
            }
            guard count > 0 else {
                throw .predicateFailed(description: "content")
            }
            return count
        }
    }

    extension `Parser.Between Tests`.`Between`.Unit {
        @Test
        func `matched parentheses`() throws {
            let open = CharParser(byte: UInt8(ascii: "("))
            let close = CharParser(byte: UInt8(ascii: ")"))
            let content = ContentParser()
            let parser = content.between(open, close)
            var input = "(abc)"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == 3)
            #expect(input.isEmpty)
        }

        @Test
        func `matched brackets`() throws {
            let open = CharParser(byte: UInt8(ascii: "["))
            let close = CharParser(byte: UInt8(ascii: "]"))
            let content = ContentParser()
            let parser = content.between(open, close)
            var input = "[xyz]rest"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == 3)
            #expect(input.first == UInt8(ascii: "r"))
        }
    }

    extension `Parser.Between Tests`.`Between`.`Edge Case` {
        @Test
        func `missing open delimiter fails`() {
            let open = CharParser(byte: UInt8(ascii: "("))
            let close = CharParser(byte: UInt8(ascii: ")"))
            let content = ContentParser()
            let parser = content.between(open, close)
            var input = "abc)"[...].utf8

            #expect(throws: (any Swift.Error).self) {
                try parser.parse(&input)
            }
        }

        @Test
        func `missing close delimiter fails`() {
            let open = CharParser(byte: UInt8(ascii: "("))
            let close = CharParser(byte: UInt8(ascii: ")"))
            let content = ContentParser()
            let parser = content.between(open, close)
            var input = "(abc"[...].utf8

            #expect(throws: (any Swift.Error).self) {
                try parser.parse(&input)
            }
        }
    }

    private struct Digit: Parsing {
        func parse(_ input: inout Substring.UTF8View) throws(Parser.Match.Error) -> UInt8 {
            guard let byte = input.first, (48...57).contains(byte) else { throw .predicateFailed(description: "digit") }
            input.removeFirst()
            return byte - 48
        }
    }

    extension `Parser.Between Tests`.`Between`.`Edge Case` {
        @Test
        func `each part fails in its own place`() {
            func failure(_ text: String) -> Int? {
                var input = Substring(text).utf8
                do throws(Either<Either<Parser.Match.Error, Parser.Match.Error>, Parser.Match.Error>) {
                    _ = try Digit().between(CharParser(byte: 40), CharParser(byte: 41)).parse(&input)
                    return nil
                } catch {
                    switch error {
                    case .left(.left): return 0
                    case .left(.right): return 1
                    case .right: return 2
                    }
                }
            }
            #expect(failure("(1)") == nil)
            #expect(failure("1)") == 0)
            #expect(failure("(x)") == 1)
            #expect(failure("(1x") == 2)
        }
    }
#endif
