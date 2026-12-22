import Cardinal
import Checkpoint
import Parser
import Testing

@Suite
struct `Backtracking Tests` {

    @Test
    func `a lower precedence operator does not reopen a non-associative one`() throws {
        let result = try parse("1&2<3<4", operators: [binary("&", 1, .left), binary("<", 5, .none)])
        #expect(result == ("(1&(2<3))", "<4"))
    }

    @Test
    func `the longest operator wins over one of higher precedence`() throws {
        let result = try parse("0||1", operators: [binary("|", 3, .left), binary("||", 1, .left)])
        #expect(result == ("(0||1)", ""))
    }

    @Test
    func `postfix operators repeat in any order`() throws {
        let postfix: [Parser.Expression.Postfix<String, Lit>] = [
            .init(parser: Lit("!")) { "\($0)!" },
            .init(parser: Lit("?")) { "\($0)?" },
        ]
        #expect(try parse("3!!+1", operators: [binary("+", 1, .left)], postfix: postfix) == ("(3!!+1)", ""))
        #expect(try parse("3?!", postfix: postfix) == ("3?!", ""))
    }

    @Test
    func `overlapping prefixes on a failing input end`() {
        let prefix: [Parser.Expression.Prefix<String, Lit>] = [
            .init(parser: Lit("--")) { "d\($0)" },
            .init(parser: Lit("-")) { "n\($0)" },
        ]
        #expect(throws: Parser.Match.Error.self) {
            _ = try parse(String(repeating: "-", count: 40) + "x", prefix: prefix)
        }
    }

    @Test
    func `a long prefix or right-associative chain does not overflow the stack`() throws {
        var negated = Substring(String(repeating: "-", count: 1_000_000) + "1").utf8
        let signs = Parser.Expression.Climbing(
            atom: Digit(),
            operators: [Parser.Expression.Operator<Int, Lit>](),
            prefix: [.init(parser: Lit("-")) { -$0 }]
        )
        #expect(try signs.parse(&negated) == 1)

        var powers = Substring("1" + String(repeating: "^1", count: 1_000_000)).utf8
        let power = Parser.Expression.Climbing(
            atom: Digit(),
            operators: [.init(parser: Lit("^"), precedence: 1, associativity: .right) { a, _ in a }]
        )
        #expect(try power.parse(&powers) == 1)
        #expect(powers.isEmpty)
    }

    @Test
    func `the largest precedence is a precedence`() throws {
        let result = try parse("1+2", operators: [binary("+", Cardinal(UInt.max), .left)])
        #expect(result == ("(1+2)", ""))
    }

    @Test
    func `a long right chain does not overflow the stack`() throws {
        var input = Substring("1" + String(repeating: "^1", count: 1_000_000)).utf8
        #expect(try Digit().chain.right(Lit("^"), combine: { a, _, _ in a }).parse(&input) == 1)
        #expect(input.isEmpty)
    }

    @Test
    func `a left chain gives back the operator it could not use`() throws {
        var input = Shared("1+x")
        let sum = SharedDigit().chain.left(SharedByte(byte: UInt8(ascii: "+"))) { a, _, b in a + b }
        #expect(try sum.parse(&input) == 1)
        #expect(input.position == 1)
    }

    #if Either
        @Test
        func `a separated list gives back the separator it could not use`() throws {
            var input = Shared("1,x")
            let list = SharedDigit().separated(by: SharedByte(byte: UInt8(ascii: ",")))
            #expect(try list.parse(&input) == [1])
            #expect(input.position == 1)
        }
    #endif
}

private struct Digit: Parsing {
    typealias Input = Substring.UTF8View
    typealias Output = Int
    typealias Failure = Parser.Match.Error

    func parse(_ input: inout Input) throws(Failure) -> Int {
        guard let byte = input.first, byte >= 48, byte <= 57 else {
            throw .predicateFailed(description: "digit")
        }
        input.removeFirst()
        return Int(byte - 48)
    }
}

private struct Lit: Parsing {
    typealias Input = Substring.UTF8View
    typealias Output = Void
    typealias Failure = Parser.Match.Error

    let text: String

    init(_ text: String) {
        self.text = text
    }

    func parse(_ input: inout Input) throws(Failure) {
        guard input.starts(with: text.utf8) else {
            throw .predicateFailed(description: text)
        }
        input.removeFirst(text.utf8.count)
    }
}

