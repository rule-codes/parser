#if Either
    import Parser
    import Testing

    enum `Parser.Separated Tests` {}

    extension `Parser.Separated Tests` {
        @Suite
        struct `Separated` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    private struct DigitParser: Parsing, Sendable {
    }

    extension DigitParser {
        typealias Input = Substring.UTF8View
        typealias Output = Int
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) -> Int {
            guard let byte = input.first,
                byte >= UInt8(ascii: "0"),
                byte <= UInt8(ascii: "9")
            else {
                throw .predicateFailed(description: "digit")
            }
            input.removeFirst()
            return Int(byte - UInt8(ascii: "0"))
        }
    }

    private struct CommaParser: Parsing, Sendable {
    }

    extension CommaParser {
        typealias Input = Substring.UTF8View
        typealias Output = Void
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) {
            guard input.first == UInt8(ascii: ",") else {
                throw .predicateFailed(description: ",")
            }
            input.removeFirst()
        }
    }

    private struct DoubleColonParser: Parsing, Sendable {
    }

    extension DoubleColonParser {
        typealias Input = Substring.UTF8View
        typealias Output = Void
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) {
            guard input.first == UInt8(ascii: ":") else {
                throw .predicateFailed(description: "::")
            }
            input.removeFirst()
            guard input.first == UInt8(ascii: ":") else {
                throw .predicateFailed(description: "::")
            }
            input.removeFirst()
        }
    }

    extension `Parser.Separated Tests`.`Separated`.Unit {
        @Test
        func `basic CSV-like separation`() throws {
            let parser = DigitParser().separated(by: CommaParser())
            var input = "1,2,3"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [1, 2, 3])
            #expect(input.isEmpty)
        }

        @Test
        func `single element`() throws {
            let parser = DigitParser().separated(by: CommaParser())
            var input = "5"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [5])
        }

        @Test
        func `trailing separator allowed`() throws {
            let parser = DigitParser().separated(by: CommaParser(), trailing: .allowed)
            var input = "1,2,"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [1, 2])
            #expect(input.isEmpty)
        }

        @Test
        func `trailing separator not consumed when disallowed`() throws {
            let parser = DigitParser().separated(by: CommaParser())
            var input = "1,2,"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [1, 2])
            #expect(input.first == UInt8(ascii: ","))
        }
    }

    extension `Parser.Separated Tests`.`Separated`.`Edge Case` {
        @Test
        func `empty input returns empty array`() throws {
            let parser = DigitParser().separated(by: CommaParser())
            var input = ""[...].utf8

            let result = try parser.parse(&input)

            #expect(result.isEmpty)
        }

        @Test
        func `minimum enforced`() {
            let parser = Parser.Separated(
                element: DigitParser(),
                separator: CommaParser(),
                minimum: 3
            )
            var input = "1,2"[...].utf8

            #expect(throws: (any Swift.Error).self) {
                try parser.parse(&input)
            }
        }

        @Test
        func `maximum caps elements`() throws {
            let parser = Parser.Separated(
                element: DigitParser(),
                separator: CommaParser(),
                maximum: 2
            )
            var input = "1,2,3,4"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [1, 2])
            #expect(input.first == UInt8(ascii: ","))
        }

        @Test
        func `no match when element fails`() throws {
            let parser = DigitParser().separated(by: CommaParser())
            var input = "abc"[...].utf8

            let result = try parser.parse(&input)

            #expect(result.isEmpty)
        }

        @Test
        func `separator partially consumes before failing, input is restored`() throws {
            let parser = DigitParser().separated(by: DoubleColonParser())
            var input = "1:2"[...].utf8

            let result = try parser.parse(&input)

            #expect(result == [1])
            #expect(String(decoding: input, as: UTF8.self) == ":2")
        }

        @Test
        func `first element partially consumes before failing, input is restored`() throws {
            let parser = DoubleColonParser().separated(by: CommaParser())
            var input = ":x"[...].utf8

            let result: [Void] = try parser.parse(&input)

            #expect(result.isEmpty)
            #expect(String(decoding: input, as: UTF8.self) == ":x")
        }

        @Test
        func `allowed trailing element partially consumes before failing, input is restored`() throws {
            let parser = DoubleColonParser().separated(by: CommaParser(), trailing: .allowed)
            var input = "::,:x"[...].utf8

            let result: [Void] = try parser.parse(&input)

            #expect(result.count == 1)
            #expect(String(decoding: input, as: UTF8.self) == ":x")
        }
    }

    extension `Parser.Separated Tests`.`Separated`.`Edge Case` {
        private typealias Constraint = Parser.Constraint.Error

        @Test(arguments: ["", "x"])
        func `no element is too few where one is needed`(text: String) {
            let parser = Parser.Separated(element: DigitParser(), separator: CommaParser(), minimum: 2)
            var input = Substring(text).utf8
            #expect(throws: Either<Constraint, Parser.Match.Error>.left(.countTooLow(expected: 2, got: 0))) {
                _ = try parser.parse(&input)
            }
        }

        @Test
        func `a maximum of zero below the minimum is too few`() {
            let parser = Parser.Separated(element: DigitParser(), separator: CommaParser(), minimum: 1, maximum: 0)
            var input = Substring("1,2").utf8
            #expect(throws: Either<Constraint, Parser.Match.Error>.left(.countTooLow(expected: 1, got: 0))) {
                _ = try parser.parse(&input)
            }
        }

        @Test(arguments: [("1,2", ""), ("1,2x", "x"), ("1,2,", ""), ("1,2,x", "x"), ("1,2,3", ",3")])
        func `an allowed trailing separator is taken after the last element only`(text: String, rest: String) throws {
            let parser = Parser.Separated(element: DigitParser(), separator: CommaParser(), maximum: 2, trailing: .allowed)
            var input = Substring(text).utf8
            #expect(try parser.parse(&input) == [1, 2])
            #expect(String(Substring(input)) == rest)
        }
    }

    private struct Pair: Parsing {
        func parse(_ input: inout Substring.UTF8View) throws(Parser.Match.Error) -> Int {
            let first = try DigitParser().parse(&input)
            return first * 10 + (try DigitParser().parse(&input))
        }
    }

    extension `Parser.Separated Tests`.`Separated`.`Edge Case` {
        @Test
        func `half a trailing separator stays in the input`() throws {
            let parser = Parser.Separated(element: DigitParser(), separator: DoubleColonParser(), maximum: 2, trailing: .allowed)
            var input = Substring("1::2:3").utf8
            #expect(try parser.parse(&input) == [1, 2])
            #expect(String(Substring(input)) == ":3")
        }

        @Test
        func `half an element after an allowed trailing separator stays in the input`() throws {
            let parser = Parser.Separated(element: Pair(), separator: CommaParser(), maximum: 2, trailing: .allowed)
            var input = Substring("12,34,5").utf8
            #expect(try parser.parse(&input) == [12, 34])
            #expect(String(Substring(input)) == "5")
        }
    }
#endif
