#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Either
    import Lazy
    import Map
    import Parser
    import Testing

    extension Allocations {
        @Test
        func `Map.Flat.Parser.init(_:upstream:)`() {
            let flatMap = Transforming.Continue({ _ in Transforming.Byte() })
            Self.record("Map.Flat.Parser.init(_:upstream:)", expected: 0) {
                Benchmark.consume(Transforming.Continue.Flat.Parser(flatMap, upstream: Transforming.Byte()))
            }
        }

        @Test
        func `Map.Flat.Parser.init(upstream:transform:)`() {
            Self.record("Map.Flat.Parser.init(upstream:transform:)", expected: 0) {
                Benchmark.consume(
                    Transforming.Continue.Flat.Parser(upstream: Transforming.Byte(), transform: { _ in Transforming.Byte() })
                )
            }
        }

        @Test
        func `Map.Flat.Parser.parse(_:)`() {
            let parser = Transforming.Continue.Flat.Parser(upstream: Transforming.Byte(), transform: { _ in Transforming.Byte() })
            let source: ArraySlice<UInt8> = [1, 2]
            Self.record("Map.Flat.Parser.parse(_:)", expected: 0) {
                var input = source
                do throws(Transforming.Continue.Flat.Parser<Transforming.Byte>.Failure) {
                    Benchmark.consume(try parser.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Parsing.flatMap(_:)`() {
            Self.record("Parsing.flatMap(_: (consuming Output) -> P)", expected: 0) {
                Benchmark.consume(Transforming.Byte().flatMap { _ in Transforming.Byte() })
            }
        }

        @Test
        func `Parsing.flatMap(_:) with a throwing transform`() {
            Self.record("Parsing.flatMap(_: (consuming Output) throws(TransformFailure) -> P)", expected: 0) {
                Benchmark.consume(
                    Transforming.Byte().flatMap { (byte: consuming UInt8) throws(Transforming.Renamed) -> Transforming.Byte in
                        if byte == 0 { throw .renamed }
                        return Transforming.Byte()
                    }
                )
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

        typealias Continue = Map<UInt8, Byte, Either<Byte.Error, Byte.Error>>

        typealias Widen = Map<UInt8, Int, Byte.Error>

        typealias Rename = Map<Byte.Error, Renamed, Never>

        typealias Outcome = Result<Byte, Byte.Error>
    }
#endif
