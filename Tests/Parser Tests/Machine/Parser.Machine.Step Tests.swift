#if Machine
    import Cardinal
    import Machine
    import Ordinal
    import Parser
    import Testing

    private enum Fault: Swift::Error, Equatable {
        case mismatch
        case refused
        case deep
    }

    private typealias Prepared<Output> = Parser.Machine.Prepared<Sample.Input, Output, Fault>
    private typealias Builder = Parser.Machine.Builder<Sample.Input, Fault>
    private typealias Expression<Output> = Parser.Machine.Expression<Sample.Input, Fault, Output>
    private typealias Value = Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>

    private func byte(_ expected: UInt8, in builder: inout Builder) -> Expression<UInt8> {
        Parser.Machine.leaf(Sample.Match(expected: expected), mapError: { _ in .mismatch }, in: &builder)
    }

    private struct Trace<Output: Equatable>: Equatable {
        let result: Result<Output, Fault>
        let rest: [UInt8]
    }

    private func traces<Output: Equatable>(_ parser: Prepared<Output>, _ bytes: [UInt8]) -> [Trace<Output>] {
        var direct = Sample.Input(bytes)
        let first = Result { () throws(Fault) in try parser.parse(&direct) }
        var memoized = parser.incremental
        var fresh = Sample.Input(bytes)
        let second = Result { () throws(Fault) in try memoized(&fresh) }
        var again = Sample.Input(bytes)
        let third = Result { () throws(Fault) in try memoized(&again) }
        return [
            Trace(result: first, rest: direct.remainingBytes()),
            Trace(result: second, rest: fresh.remainingBytes()),
            Trace(result: third, rest: again.remainingBytes()),
        ]
    }

    private func expect<Output: Equatable>(
        _ parser: Prepared<Output>,
        _ bytes: [UInt8],
        gives output: Output,
        rest: [UInt8],
        location: SourceLocation = #_sourceLocation
    ) {
        let expected = Trace(result: Result<Output, Fault>.success(output), rest: rest)
        #expect(traces(parser, bytes) == [expected, expected, expected], sourceLocation: location)
    }

    private func expect<Output: Equatable>(
        _ parser: Prepared<Output>,
        _ bytes: [UInt8],
        fails failure: Fault,
        location: SourceLocation = #_sourceLocation
    ) {
        #expect(traces(parser, bytes).map(\.result) == [.failure(failure), .failure(failure), .failure(failure)], sourceLocation: location)
    }

    private func even(_ value: UInt8) throws(Fault) -> Int {
        guard value.isMultiple(of: 2) else { throw .refused }
        return Int(value) / 2
    }

    private struct Element: Parsing {
        func parse(_ input: inout Sample.Input) throws(Fault) -> UInt8 {
            guard let byte = input.next() else { throw .mismatch }
            return byte
        }
    }

    @Suite
    struct `Parser.Machine.Step Tests` {

        @Test
        func `a throwing map gives its value or its failure`() {
            let parser: Prepared<Int> = Parser.Machine.build { builder in
                Parser.Machine.leaf(Element(), in: &builder).map(throwing: even, in: &builder)
            }
            expect(parser, [8, 1], gives: 4, rest: [1])
            expect(parser, [7, 1], fails: .refused)
            expect(parser, [], fails: .mismatch)
        }

        @Test
        func `a refused throwing map lets the next alternative start at the same place`() {
            let parser: Prepared<Int> = Parser.Machine.build { builder in
                let half = Parser.Machine.leaf(Element(), in: &builder).map(throwing: even, in: &builder)
                let whole = Parser.Machine.leaf(Element(), in: &builder).map({ Int($0) }, in: &builder)
                return Parser.Machine.choice(half, whole, in: &builder)
            }
            expect(parser, [8, 1], gives: 4, rest: [1])
            expect(parser, [7, 1], gives: 7, rest: [1])
        }

        @Test
        func `a refused throwing map ends an optional and a repetition before the refused byte`() {
            let optional: Prepared<Int?> = Parser.Machine.build { builder in
                let half = Parser.Machine.leaf(Element(), in: &builder).map(throwing: even, in: &builder)
                return Parser.Machine.optional(half, in: &builder)
            }
            expect(optional, [8, 1], gives: 4, rest: [1])
            expect(optional, [7, 1], gives: nil, rest: [7, 1])
            let many: Prepared<[Int]> = Parser.Machine.build { builder in
                let half = Parser.Machine.leaf(Element(), in: &builder).map(throwing: even, in: &builder)
                return Parser.Machine.many(half, in: &builder)
            }
            expect(many, [8, 4, 7, 2], gives: [4, 2], rest: [7, 2])
        }

        @Test
        func `the first value chooses the parser that follows`() {
            let parser: Prepared<UInt8> = Parser.Machine.build { builder in
                let one = byte(1, in: &builder)
                let two = byte(2, in: &builder)
                return Parser.Machine.leaf(Element(), in: &builder).flatMap({ $0 == 9 ? one : two }, in: &builder)
            }
            expect(parser, [9, 1, 5], gives: 1, rest: [5])
            expect(parser, [8, 2, 5], gives: 2, rest: [5])
            expect(parser, [9, 2], fails: .mismatch)
        }

        @Test
        func `an optional gives its value or restores the input`() {
            let parser: Prepared<UInt8?> = Parser.Machine.build { builder in
                let pair = Parser.Machine.sequence(byte(1, in: &builder), byte(2, in: &builder), combine: { $0 + $1 }, in: &builder)
                return Parser.Machine.optional(pair, in: &builder)
            }
            expect(parser, [1, 2, 3], gives: 3, rest: [3])
            expect(parser, [1, 3], gives: nil, rest: [1, 3])
        }

        @Test
        func `a choice restores the input before each alternative`() {
            let parser: Prepared<Int> = Parser.Machine.build { builder in
                func pair(_ second: UInt8, _ value: Int, in builder: inout Builder) -> Expression<Int> {
                    Parser.Machine.sequence(byte(1, in: &builder), byte(second, in: &builder), combine: { _, _ in value }, in: &builder)
                }
                return Parser.Machine.choice(
                    pair(2, 12, in: &builder),
                    pair(3, 13, in: &builder),
                    pair(4, 14, in: &builder),
                    in: &builder
                )
            }
            expect(parser, [1, 2, 9], gives: 12, rest: [9])
            expect(parser, [1, 3, 9], gives: 13, rest: [9])
            expect(parser, [1, 4, 9], gives: 14, rest: [9])
            expect(parser, [1, 5, 9], fails: .mismatch)
        }

        @Test
        func `a fold combines each value and stops where nothing is consumed`() {
            func folding(_ child: (inout Builder) -> Expression<UInt8>) -> Prepared<Int> {
                Parser.Machine.build { builder in
                    let child = child(&builder)
                    let add: (Int, UInt8) -> Int = { $0 * 10 + Int($1) }
                    let combine = Machine::Machine.Combine.Erased(capture: builder.inner.captures.insert(add))
                    return Expression(node: builder.allocate(.fold(child: child.node, initial: Value.make(7), combine: combine)))
                }
            }
            let digits = folding { builder in
                Parser.Machine.choice(byte(1, in: &builder), byte(2, in: &builder), in: &builder)
            }
            expect(digits, [1, 2, 1, 5], gives: 7121, rest: [5])
            expect(digits, [5], gives: 7, rest: [5])
            let pairs = folding { builder in
                Parser.Machine.sequence(byte(1, in: &builder), byte(2, in: &builder), combine: { $0 + $1 }, in: &builder)
            }
            expect(pairs, [1, 2, 1, 5], gives: 73, rest: [1, 5])
            expect(folding { builder in Parser.Machine.pure(3, in: &builder) }, [5], gives: 73, rest: [5])
        }

        @Test
        func `a depth limit inside an optional gives nil at the place where it was reached`() {
            let nested: Prepared<Int> = Parser.Machine.recursive { builder, reference in
                let deeper = Parser.Machine.sequence(byte(1, in: &builder), reference.expression(in: &builder), combine: { $1 + 1 }, in: &builder)
                return Parser.Machine.optional(deeper, in: &builder).map({ $0 ?? 0 }, in: &builder)
            }
            expect(nested, [1, 1, 1, 1], gives: 4, rest: [])
            expect(nested.limited(depth: 4) { _ in .deep }, [1, 1, 1, 1], gives: 4, rest: [])
            expect(nested.limited(depth: 3) { _ in .deep }, [1, 1, 1, 1], gives: 3, rest: [1])
            expect(nested.limited(depth: 0) { _ in .deep }, [1, 1], gives: 0, rest: [1, 1])
            expect(nested.limited(depth: Cardinal(UInt.max)) { _ in .deep }, [1, 1], gives: 2, rest: [])
        }

        @Test
        func `a depth limit counts the levels above a place, not those beside it`() {
            let tree: Prepared<Int> = Parser.Machine.recursive { builder, reference in
                let left = Parser.Machine.sequence(byte(1, in: &builder), reference.expression(in: &builder), combine: { $1 }, in: &builder)
                let both = Parser.Machine.sequence(left, reference.expression(in: &builder), combine: { $0 + $1 + 1 }, in: &builder)
                return Parser.Machine.choice(both, byte(0, in: &builder).map({ Int($0) }, in: &builder), in: &builder)
            }
            let bytes: [UInt8] = [1, 1, 0, 0, 1, 0, 0, 9]
            expect(tree.limited(depth: 2) { _ in .deep }, bytes, gives: 3, rest: [9])
            expect(tree.limited(depth: 1) { _ in .deep }, bytes, fails: .mismatch)
        }

        @Test
        func `a level that failed is left before the next alternative starts`() {
            let parser: Prepared<Int> = Parser.Machine.recursive { builder, reference in
                let near = Parser.Machine.sequence(byte(1, in: &builder), reference.expression(in: &builder), combine: { $1 + 1 }, in: &builder)
                let mark = Parser.Machine.sequence(byte(1, in: &builder), byte(5, in: &builder), combine: { $0 + $1 }, in: &builder)
                let far = Parser.Machine.sequence(mark, reference.expression(in: &builder), combine: { $1 + 10 }, in: &builder)
                return Parser.Machine.choice(near, far, byte(0, in: &builder).map({ Int($0) }, in: &builder), in: &builder)
            }
            expect(parser.limited(depth: 1) { _ in .deep }, [1, 5, 0, 9], gives: 10, rest: [9])
        }

        @Test
        func `a failure found near the top is not replayed where the limit leaves less room`() {
            let parser: Prepared<Int> = Parser.Machine.recursive { builder, reference in
                Parser.Machine.sequence(byte(1, in: &builder), reference.expression(in: &builder), combine: { $1 + 1 }, in: &builder)
            }
            var memoized = parser.limited(depth: 1) { _ in .deep }.incremental
            var tail = Sample.Input([1, 1, 5])
            tail.position = 1
            #expect(Result { () throws(Fault) in try memoized(&tail) } == .failure(.mismatch))
            var whole = Sample.Input([1, 1, 5])
            #expect(Result { () throws(Fault) in try memoized(&whole) } == .failure(.deep))
        }

        @Test
        func `a remembered failure goes on to the next alternative or ends an optional`() {
            let next: Prepared<UInt8> = Parser.Machine.build { builder in
                let one = byte(1, in: &builder)
                let pair = Parser.Machine.sequence(one, byte(2, in: &builder), combine: { $0 + $1 }, in: &builder)
                return Parser.Machine.choice(one, pair, byte(3, in: &builder), in: &builder)
            }
            expect(next, [3, 9], gives: 3, rest: [9])
            let absent: Prepared<UInt8?> = Parser.Machine.build { builder in
                let one = byte(1, in: &builder)
                return Parser.Machine.choice(one.map({ $0 }, in: &builder), Parser.Machine.optional(one, in: &builder), in: &builder)
            }
            expect(absent, [3, 9], gives: nil, rest: [3, 9])
        }

        @Test
        func `an outcome made from a remembered part reaches as far as that part looked`() {
            let parser: Prepared<UInt8> = Parser.Machine.build { builder in
                func near(_ expected: UInt8, in builder: inout Builder) -> Expression<UInt8> {
                    Parser.Machine.leaf(Sample.Match(expected: expected), mapError: { _ in .mismatch }, lookahead: .next, in: &builder)
                }
                let far = byte(1, in: &builder)
                let first = Parser.Machine.sequence(far, near(2, in: &builder), combine: { $0 + $1 }, in: &builder)
                let second = Parser.Machine.sequence(far, near(3, in: &builder), combine: { $0 + $1 }, in: &builder)
                return Parser.Machine.choice(first, second, in: &builder)
            }
            var memoized = parser.incremental
            var input = Sample.Input([1, 3])
            #expect(Result { () throws(Fault) in try memoized(&input) } == .success(4))
            #expect(memoized.count == 6)
            memoized.invalidate(from: 50)
            #expect(memoized.count == 2)
        }

        @Test
        func `an outcome found near the top is not replayed where the limit leaves less room`() {
            let nested: Prepared<Int> = Parser.Machine.recursive { builder, reference in
                let deeper = Parser.Machine.sequence(byte(1, in: &builder), reference.expression(in: &builder), combine: { $1 + 1 }, in: &builder)
                return Parser.Machine.choice(deeper, Parser.Machine.pure(0, in: &builder), in: &builder)
            }
            let limited = nested.limited(depth: 2) { _ in .deep }
            var memoized = limited.incremental
            var tail = Sample.Input([1, 1, 1, 1])
            tail.position = 2
            #expect(Result { () throws(Fault) in try memoized(&tail) } == .success(2))
            var whole = Sample.Input([1, 1, 1, 1])
            let replayed = Result { () throws(Fault) in try memoized(&whole) }
            var fresh = Sample.Input([1, 1, 1, 1])
            #expect(replayed == Result { () throws(Fault) in try limited.parse(&fresh) })
            #expect(whole.position == fresh.position)
        }

        @Test
        func `a leaf that looks one element ahead keeps its outcome before a later edit`() {
            func remembered(_ lookahead: Parser.Machine.Lookahead, _ bytes: [UInt8]) -> Int {
                let parser: Prepared<UInt8> = Parser.Machine.build { builder in
                    Parser.Machine.leaf(Element(), lookahead: lookahead, in: &builder)
                }
                var memoized = parser.incremental
                var input = Sample.Input(bytes)
                _ = Result { () throws(Fault) in try memoized(&input) }
                memoized.invalidate(from: 2)
                return memoized.count
            }
            #expect(remembered(.next, [1, 2, 3]) == 1)
            #expect(remembered(.next, []) == 1)
            #expect(remembered(.unbounded, [1, 2, 3]) == 0)
            #expect(remembered(.unbounded, []) == 0)
        }

        @Test
        func `a remembered outcome reaches as far as its parts looked`() {
            let parser: Prepared<UInt8> = Parser.Machine.build { builder in
                func next(in builder: inout Builder) -> Expression<UInt8> {
                    Parser.Machine.leaf(Element(), lookahead: .next, in: &builder)
                }
                return Parser.Machine.sequence(next(in: &builder), next(in: &builder), combine: { $0 + $1 }, in: &builder)
            }
            var memoized = parser.incremental
            var input = Sample.Input([1, 2, 3])
            #expect(Result { () throws(Fault) in try memoized(&input) } == .success(3))
            #expect(memoized.count == 3)
            memoized.invalidate(from: 2)
            #expect(memoized.count == 1)
            memoized.invalidate(from: 1)
            #expect(memoized.isEmpty)
        }

        @Test
        func `a memo of any capacity is made`() {
            let parser: Prepared<UInt8> = Parser.Machine.build { builder in byte(1, in: &builder) }
            for capacity in [Cardinal.zero, Cardinal(UInt(Int.max)), Cardinal(UInt.max)] {
                var memoized = Parser.Machine.Incremental(parser: parser, capacity: capacity)
                #expect(memoized.isEmpty)
                var input = Sample.Input([1])
                #expect(Result { () throws(Fault) in try memoized(&input) } == .success(1))
            }
        }

        @Test
        func `repetitions nest and each keeps its own results`() {
            let parser: Prepared<[[UInt8]]> = Parser.Machine.build { builder in
                let ones = Parser.Machine.many(byte(1, in: &builder), in: &builder)
                let group = Parser.Machine.sequence(ones, byte(2, in: &builder), combine: { ones, _ in ones }, in: &builder)
                return Parser.Machine.many(group, in: &builder)
            }
            expect(parser, [1, 1, 2, 2, 1, 2, 3], gives: [[1, 1], [], [1]], rest: [3])
        }
    }

    #if os(macOS) || os(Linux) || os(Windows)
        extension `Parser.Machine.Step Tests` {

            @Test(.timeLimit(.minutes(1)))
            func `an expression of another builder stops the parse`() async {
                await #expect(processExitsWith: .failure) {
                    var foreign: Expression<UInt8>?
                    let _: Prepared<UInt8> = Parser.Machine.build { builder in
                        _ = byte(1, in: &builder)
                        let second = byte(1, in: &builder)
                        foreign = second
                        return second
                    }
                    let parser: Prepared<UInt8> = Parser.Machine.build { builder in foreign ?? byte(1, in: &builder) }
                    var input = Sample.Input([1])
                    _ = Result { () throws(Fault) in try parser.parse(&input) }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `an expression of another builder stops the memoized parse`() async {
                await #expect(processExitsWith: .failure) {
                    var foreign: Expression<UInt8>?
                    let _: Prepared<UInt8> = Parser.Machine.build { builder in
                        _ = byte(1, in: &builder)
                        let second = byte(1, in: &builder)
                        foreign = second
                        return second
                    }
                    let parser: Prepared<UInt8> = Parser.Machine.build { builder in foreign ?? byte(1, in: &builder) }
                    var memoized = parser.incremental
                    var input = Sample.Input([1])
                    _ = Result { () throws(Fault) in try memoized(&input) }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `a step over an expression of another type stops the parse`() async {
                await #expect(processExitsWith: .failure) {
                    var foreign: Expression<Swift::String>?
                    let _: Prepared<Swift::String> = Parser.Machine.build { builder in
                        let text: Expression<Swift::String> = Parser.Machine.pure("1", in: &builder)
                        foreign = text
                        return text
                    }
                    let parser: Prepared<Int> = Parser.Machine.build { builder in
                        _ = byte(1, in: &builder)
                        let text = foreign ?? Parser.Machine.pure("1", in: &builder)
                        return text.map({ $0.utf8.count }, in: &builder)
                    }
                    var input = Sample.Input([1])
                    _ = Result { () throws(Fault) in try parser.parse(&input) }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `a step over an expression of another type stops the memoized parse`() async {
                await #expect(processExitsWith: .failure) {
                    var foreign: Expression<Swift::String>?
                    let _: Prepared<Swift::String> = Parser.Machine.build { builder in
                        let text: Expression<Swift::String> = Parser.Machine.pure("1", in: &builder)
                        foreign = text
                        return text
                    }
                    let parser: Prepared<Int> = Parser.Machine.build { builder in
                        _ = byte(1, in: &builder)
                        let text = foreign ?? Parser.Machine.pure("1", in: &builder)
                        return text.map({ $0.utf8.count }, in: &builder)
                    }
                    var input = Sample.Input([1])
                    var memoized = parser.incremental
                    _ = Result { () throws(Fault) in try memoized(&input) }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `a choice without alternatives stops the parse`() async {
                await #expect(processExitsWith: .failure) {
                    let parser: Prepared<UInt8> = Parser.Machine.build { builder in Expression(node: builder.allocate(.oneOf([]))) }
                    var input = Sample.Input([1])
                    _ = Result { () throws(Fault) in try parser.parse(&input) }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `a choice without alternatives stops the memoized parse`() async {
                await #expect(processExitsWith: .failure) {
                    let parser: Prepared<UInt8> = Parser.Machine.build { builder in Expression(node: builder.allocate(.oneOf([]))) }
                    var memoized = parser.incremental
                    var input = Sample.Input([1])
                    _ = Result { () throws(Fault) in try memoized(&input) }
                }
            }
        }
    #endif
#endif
