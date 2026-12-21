#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import FlatMap
    import Lazy
    import Map
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `FlatMap.Parser.init(_:upstream:)`() {
            let flatMap = Transforming.Continue({ _ in Transforming.Byte() })
            Self.record("FlatMap.Parser.init(_:upstream:)", expected: 0) {
                Benchmark.consume(Transforming.Continue.Parser(flatMap, upstream: Transforming.Byte()))
            }
        }

        @Test
        func `FlatMap.Parser.init(upstream:transform:)`() {
            Self.record("FlatMap.Parser.init(upstream:transform:)", expected: 0) {
                Benchmark.consume(
                    Transforming.Continue.Parser(upstream: Transforming.Byte(), transform: { _ in Transforming.Byte() })
                )
            }
        }

        @Test
        func `FlatMap.parser(_:)`() {
            let flatMap = Transforming.Continue({ _ in Transforming.Byte() })
            Self.record("FlatMap.parser(_:)", expected: 0) {
                Benchmark.consume(flatMap.parser(Transforming.Byte()))
            }
        }

        @Test
        func `FlatMap.Parser.parse(_:)`() {
            let parser = Transforming.Continue({ _ in Transforming.Byte() }).parser(Transforming.Byte())
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("FlatMap.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Continue.Parser<Transforming.Byte>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.flatMap(_:)`() {
            Self.record("Parsing.flatMap(_:)", expected: 0) {
                Benchmark.consume(Transforming.Byte().flatMap { _ in Transforming.Byte() })
            }
        }

        @Test
        func `Map.Parser.init(_:upstream:failure:)`() {
            let map = Transforming.Widen({ Int($0) })
            Self.record("Map.Parser.init(_:upstream:failure:)", expected: 0) {
                Benchmark.consume(Transforming.Widen.Parser(map, upstream: Transforming.Byte(), failure: { $0 }))
            }
        }

        @Test
        func `Map.Parser.parse(_:)`() {
            let parser = Transforming.Widen.Parser(Transforming.Widen({ Int($0) }), upstream: Transforming.Byte(), failure: { $0 })
            let source: ArraySlice<UInt8> = [1]
            Self.record("Map.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Map.Error.Parser.init(_:_:)`() {
            let map = Transforming.Rename({ _ in .renamed })
            Self.record("Map.Error.Parser.init(_:_:)", expected: 0) {
                Benchmark.consume(Transforming.Rename.Error.Parser(map, Transforming.Byte()))
            }
        }

        @Test
        func `Map.Error.Parser.parse(_:)`() {
            let parser = Transforming.Rename.Error.Parser(Transforming.Rename({ _ in .renamed }), Transforming.Byte())
            let source: ArraySlice<UInt8> = [1]
            Self.record("Map.Error.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Renamed) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Lazy.Parser.parse(_:)`() {
            let parser: Lazy<Transforming.Byte, Never>.Parser<Transforming.Byte.Error> =
                Lazy<Transforming.Byte, Never>({ Transforming.Byte() }).parser()
            let source: ArraySlice<UInt8> = [1]
            Self.record("Lazy::Lazy.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Swift.Optional.Parser.parse(_:)`() {
            let parser = Transforming.Byte?.Parser(Transforming.Byte())
            let source: ArraySlice<UInt8> = [1]
            Self.record("Swift::Optional.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Swift.Result.Parser.init(_:)`() {
            Self.record("Swift::Result.Parser.init(_:)", expected: 0) {
                Benchmark.consume(Transforming.Outcome.Parser(.success(Transforming.Byte())))
            }
        }

        @Test
        func `Swift.Result.Parser.parse(_:)`() {
            let parser = Transforming.Outcome.Parser(.success(Transforming.Byte()))
            let source: ArraySlice<UInt8> = [1]
            Self.record("Swift::Result.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Byte.Error) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }

    private enum Transforming {}

    extension Transforming {
        struct Byte: Parsing, Sendable {
            enum Error: Swift::Error, Sendable {
                case endOfInput
            }

            func parse(_ input: inout ArraySlice<UInt8>) throws(Error) -> UInt8 {
                guard let byte = input.popFirst() else { throw .endOfInput }
                return byte
            }
        }

        enum Renamed: Swift::Error, Sendable {
            case renamed
        }

        typealias Continue = FlatMap<UInt8, Byte>

        typealias Widen = Map<UInt8, Int, Byte.Error>

        typealias Rename = Map<Byte.Error, Renamed, Never>

        typealias Outcome = Result<Byte, Byte.Error>
    }
#endif
