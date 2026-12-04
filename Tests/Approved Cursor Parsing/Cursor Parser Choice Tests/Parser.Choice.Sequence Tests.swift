#if Choice && Repetition && IteratorLeaves && Always && Map && FlatMap && Either
    import Parser
    import Checkpoint
    import Always
    import Parser_Cursor_Test_Support
    import Cursor
    import Testing

    private enum Choice: Equatable {
        case a
        case b
    }

    enum `Parser.Choice.Sequence Tests` {}

    extension `Parser.Choice.Sequence Tests` {
        @Suite
        struct `Parser.Choice.Sequence` {
        }
    }

    extension `Parser.Choice.Sequence Tests`.`Parser.Choice.Sequence` {
        @Suite struct `Builder Propagation` {}
    }

    extension `Parser.Choice.Sequence Tests`.`Parser.Choice.Sequence`.`Builder Propagation` {

        @Test
        func `builder-composed alternation parses through the first matching branch`() throws(any Swift::Error) {
            let alternation = Parser::Parser.Choice.Two(
                Always<Void>.Parser<ArraySlice<UInt8>>(()).map { _ in Choice.a },
                Always<Void>.Parser<ArraySlice<UInt8>>(()).map { _ in Choice.b },
                rejectFirst: { $0 },
                rejectSecond: { $0 }
            )

            var input: ArraySlice<UInt8> = [0x41]
            #expect(try alternation.parse(&input) == .a)
        }
    }
#endif
