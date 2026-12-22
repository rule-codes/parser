#if Machine
    import Cardinal
    import Machine
    import Parser
    import Testing

    private struct Failed: Swift::Error {}

    private struct Text: Parsing, Sendable {
        let text: String

        func parse(_ input: inout Sample.Input) throws(Failed) {
            for byte in text.utf8 {
                guard input.first == byte else { throw Failed() }
                input.advance()
            }
        }
    }

    private struct Numeral: Parsing {
        func parse(_ input: inout Sample.Input) throws(Failed) -> Int {
            guard let byte = input.first, byte >= 48, byte <= 57 else { throw Failed() }
            input.advance()
            return Int(byte - 48)
        }
    }

    private struct Sum: Parsing {
        func parse(_ input: inout Sample.Input) throws(Failed) -> Int {
            try Numeral().chain.left(Text(text: "+")) { a, _, b in a + b }.parse(&input)
        }
    }

    private typealias Grammar = Parser.Machine.Prepared<Sample.Input, Int, Failed>

    private func nesting(_ pairs: [(String, String)], otherwise: String) -> Grammar {
        Parser.Machine.recursive { builder, me in
            var branches: [Parser.Machine.Expression<Sample.Input, Failed, Int>] = []
            for (open, close) in pairs {
                let opening = Parser.Machine.leaf(Text(text: open), in: &builder)
                let inner = me.expression(in: &builder)
                let head = Parser.Machine.sequence(opening, inner, combine: { (_: Void, depth: Int) in depth }, in: &builder)
                let closing = Parser.Machine.leaf(Text(text: close), in: &builder)
                branches.append(
                    Parser.Machine.sequence(head, closing, combine: { (depth: Int, _: Void) in depth + 1 }, in: &builder)
                )
            }
            let last = Parser.Machine.leaf(Text(text: otherwise), in: &builder).map({ (_: Void) in 0 }, in: &builder)
            return branches.count == 1
                ? Parser.Machine.choice(branches[0], last, in: &builder)
                : Parser.Machine.choice(branches[0], branches[1], last, in: &builder)
        }
    }

    @Suite
    struct `Parser.Machine.Reuse Tests` {

        @Test
        func `a leaf that looks past where it stops is parsed again after an edit`() throws {
            var context = Sum().prepared().incremental
            var original = Sample.Input(utf8: "1+x")
            #expect(try context(&original) == 1)

            context.invalidate(.init(replaced: 2..<3, end: 3))
            var edited = Sample.Input(utf8: "1+2")
            #expect(try context(&edited) == 3)
            #expect(edited.position == 3)
        }

        @Test(arguments: [(4, "((((x))))"), (5, "((((x))))"), (7, "((((((x))))))")])
        func `a result cut by the depth limit is not reused at another depth`(limit: Int, text: String) throws {
            let grammar = nesting([("(", ")"), ("((", "))")], otherwise: "x")
                .limited(depth: Cardinal(UInt(limit))) { _ in Failed() }

            var direct = Sample.Input(utf8: text)
            let expected = try grammar.parse(&direct)

            var context = grammar.incremental
            var input = Sample.Input(utf8: text)
            #expect(try context(&input) == expected)
            #expect(input.position == direct.position)
        }

        @Test(arguments: [1, 3, 10])
        func `a depth limit of n allows n levels`(levels: Int) throws {
            let grammar = nesting([("(", ")")], otherwise: "")
                .limited(depth: Cardinal(UInt(levels))) { _ in Failed() }
            let text = String(repeating: "(", count: levels) + String(repeating: ")", count: levels)

            var direct = Sample.Input(utf8: text)
            #expect(try grammar.parse(&direct) == levels)

            var context = grammar.incremental
            var input = Sample.Input(utf8: text)
            #expect(try context(&input) == levels)
        }
    }
#endif
