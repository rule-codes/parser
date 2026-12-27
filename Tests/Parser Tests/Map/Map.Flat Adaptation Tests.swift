#if Map
    import Either
    import Map
    import Parser
    import Testing

    enum `Map.Flat Adaptation Tests` {}

    extension `Map.Flat Adaptation Tests` {
        @Suite
        struct `Map.Flat adapts selected parsers` {
            @Test
            func `an instance adapts its selected parser`() throws {
                let flatMap = Map::Map<Int, Parser.Witness<Int, Int, Never>, Either<Never, Never>> { seed in
                    Parser.Witness { input in
                        input += 1
                        return seed + input
                    }
                }
                let parser = Map::Map.Flat.Parser(
                    flatMap,
                    upstream: Parser.Witness<Int, Int, Never> { input in
                        input += 1
                        return input
                    }
                )
                var input = 0
                #expect(try parser.parse(&input) == 3)
                #expect(input == 2)
            }

        }
    }

#endif
