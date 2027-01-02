import Parser
import Parser_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `Parsing Tests` {}

extension `Parsing Tests` {
    @Suite
    struct `Parsing forwards expressive bodies to their operations` {
        @Test
        func `a leaf implements parsing directly`() throws {
            var input: Substring = "abc"
            let output = try Literal("a").parse(&input)
            #expect(output == "a")
            #expect(input == "bc")
        }

        @Test
        func `a computed body composes through the inferred result builder`() throws {
            var input: Substring = "abc"
            let output = try Prefix().parse(&input)
            #expect(output == "a")
            #expect(input == "bc")
        }

        @Test
        func `a computed body preserves its typed failure`() {
            var input: Substring = "bc"
            #expect(throws: LiteralError.expected("a")) {
                try Prefix().parse(&input)
            }
            #expect(input == "bc")
        }
    }
}

private enum LiteralError: Swift.Error, Equatable {
    case expected(Character)
}

private struct Literal: Parsing {

    let expected: Character

    init(_ expected: Character) {
        self.expected = expected
    }
}

extension Literal {
    borrowing func parse(_ input: inout Substring) throws(LiteralError) -> Character {
        guard input.first == expected else { throw .expected(expected) }
        input = input.dropFirst()
        return expected
    }
}

private struct Prefix: Parsing {
}

extension Prefix {
    var body: some Parsing<Substring, Character, LiteralError> {
        Literal("a")
    }
}

extension `Parsing Tests`.`Parsing forwards expressive bodies to their operations` {
    @Test
    func `body inference preserves scoped noncopyable input and typed failure`() throws {
        let values = [7]
        var input = ScopedInput(values.span)
        let parser = ScopedBody()

        #expect(try parser.parse(&input) == 7)
        do throws(ScopedFailure) {
            _ = try parser.parse(&input)
            Issue.record("Expected exhausted input")
        } catch {
            #expect(error == .exhausted)
        }
    }
}

private struct ScopedInput: ~Copyable, ~Escapable {
    let values: Span<Int>
    var position = 0

    @_lifetime(copy values)
    init(_ values: Span<Int>) { self.values = values }
}

private enum ScopedFailure: Swift.Error, Equatable { case exhausted }

private struct ScopedBody: Parsing {
}

extension ScopedBody {
    var body: some Parsing<ScopedInput, Int, ScopedFailure> {
        Parser.Witness<ScopedInput, Int, ScopedFailure> { input throws(ScopedFailure) in
            guard input.position < input.values.count else { throw .exhausted }
            defer { input.position += 1 }
            return input.values[input.position]
        }
    }
}

#if os(macOS) || os(Linux) || os(Windows)
    private struct Leaf: Parsing {
        func parse(_ input: inout Substring) {}
    }

    extension `Parsing Tests` {
        @Test(.hang)
        func `a leaf parser has no body to read`() async {
            await #expect(processExitsWith: .failure) {
                _ = Leaf().body
            }
        }
    }
#endif

extension `Parsing Tests` {

    @Test
    func `a parser gives the same answer for the same input`() {
        #expect(Parser.Laws.determinism(Head(), on: [1, 2]))
        #expect(Parser.Laws.determinism(Head(), on: []))
    }
}

private struct Head: Parsing {

    enum Failure: Swift::Error, Equatable {
        case empty
    }

    func parse(_ input: inout [Int]) throws(Failure) -> Int {
        guard !input.isEmpty else { throw .empty }
        return input.removeFirst()
    }
}
