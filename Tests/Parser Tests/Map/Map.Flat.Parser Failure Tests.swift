#if Map
    import Either
    import Map
    import Parser
    import Testing

    enum `Map.Flat.Parser Failure Tests` {}

    extension `Map.Flat.Parser Failure Tests` {
        @Suite
        struct `a flat map fails at the step that failed` {

            @Test
            func `an upstream failure stops before the choice`() {
                var input = 0
                #expect(throws: Combined.left(.upstream)) { try makeParser(failing: .upstream).parse(&input) }
                #expect(input == 1)
            }

            @Test
            func `a failed choice stops before the chosen parser`() {
                var input = 0
                #expect(throws: Combined.right(.left(.choice))) { try makeParser(failing: .choice).parse(&input) }
                #expect(input == 1)
            }

            @Test
            func `a failure of the chosen parser is told apart`() {
                var input = 0
                #expect(throws: Combined.right(.right(.chosen))) { try makeParser(failing: .chosen).parse(&input) }
                #expect(input == 11)
            }

            @Test
            func `without a failure both parsers run in order`() throws {
                var input = 0
                #expect(try makeParser(failing: nil).parse(&input) == 12)
                #expect(input == 11)
            }

            @Test
            func `one failure type can stand for all three`() {
                let choose = Map::Map<Int, Parser.Witness<Int, Int, Chosen>, Flattened> { _ throws(Flattened) in throw .choice }
                let parser = Map::Map.Flat.Parser(
                    choose,
                    upstream: first(fails: false),
                    first: { _ in Flattened.upstream },
                    second: { _ in Flattened.chosen }
                )
                var input = 0
                #expect(throws: Flattened.choice) { try parser.parse(&input) }
            }

            @Test
            func `a function that cannot fail keeps the two failures`() throws {
                let parser = first(fails: false).flatMap { _ in second(1, fails: true) }
                var input = 0
                #expect(throws: Either<Upstream, Chosen>.right(.chosen)) { try parser.parse(&input) }
            }
        }
    }

    private typealias Combined = Either<Upstream, Either<Choice, Chosen>>

    private enum Upstream: Swift::Error, Equatable { case upstream }
    private enum Choice: Swift::Error, Equatable { case choice }
    private enum Chosen: Swift::Error, Equatable { case chosen }
    private enum Flattened: Swift::Error, Equatable { case upstream, choice, chosen }
    private enum Step { case upstream, choice, chosen }

    private func first(fails: Bool) -> Parser.Witness<Int, Int, Upstream> {
        Parser.Witness { input throws(Upstream) in
            input += 1
            if fails { throw .upstream }
            return input
        }
    }

    private func second(_ seed: Int, fails: Bool) -> Parser.Witness<Int, Int, Chosen> {
        Parser.Witness { input throws(Chosen) in
            input += 10
            if fails { throw .chosen }
            return seed + input
        }
    }

    private func makeParser(
        failing: Step?
    ) -> Map::Map<Int, Parser.Witness<Int, Int, Chosen>, Combined>.Flat.Parser<Parser.Witness<Int, Int, Upstream>> {
        first(fails: failing == .upstream).flatMap { (seed: consuming Int) throws(Choice) -> Parser.Witness<Int, Int, Chosen> in
            if failing == .choice { throw .choice }
            return second(seed, fails: failing == .chosen)
        }
    }
#endif