private typealias Term = Parser.Expression.Climbing<Digit, Lit>.Operand

private struct Text: Parsing {
    typealias Input = Substring.UTF8View
    typealias Output = String
    typealias Failure = Parser.Match.Error

    func parse(_ input: inout Input) throws(Failure) -> String {
        String(try Digit().parse(&input))
    }
}

private func binary(
    _ symbol: String,
    _ precedence: Cardinal,
    _ associativity: Parser.Expression.Associativity
) -> Parser.Expression.Operator<String, Lit> {
    .init(parser: Lit(symbol), precedence: precedence, associativity: associativity) {
        "(\($0)\(symbol)\($1))"
    }
}

private func parse(
    _ text: String,
    operators: [Parser.Expression.Operator<String, Lit>] = [],
    prefix: [Parser.Expression.Prefix<String, Lit>] = [],
    postfix: [Parser.Expression.Postfix<String, Lit>] = []
) throws -> (String, String) {
    var input = Substring(text).utf8
    let climbing = Parser.Expression.Climbing(atom: Text(), operators: operators, prefix: prefix, postfix: postfix)
    let output = try climbing.parse(&input)
    return (output, String(decoding: input, as: UTF8.self))
}

private final class Shared: Checkpoint.`Protocol` {
    let bytes: [UInt8]
    var position = 0

    init(_ text: String) {
        bytes = Array(text.utf8)
    }

    var checkpoint: Int { position }

    func seek(to checkpoint: Int) {
        position = checkpoint
    }
}

private struct SharedDigit: Parsing {
    typealias Input = Shared
    typealias Output = Int
    typealias Failure = Parser.Match.Error

    func parse(_ input: inout Shared) throws(Failure) -> Int {
        guard input.position < input.bytes.count, case 48...57 = input.bytes[input.position] else {
            throw .predicateFailed(description: "digit")
        }
        input.position += 1
        return Int(input.bytes[input.position - 1] - 48)
    }
}

private struct SharedByte: Parsing {
    typealias Input = Shared
    typealias Output = Void
    typealias Failure = Parser.Match.Error

    let byte: UInt8

    func parse(_ input: inout Shared) throws(Failure) {
        guard input.position < input.bytes.count, input.bytes[input.position] == byte else {
            throw .predicateFailed(description: "byte")
        }
        input.position += 1
    }
}

#if Either
    private struct OptionalDigit: Parsing {
        typealias Input = Substring.UTF8View
        typealias Output = Int
        typealias Failure = Parser.Match.Error

        func parse(_ input: inout Input) throws(Failure) -> Int {
            var copy = input
            do throws(Parser.Match.Error) {
                let value = try Digit().parse(&copy)
                input = copy
                return value
            } catch {
                return 0
            }
        }
    }

    private struct OptionalComma: Parsing {
        typealias Input = Substring.UTF8View
        typealias Output = Void
        typealias Failure = Never

        func parse(_ input: inout Input) {
            if input.first == UInt8(ascii: ",") {
                input.removeFirst()
            }
        }
    }
    extension `Backtracking Tests` {

        @Test
        func `an element and a separator that take nothing end the list`() throws {
            var input = Substring("12x").utf8
            #expect(try OptionalDigit().separated(by: OptionalComma()).parse(&input) == [1, 2])
            #expect(String(decoding: input, as: UTF8.self) == "x")
        }

        @Test
        func `a maximum of zero takes nothing`() throws {
            var input = Substring("1,2").utf8
            let none = Parser.Separated(element: Digit(), separator: Lit(","), maximum: 0)
            #expect(try none.parse(&input) == [])
            #expect(String(decoding: input, as: UTF8.self) == "1,2")
        }

        @Test
        func `an allowed trailing separator is taken at the maximum`() throws {
            let two = Parser.Separated(element: Digit(), separator: Lit(","), maximum: 2, trailing: .allowed)
            var trailing = Substring("1,2,").utf8
            #expect(try two.parse(&trailing) == [1, 2])
            #expect(trailing.isEmpty)
            var more = Substring("1,2,3").utf8
            #expect(try two.parse(&more) == [1, 2])
            #expect(String(decoding: more, as: UTF8.self) == ",3")
        }
    }
#endif
