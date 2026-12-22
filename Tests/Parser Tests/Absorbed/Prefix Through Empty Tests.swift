#if CollectionLeaves && Repetition && Iterator && Collection
    import Parser
    import Testing

    @Suite
    struct `Prefix Through Empty Tests` {

        @Test(arguments: ["", "a"])
        func `takes nothing whatever the input`(text: String) throws {
            var input = Fixture.Input(utf8: text)
            let taken = try Parser.Prefix.Through<Fixture.Input>([]).parse(&input)
            #expect(taken == Fixture.Input(utf8: ""))
            #expect(input == Fixture.Input(utf8: text))
        }
    }
#endif
