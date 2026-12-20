#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Parser
    import Testing

    extension Allocations {
        // CEILING: A witness stores its parse as a closure with a lifetime dependence; the closure it is
        //   given, or the one that holds its composition, is kept in one context.
        @Test
        func `Parser.Witness.init(_:) keeps its parse`() {
            let composition = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parser.Witness.init(_: () -> P)", expected: 1) {
                Benchmark.consume(Parser.Witness<Int, Int, CancellationError>({ composition }))
            }
        }

        @Test
        func `Parser.Witness.init(_:build:) keeps its parse`() {
            let composition = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parser.Witness.init(_: (consuming P.Output) -> Output, build: () -> P)", expected: 1) {
                Benchmark.consume(
                    Parser.Witness<Int, Int, CancellationError>({ _ in 1 }, build: { composition })
                )
            }
        }

        // CEILING: Map keeps the transform as a closure with a lifetime dependence, so the transform is
        //   converted to that type, and the conversion keeps it in a context.
        @Test
        func `Parsing.map(_:) keeps its transform`() {
            let witness = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parsing.map(_: (consuming Output) -> NewOutput)", expected: 1) {
                Benchmark.consume(witness.map({ _ in 1 }))
            }
        }

        @Test
        func `Parsing.failure(map:) keeps its transform`() {
            let witness = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parsing.failure(map:)", expected: 1) {
                Benchmark.consume(witness.failure(map: { _ in CancellationError() }))
            }
        }

        @Test
        func `Swift::String.Parser.parse(_:) matches in place`() {
            let parser = Swift::String.Parser("a")
            Self.record("Swift::String.Parser.parse(_:)", expected: 0) {
                var input: Substring = "ab"
                do { try parser.parse(&input) } catch { return }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Swift::Substring.Parser.parse(_:) matches in place`() {
            let parser = Swift::Substring.Parser("a")
            Self.record("Swift::Substring.Parser.parse(_:)", expected: 0) {
                var input: Substring = "ab"
                do { try parser.parse(&input) } catch { return }
                Benchmark.consume(input)
            }
        }

        @Test
        func `Swift::Character.Parser.parse(_:) matches in place`() {
            let parser = Swift::Character.Parser("a")
            Self.record("Swift::Character.Parser.parse(_:)", expected: 0) {
                var input: Substring = "ab"
                do { try parser.parse(&input) } catch { return }
                Benchmark.consume(input)
            }
        }
    }
    #if Repetition && Collection
        import Cardinal
        import Collection

        extension Allocations {
            // CEILING: The parser keeps the range in the context of its closure.
            @Test
            func `Cardinal.Range.parser(forCollection:) keeps its range`() {
                let range = Cardinal.one...
                Self.record("Cardinal.Range.parser(forCollection:)", expected: 1) {
                    Benchmark.consume(range.parser(forCollection: ArraySlice<UInt8>.self))
                }
            }
        }
    #endif
    #if Repetition && Predicate && Collection
        import Predicate
        import Repetition

        extension Allocations {
            // CEILING: The parser keeps the repetition in the context of its closure.
            @Test
            func `Repetition.parser(forCollection:) keeps its repetition`() {
                let repetition = Repetition((Cardinal.zero...), operation: Predicate<UInt8> { $0 == 97 })
                Self.record("Repetition.parser(forCollection:)", expected: 1) {
                    Benchmark.consume(repetition.parser(forCollection: ArraySlice<UInt8>.self))
                }
            }
        }
    #endif
#endif
