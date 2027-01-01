#if CollectionLeaves && Choice && Map
    import Collection
    import Parser
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Parser.Consumed Tests` {

        @Test
        func `gives the consumed piece beside the output`() throws {
            var input: Substring = "42,7"
            let result = try Number().consumed().parse(&input)
            #expect(result.output == 42)
            #expect(result.consumed == "42")
            #expect(input == ",7")
        }

        @Test
        func `gives the consumed piece alone when mapped`() throws {
            var input: Substring = "42,7"
            #expect(try Number().consumed().map { $0.consumed }.parse(&input) == "42")
            #expect(input == ",7")
        }

        @Test(arguments: ["1", "12", "12,3", "007 bond"])
        func `the piece and the rest are the input again`(text: String) throws {
            let whole = Substring(text)
            var input = whole
            let result = try Number().consumed().parse(&input)
            #expect(result.consumed + input == whole)
            #expect(result.consumed.startIndex == whole.startIndex)
            #expect(result.consumed.endIndex == input.startIndex)
        }

        @Test
        func `the piece shares the storage of the input`() throws {
            let source: [UInt8] = [1, 2, 3, 4]
            var input = source[1...]
            let consumed = try Take(count: 2).consumed().parse(&input).consumed
            let piece = consumed.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
            let base = source.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
            #expect(piece == base + 1)
            #expect(consumed.indices == 1..<3)
        }

        @Test
        func `a parser that consumes nothing gives an empty piece at its position`() throws {
            var input: ArraySlice<UInt8> = [1, 2, 3][1...]
            let result = try Take(count: 0).consumed().parse(&input)
            #expect(result.consumed.isEmpty)
            #expect(result.consumed.startIndex == 1)
            #expect(input == [2, 3])
        }

        @Test
        func `an empty input gives an empty piece`() throws {
            var input: ArraySlice<UInt8> = []
            #expect(try Take(count: 0).consumed().parse(&input).consumed.isEmpty)
            #expect(input.isEmpty)
        }

        @Test
        func `a failure leaves the input where the parser left it`() {
            var input: ArraySlice<UInt8> = [1]
            #expect(throws: Take.Error.short) { try Take(count: 2).consumed().parse(&input) }
            #expect(input.isEmpty)
        }

        @Test
        func `a failure gives the input back under backtracking`() {
            var input: ArraySlice<UInt8> = [1]
            #expect(throws: Take.Error.short) { try Take(count: 2).consumed().backtracking().parse(&input) }
            #expect(input == [1])
        }

        @Test
        func `gives the piece of a collection slice`() {
            var input: CollectionParserTest.Input = [1, 1, 2]
            let parser = Parser::Parser.Prefix.Before<CollectionParserTest.Input>([2])
            let result = parser.consumed().parse(&input)
            #expect(result.consumed == [1, 1])
            #expect(result.output == result.consumed)
            #expect(input == [2])
        }
    }

    private struct Number: Parsing {
        enum Error: Swift::Error { case digit }

        func parse(_ input: inout Substring) throws(Error) -> Int {
            let digits = input.prefix { $0.isNumber }
            guard let value = Int(digits) else { throw .digit }
            input = input[digits.endIndex...]
            return value
        }
    }

    private struct Take: Parsing {
        enum Error: Swift::Error { case short }

        let count: Int

        func parse(_ input: inout ArraySlice<UInt8>) throws(Error) {
            for _ in 0..<count {
                guard input.popFirst() != nil else { throw .short }
            }
        }
    }

    private struct Rewind: Parsing {
        let to: ArraySlice<UInt8>

        func parse(_ input: inout ArraySlice<UInt8>) {
            input = to
        }
    }

    #if os(macOS) || os(Linux) || os(Windows)
        extension `Parser.Consumed Tests` {
            @Test
            func `a parser may take the whole input`() {
                var input: ArraySlice<UInt8> = [1, 2, 3][1...]
                #expect(Rewind(to: input[3...]).consumed().parse(&input).consumed == [2, 3])
            }

            @Test(.hang)
            func `a parser that moves its input back before the start stops`() async {
                await #expect(processExitsWith: .failure) {
                    let whole: ArraySlice<UInt8> = [1, 2, 3]
                    var input = whole[1...]
                    _ = Rewind(to: whole).consumed().parse(&input)
                }
            }

            @Test(.hang)
            func `a parser that moves its collection back before the start stops`() async {
                await #expect(processExitsWith: .failure) {
                    let whole: CollectionParserTest.Input = [1, 2, 3]
                    var input = whole[whole.index(after: whole.startIndex)...]
                    let rewind = Parser::Parser.Witness<CollectionParserTest.Input, Void, Never> { $0 = whole }
                    _ = rewind.consumed().parse(&input)
                }
            }
        }
    #endif
#endif
