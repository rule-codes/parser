#if Repetition && Append && Skip && Pair && Map && Optic && Choice && Always && CollectionLeaves && Machine
    import Always
    import Cardinal
    import Collection
    import Either
    import Map
    import Optic
    import Pair
    import Parser
    import Skip
    import Testing

    private enum Missing: Swift.Error, Equatable {
        case digit
    }

    private enum Absent: Swift.Error, Equatable {
        case comma
    }

    private typealias Digit = Parser.Witness<Substring, Int, Missing>
    private typealias Comma = Parser.Witness<Substring, Character, Absent>

    private func digit() -> Digit {
        Digit { (input: inout Substring) throws(Missing) -> Int in
            guard let value = input.first?.wholeNumberValue else { throw .digit }
            input.removeFirst()
            return value
        }
    }

    private func comma() -> Comma {
        Comma { (input: inout Substring) throws(Absent) -> Character in
            guard input.first == "," else { throw .comma }
            return input.removeFirst()
        }
    }

    @Suite
    struct `Combinator Tests` {

        @Test
        func `a whole input parses to the end or names what is left`() throws {
            let source = Collection.Slice.Bounded<UInt8>([1, 2])
            let all = try Parser.Rest<Collection.Slice.Bounded<UInt8>>().parse(source)
            #expect(all.count == source.count)

            try Parser.End<Collection.Slice.Bounded<UInt8>>().parse(Collection.Slice.Bounded<UInt8>([]))
            #expect(throws: Parser.End<Collection.Slice.Bounded<UInt8>>.Error.self) {
                try Parser.End<Collection.Slice.Bounded<UInt8>>().parse(source)
            }
        }

        @Test
        func `appended parsers of one failure report it from either side`() {
            let parser = Append<Int, Int, (Int, Int), Missing> { head, last in (head, last) }.parser(digit(), digit())
            for text in ["x", "1x"] {
                var input = text[...]
                #expect(throws: Missing.digit) { _ = try parser.parse(&input) }
            }
        }

        @Test
        func `skipping keeps the first output and reports which side failed`() throws {
            let mixed = Skip<Int, Character>().parser(digit(), comma())
            var input: Substring = "1,"
            #expect(try mixed.parse(&input) == 1)
            var first: Substring = "x"
            #expect(throws: Either<Missing, Absent>.left(.digit)) { _ = try mixed.parse(&first) }
            var second: Substring = "1x"
            #expect(throws: Either<Missing, Absent>.right(.comma)) { _ = try mixed.parse(&second) }

            let alike = Skip<Int, Int>().parser(digit(), digit())
            for text in ["x", "1x"] {
                var rest = text[...]
                #expect(throws: Missing.digit) { _ = try alike.parse(&rest) }
            }
        }

        @Test
        func `a backtracking parser restores the input its upstream consumed before failing`() {
            let pair = Append<Int, Int, (Int, Int), Missing> { head, last in (head, last) }.parser(digit(), digit())
            for parser in [Parser.Backtracking(pair), pair.backtracking()] {
                var input: Substring = "1x"
                #expect(throws: Missing.digit) { _ = try parser.parse(&input) }
                #expect(input == "1x")
            }
        }

        @Test
        func `an empty builder block succeeds without consuming`() {
            let nothing = Parser.Witness<Substring, Void, Never> {}
            var input: Substring = "a"
            nothing.parse(&input)
            #expect(input == "a")
        }

        @Test
        func `mapping leaves the upstream failure as it is or as it is told`() {
            var input: Substring = "x"

            let renamed = Map<Int, Int, Absent> { $0 }.parser(digit(), failure: { _ in .comma })
            #expect(throws: Absent.comma) { _ = try renamed.parse(&input) }

            let kept = Map<Int, Int, Missing> { $0 }.parser(digit())
            #expect(throws: Missing.digit) { _ = try kept.parse(&input) }
        }

        @Test
        func `a pair of parsers of one failure reports it from either side`() {
            let parser = Pair(digit(), digit()).parser()
            for text in ["x", "1x"] {
                var input = text[...]
                #expect(throws: Missing.digit) { _ = try parser.parse(&input) }
            }
        }

        @Test
        func `an optic adapts the output of a parser`() throws {
            let twice = Optic<Int, Int, Int, Int>.Adapter(forward: { $0 * 2 }, backward: { $0 / 2 })
            var input: Substring = "4"
            #expect(try digit().map(forward: twice).parse(&input) == 8)
        }

        @Test
        func `an optic prism keeps a match and hands a miss to the failure`() throws {
            let even = Optic<Int, Int, Int, Int>.Prism(
                match: { $0.isMultiple(of: 2) ? .right($0) : .left($0) },
                embed: { $0 }
            )
            let infallible = Parser.Witness<Substring, Int, Never> { input in input.removeFirst().wholeNumberValue ?? 1 }

            var matched: Substring = "2"
            let trusted = digit().map(matching: even, failure: { (odd: Int) -> Never in preconditionFailure("\(odd) is odd") })
            #expect(try trusted.parse(&matched) == 2)

            var input: Substring = "231"
            let strict = infallible.map(matching: even, failure: { (_: Int) -> Missing in .digit })
            #expect(try strict.parse(&input) == 2)
            #expect(throws: Missing.digit) { _ = try strict.parse(&input) }

            var other: Substring = "21"
            let either = digit().map(matching: even, failure: { (_: Int) -> Absent in .comma })
            #expect(try either.parse(&other) == 2)
            #expect(throws: Either<Missing, Absent>.right(.comma)) { _ = try either.parse(&other) }
        }

        @Test
        func `repetition stops at a rejected element and keeps the bounds it was given`() throws {
            let rejected: (Missing) -> Bool = { _ in true }
            let parsers = [
                Parser.Many(minimum: Cardinal(UInt(1)), maximum: Cardinal(UInt(2)), element: digit(), rejected: rejected),
                Parser.Many(1..., digit(), rejected: rejected),
            ]
            for (parser, expected) in zip(parsers, [[1, 2], [1, 2, 3]]) {
                var input: Substring = "123x"
                #expect(try parser.parse(&input) == expected)
            }
        }

        @Test
        func `separated repetition takes elements between separators`() throws {
            typealias Separated = Parser.Many<Substring, Digit>.Separated<Comma>
            let element: (Missing) -> Bool = { _ in true }
            let separator: (Absent) -> Bool = { _ in true }
            let parsers: [Separated] = [
                Separated(
                    minimum: Cardinal(UInt(1)),
                    maximum: Cardinal(UInt(9)),
                    element: digit(),
                    separator: comma(),
                    rejected: element,
                    separatorRejected: separator
                ),
                Separated(1..., digit(), separator: comma(), rejected: element, separatorRejected: separator),
                Separated(1..., rejected: element, separatorRejected: separator, element: { digit() }, separator: { comma() }),
                Separated(1...9, rejected: element, separatorRejected: separator, element: { digit() }, separator: { comma() }),
            ]
            for parser in parsers {
                var input: Substring = "1,2;"
                #expect(try parser.parse(&input) == [1, 2])
                #expect(input == ";")
            }
        }
    }
#endif
