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
            Self.record("Parser.Witness.init(_:)", expected: 1) {
                Benchmark.consume(Parser.Witness<Int, Int, CancellationError>({ composition }))
            }
        }

        @Test
        func `Parser.Witness.init(_:build:) keeps its parse`() {
            let composition = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parser.Witness.init(_:build:)", expected: 1) {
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
            Self.record("Parsing.map(_:)", expected: 1) {
                Benchmark.consume(witness.map({ _ in 1 }))
            }
        }

        @Test
        func `Parsing.mapFailure(_:) keeps its transform`() {
            let witness = Parser.Witness<Int, Int, CancellationError>({ _ in 1 })
            Self.record("Parsing.mapFailure(_:)", expected: 1) {
                Benchmark.consume(witness.mapFailure({ _ in CancellationError() }))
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
#endif
