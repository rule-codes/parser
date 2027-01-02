#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Either
    import Parser
    import Predicate
    import Repetition
    import Testing

    extension Allocations {
        @Test
        func `Parser.Many.init(minimum:maximum:element:rejected:)`() {
            Self.record("Parser.Many.init(minimum:maximum:element:rejected:)", expected: 0) {
                Benchmark.consume(
                    Parser.Many(minimum: .zero, maximum: Cardinal(UInt(4)), element: Repeating.Byte(), rejected: { _ in true })
                )
            }
        }

        @Test
        func `Parser.Many.init(_: PartialRangeFrom<Int>, rejected:element:)`() {
            Self.record(
                "Parser.Many.init(_: PartialRangeFrom<Int>, rejected: (Element.Failure) -> Bool, element: () -> Element)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>(0..., rejected: { _ in true }, element: { Repeating.Byte() })
                )
            }
        }

        @Test
        func `Parser.Many.init(_: PartialRangeFrom<Int>, _:rejected:)`() {
            Self.record("Parser.Many.init(_: PartialRangeFrom<Int>, _: Element, rejected: (Element.Failure) -> Bool)", expected: 0) {
                Benchmark.consume(Parser.Many(0..., Repeating.Byte(), rejected: { _ in true }))
            }
        }

        @Test
        func `Parser.Many.init(_: ClosedRange<Int>, rejected:element:)`() {
            Self.record(
                "Parser.Many.init(_: ClosedRange<Int>, rejected: (Element.Failure) -> Bool, element: () -> Element)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>(0...4, rejected: { _ in true }, element: { Repeating.Byte() })
                )
            }
        }

        @Test
        func `Parser.Many.init(_: ClosedRange<Int>, _:rejected:)`() {
            Self.record("Parser.Many.init(_: ClosedRange<Int>, _: Element, rejected: (Element.Failure) -> Bool)", expected: 0) {
                Benchmark.consume(Parser.Many(0...4, Repeating.Byte(), rejected: { _ in true }))
            }
        }

        @Test
        func `Parser.Many.init(_:rejected:)`() {
            Self.record("Parser.Many.init(_:rejected:)", expected: 0) {
                Benchmark.consume(Parser.Many(Repeating.Byte(), rejected: { _ in true }))
            }
        }

        @Test
        func `Parser.Many.parse(_:)`() {
            let parser = Parser.Many(0...1, Repeating.Byte(), rejected: { _ in true })
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Many.parse(_:)", expected: 1) {
                var input = source
                do throws(Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parser.Many.Separated.init(minimum:maximum:element:separator:rejected:separatorRejected:)`() {
            Self.record(
                "Parser.Many.Separated.init(minimum:maximum:element:separator:rejected:separatorRejected:)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated(
                        minimum: .zero,
                        maximum: Cardinal(UInt(4)),
                        element: Repeating.Byte(),
                        separator: Repeating.Byte(),
                        rejected: { _ in true },
                        separatorRejected: { _ in true }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.init(_: PartialRangeFrom<Int>, rejected:separatorRejected:element:separator:)`() {
            Self.record(
                "Parser.Many.Separated.init(_: PartialRangeFrom<Int>, rejected: (Element.Failure) -> Bool, separatorRejected: (Separator.Failure) -> Bool, element: () -> Element, separator: () -> Separator)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated<Repeating.Byte>(
                        0...,
                        rejected: { _ in true },
                        separatorRejected: { _ in true },
                        element: { Repeating.Byte() },
                        separator: { Repeating.Byte() }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.init(_: PartialRangeFrom<Int>, _:separator:rejected:separatorRejected:)`() {
            Self.record(
                "Parser.Many.Separated.init(_: PartialRangeFrom<Int>, _: Element, separator: Separator, rejected: (Element.Failure) -> Bool, separatorRejected: (Separator.Failure) -> Bool)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated(
                        0...,
                        Repeating.Byte(),
                        separator: Repeating.Byte(),
                        rejected: { _ in true },
                        separatorRejected: { _ in true }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.init(_: ClosedRange<Int>, rejected:separatorRejected:element:separator:)`() {
            Self.record(
                "Parser.Many.Separated.init(_: ClosedRange<Int>, rejected: (Element.Failure) -> Bool, separatorRejected: (Separator.Failure) -> Bool, element: () -> Element, separator: () -> Separator)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated<Repeating.Byte>(
                        0...4,
                        rejected: { _ in true },
                        separatorRejected: { _ in true },
                        element: { Repeating.Byte() },
                        separator: { Repeating.Byte() }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.init(_: ClosedRange<Int>, _:separator:rejected:separatorRejected:)`() {
            Self.record(
                "Parser.Many.Separated.init(_: ClosedRange<Int>, _: Element, separator: Separator, rejected: (Element.Failure) -> Bool, separatorRejected: (Separator.Failure) -> Bool)",
                expected: 0
            ) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated(
                        0...4,
                        Repeating.Byte(),
                        separator: Repeating.Byte(),
                        rejected: { _ in true },
                        separatorRejected: { _ in true }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.init(_:separator:rejected:separatorRejected:)`() {
            Self.record("Parser.Many.Separated.init(_:separator:rejected:separatorRejected:)", expected: 0) {
                Benchmark.consume(
                    Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated(
                        Repeating.Byte(),
                        separator: Repeating.Byte(),
                        rejected: { _ in true },
                        separatorRejected: { _ in true }
                    )
                )
            }
        }

        @Test
        func `Parser.Many.Separated.parse(_:)`() {
            let parser = Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated(
                0...1,
                Repeating.Byte(),
                separator: Repeating.Byte(),
                rejected: { _ in true },
                separatorRejected: { _ in true }
            )
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Parser.Many.Separated.parse(_:)", expected: 1) {
                var input = source
                do throws(Parser.Many<ArraySlice<UInt8>, Repeating.Byte>.Separated<Repeating.Byte>.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Cardinal.Limits.parser(for: Input.Type)`() {
            let range = Cardinal.one...
            Self.record("Cardinal.Limits.parser(for: Input.Type)", expected: 1) {
                Benchmark.consume(range.parser(for: ArraySlice<UInt8>.self))
            }
        }

        @Test
        func `Cardinal.Limits.parser(_:)`() {
            let range = Cardinal.one...
            Self.record("Cardinal.Limits.parser(_:)", expected: 0) {
                let parser: Repetition<PartialRangeFrom<Cardinal>, Repeating.Step>.Parser<Repeating.Stop, Never> =
                    range.parser { Repeating.Step() }
                Benchmark.consume(parser)
            }
        }

        @Test
        func `Cardinal.Limits.parser(for:_:)`() {
            let range = Cardinal.one...
            Self.record("Cardinal.Limits.parser(for:_:)", expected: 0) {
                let parser: Repetition<PartialRangeFrom<Cardinal>, Repeating.Step>.Parser<Repeating.Stop, Never> =
                    range.parser(for: ArraySlice<UInt8>.self) { Repeating.Step() }
                Benchmark.consume(parser)
            }
        }

        // CEILING: The parser keeps the repetition in the context of its closure.
        @Test
        func `Repetition.parser(for: Input.Type)`() {
            let repetition = Repetition((Cardinal.zero...), operation: Predicate<UInt8> { $0 == 1 })
            Self.record("Repetition.parser(for: Input.Type)", expected: 1) {
                Benchmark.consume(repetition.parser(for: ArraySlice<UInt8>.self))
            }
        }

        @Test
        func `Repetition.Parser.init(_:)`() {
            let repetition = Repetition(Cardinal.one..., operation: Repeating.Step())
            Self.record("Repetition.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Repetition.Parser<Repeating.Stop, Never>(repetition))
            }
        }

        // CEILING: The parser returns its elements in an array; the end of input that stops the repetition passes
        //   through one more allocation in the unspecialized call, as Peek's failure path does.
        @Test
        func `Repetition.Parser.parse(_:)`() {
            let parser = Repetition.Parser<Repeating.Stop, Never>(Repetition(Cardinal.one..., operation: Repeating.Step()))
            let source: ArraySlice<UInt8> = [1]
            Self.record("Repetition.Parser.parse(_:)", expected: 2) {
                var input = source
                do throws(Repetition<PartialRangeFrom<Cardinal>, Repeating.Step>.Parser<Repeating.Stop, Never>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Repeating {}

    extension Repeating {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        enum Stop: Swift::Error, Sendable {
            case endOfInput
        }

        struct Step: Parsing, Sendable {
            func parse(_ input: inout ArraySlice<UInt8>) throws(Either<Stop, Never>) -> UInt8 {
                guard let byte = input.popFirst() else { throw .left(.endOfInput) }
                return byte
            }
        }
    }
#endif
