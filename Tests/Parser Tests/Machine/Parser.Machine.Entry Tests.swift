#if Machine
    import Cardinal
    import Machine
    import Parser
    import Testing

    @Suite
    struct `Parser.Machine.Entry Tests` {

        @Test
        func `a parser compiles and prepares with or without a witness`() throws {
            var input = makeInput([1, 2, 3, 4])

            let compiled = Sample.Byte().compiled()
            #expect(try compiled.parse(&input) == 1)
            let witnessed = Sample.Byte().compiled(using: .leaf)
            #expect(try witnessed.parse(&input) == 2)
            #expect(try Sample.Byte().prepared().parse(&input) == 3)
            #expect(try Sample.Byte().prepared(using: .leaf).parse(&input) == 4)
        }

        @Test
        func `flatMap chooses the next expression from the first output`() throws {
            let machine: Parser.Machine.Prepared<Sample.Input, UInt8, Sample.Byte.Error> =
                Parser.Machine.build { builder in
                    let first = Parser.Machine.leaf(Sample.Byte(), in: &builder)
                    let second = Parser.Machine.leaf(Sample.Byte(), in: &builder)
                    return first.flatMap({ _ in second }, in: &builder)
                }
            var input = makeInput([1, 2])

            #expect(try machine.parse(&input) == 2)
        }

        @Test
        func `an incremental parser with a reserved capacity parses as one without`() throws {
            var incremental = Parser.Machine.Incremental(parser: Sample.Byte().prepared(), capacity: Cardinal(UInt(8)))
            var input = makeInput([7])

            #expect(try incremental(&input) == 7)
            #expect(incremental.count > 0)
        }

        @Test
        func `a depth limit beyond the largest integer limits nothing`() throws {
            let machine = Sample.Byte().prepared().limited(depth: Cardinal(UInt.max)) { _ in .endOfInput }
            var input = makeInput([5])

            #expect(try machine.parse(&input) == 5)
        }
    }
#endif
