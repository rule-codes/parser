import Cardinal
import Parser
import Testing

@Suite
struct `Parser.Expression.Climbing Tests` {

    @Test
    func `the output of an infix operator reaches its function`() throws {
        #expect(try parse("1+2*3-4") == ("((1+(2*3))-4)", ""))
    }

    @Test
    func `the output of a prefix operator reaches its function`() throws {
        #expect(try parse("-!1+2") == ("((-(!1))+2)", ""))
    }

    @Test(arguments: [
        ("f()", "f()"),
        ("f(1)", "f(1)"),
        ("f(1,2+3,g(4))", "f(1,(2+3),g(4))"),
        ("f(1)(2)", "f(1)(2)"),
        ("1+f(2)*3", "(1+(f(2)*3))"),
        ("f(2)*3+1", "((f(2)*3)+1)"),
    ])
    func `a call takes its arguments`(_ text: String, _ tree: String) throws {
        let result = try parse(text)
        #expect(result == (tree, ""), "got \(result)")
    }

    @Test(arguments: [
        ("a[1]", "a[1]"),
        ("a[1][2][b[3]]", "a[1][2][b[3]]"),
        ("a[i+1](2)[3]", "a[(i+1)](2)[3]"),
        ("1+a[0]*2", "(1+(a[0]*2))"),
        ("a[0]*2+1", "((a[0]*2)+1)"),
        ("-a[0]", "(-a[0])"),
    ])
    func `subscripts chain`(_ text: String, _ tree: String) throws {
        let result = try parse(text)
        #expect(result == (tree, ""), "got \(result)")
    }

    @Test(arguments: [
        ("a?b:c", "(a?b:c)"),
        ("a?b:c?d:e", "(a?b:(c?d:e))"),
        ("a?b?c:d:e", "(a?(b?c:d):e)"),
        ("(a?b:c)?d:e", "((a?b:c)?d:e)"),
        ("a?b?c:d:e?f:g", "(a?(b?c:d):(e?f:g))"),
        ("a|b?c:d", "(a|(b?c:d))"),
        ("a?b:c|d", "((a?b:c)|d)"),
        ("a?b|c:d|e", "((a?(b|c):d)|e)"),
        ("a+b?c+d:e+f", "((a+b)?(c+d):(e+f))"),
        ("a*b?c:d+e*f", "((a*b)?c:(d+(e*f)))"),
        ("a+b?c?d:e+1:f*2", "((a+b)?(c?d:(e+1)):(f*2))"),
        ("f(a?b:c)[d?0:1]?e:g(2)", "(f((a?b:c))[(d?0:1)]?e:g(2))"),
    ])
    func `a conditional has three operands`(_ text: String, _ tree: String) throws {
        let result = try parse(text)
        #expect(result == (tree, ""), "got \(result)")
    }

    @Test
    func `a left-associative conditional takes the one before it as its condition`() throws {
        #expect(try parse("a?b:c?d:e", associativity: .left) == ("((a?b:c)?d:e)", ""))
    }

    @Test
    func `a non-associative conditional does not chain`() throws {
        #expect(try parse("a?b:c?d:e", associativity: .none) == ("(a?b:c)", "?d:e"))
    }

    @Test(arguments: [
        ("a?b", "a", "?b"),
        ("a?b:", "a", "?b:"),
        ("a?:c", "a", "?:c"),
        ("a+b?c+d", "(a+b)", "?c+d"),
        ("a?b?c:d", "a", "?b?c:d"),
        ("a?b:c?d", "(a?b:c)", "?d"),
        ("1+a?b", "(1+a)", "?b"),
    ])
    func `a conditional without its second part gives back its first`(
        _ text: String,
        _ tree: String,
        _ rest: String
    ) throws {
        #expect(try parse(text) == (tree, rest))
    }

    @Test
    func `the longest operator wins between an infix operator and a conditional`() throws {
        #expect(try parse("a??b?c:d") == ("((a??b)?c:d)", ""))
    }

    @Test
    func `a function of the operands alone leaves the outputs aside`() throws {
        let parser = Parser.Expression.Climbing(
            atom: Atom(),
            operators: [],
            ternary: [
                .init(opening: Token(.symbol("?")), closing: Token(.symbol(":")), precedence: 1, associativity: .right) {
                    "\($0)\($1)\($2)"
                }
            ]
        )
        var input = Substring("a?b:c").utf8
        #expect(try parser.parse(&input) == "abc")
    }

    @Test
    func `a long chain of conditionals does not overflow the stack`() throws {
        var right = Substring("1" + String(repeating: "?1:1", count: 100_000)).utf8
        var deep = Substring(String(repeating: "1?", count: 100_000) + "1" + String(repeating: ":1", count: 100_000)).utf8
        let parser = Parser.Expression.Climbing(
            atom: Atom(),
            operators: [],
            ternary: [
                .init(opening: Token(.symbol("?")), closing: Token(.symbol(":")), precedence: 1, associativity: .right) {
                    first,
                    _,
                    _ in first
                }
            ]
        )
        #expect(try parser.parse(&right) == "1")
        #expect(right.isEmpty)
        #expect(try parser.parse(&deep) == "1")
        #expect(deep.isEmpty)
    }
}

private struct Atom: Parsing {
    typealias Input = Substring.UTF8View
    typealias Output = String
    typealias Failure = Parser.Match.Error

    func parse(_ input: inout Input) throws(Failure) -> String {
        guard let byte = input.first else { throw .predicateFailed(description: "operand") }
        if byte == UInt8(ascii: "(") {
            input.removeFirst()
            let inner = try grammar().parse(&input)
            _ = try Token(.symbol(")")).parse(&input)
            return inner
        }
        let character = Character(UnicodeScalar(byte))
        guard character.isLetter || character.isNumber else { throw .predicateFailed(description: "operand") }
        input.removeFirst()
        return String(character)
    }
}

private struct Token: Parsing {
    typealias Input = Substring.UTF8View
    typealias Output = [String]
    typealias Failure = Parser.Match.Error

    enum Kind {
        case symbol(String)
        case call
        case index
    }

    let kind: Kind

    init(_ kind: Kind) {
        self.kind = kind
    }

    func parse(_ input: inout Input) throws(Failure) -> [String] {
        switch kind {
        case .symbol(let text):
            try take(text, &input)
            return [text]

        case .call:
            try take("(", &input)
            var arguments: [String] = []
            while input.first != UInt8(ascii: ")") {
                arguments.append(try grammar().parse(&input))
                if input.first == UInt8(ascii: ",") {
                    input.removeFirst()
                }
            }
            try take(")", &input)
            return arguments

        case .index:
            try take("[", &input)
            let index = try grammar().parse(&input)
            try take("]", &input)
            return [index]
        }
    }

    func take(_ text: String, _ input: inout Input) throws(Failure) {
        guard input.starts(with: text.utf8) else { throw .predicateFailed(description: text) }
        input.removeFirst(text.utf8.count)
    }
}

private func grammar(
    associativity: Parser.Expression.Associativity = .right
) -> Parser.Expression.Climbing<Atom, Token> {
    let operators: [(String, Parser.Expression.Operator<String, Token>)] = [
        ("|", binary("|", 1)),
        ("??", binary("??", 3)),
        ("+", binary("+", 4)),
        ("-", binary("-", 4)),
        ("*", binary("*", 5)),
    ]
    return Parser.Expression.Climbing(
        atom: Atom(),
        operators: operators.map(\.1),
        prefix: [
            .init(parser: Token(.symbol("-"))) { symbol, operand in "(\(symbol[0])\(operand))" },
            .init(parser: Token(.symbol("!"))) { symbol, operand in "(\(symbol[0])\(operand))" },
        ],
        postfix: [
            .init(parser: Token(.call)) { callee, arguments in "\(callee)(\(arguments.joined(separator: ",")))" },
            .init(parser: Token(.index)) { base, index in "\(base)[\(index[0])]" },
        ],
        ternary: [
            .init(
                opening: Token(.symbol("?")),
                closing: Token(.symbol(":")),
                precedence: 2,
                associativity: associativity
            ) { condition, opening, first, closing, second in
                "(\(condition)\(opening[0])\(first)\(closing[0])\(second))"
            }
        ]
    )
}

private func binary(_ symbol: String, _ precedence: Cardinal) -> Parser.Expression.Operator<String, Token> {
    .init(parser: Token(.symbol(symbol)), precedence: precedence, associativity: .left) { "(\($0)\($1[0])\($2))" }
}

private func parse(
    _ text: String,
    associativity: Parser.Expression.Associativity = .right
) throws -> (String, String) {
    var input = Substring(text).utf8
    let output = try grammar(associativity: associativity).parse(&input)
    return (output, String(decoding: input, as: UTF8.self))
}

extension `Parser.Expression.Climbing Tests` {

    @Test
    func `a conditional whose opening begins with an infix operator is found from the same place`() throws {
        let parser = Parser.Expression.Climbing(
            atom: Atom(),
            operators: [binary("?", 3)],
            ternary: [
                .init(opening: Token(.symbol("??")), closing: Token(.symbol(":")), precedence: 1, associativity: .right) {
                    "(\($0) then \($1) else \($2))"
                }
            ]
        )
        var input = Substring("a??b?c:d").utf8
        #expect(try parser.parse(&input) == "(a then (b?c) else d)")
        #expect(input.isEmpty)
    }

    @Test
    func `a prefix symbol without an operand is read again as an operand`() throws {
        let sign = Parser.Witness<Substring.UTF8View, String, Parser.Match.Error> { input throws(Parser.Match.Error) in
            guard let byte = input.popFirst() else { throw .predicateFailed(description: "operand") }
            guard byte != UInt8(ascii: "!") else { throw .predicateFailed(description: "operand") }
            return String(UnicodeScalar(byte))
        }
        let parser = Parser.Expression.Climbing(
            atom: sign,
            operators: [],
            prefix: [.init(parser: Token(.symbol("-"))) { symbol, operand in "(\(symbol[0])\(operand))" }]
        )
        for (text, tree, rest) in [("--", "(--)", ""), ("-", "-", ""), ("-!", "-", "!")] {
            var input = Substring(text).utf8
            #expect(try parser.parse(&input) == tree)
            #expect(String(Substring(input)) == rest)
        }
    }
}
