#if Choice && Repetition && IteratorLeaves && Always && Map && FlatMap && Either
    package import Parser

    package enum CursorParserTest {}

    extension CursorParserTest {

        package struct Take: Sendable {

            package let count: Int

            @inlinable
            package init(_ count: Int) {
                self.count = count
            }
        }
    }

    extension CursorParserTest.Take {

        package enum Error: Swift::Error, Sendable, Equatable {

            case countTooLow(expected: Int, got: Int)
        }
    }

    extension CursorParserTest.Take: Parsing {

        package typealias Input = ArraySlice<UInt8>

        package typealias Output = [UInt8]

        package typealias Failure = CursorParserTest.Take.Error

        @inlinable
        package func parse(_ input: inout Input) throws(Failure) -> [UInt8] {
            var result: [UInt8] = []
            result.reserveCapacity(count)
            while result.count < count {
                guard let element = input.popFirst() else {
                    throw .countTooLow(expected: count, got: result.count)
                }
                result.append(element)
            }
            return result
        }
    }

    extension CursorParserTest {

        package struct TakeWhile {

            @usableFromInline
            let predicate: (UInt8) -> Bool

            @inlinable
            package init(_ predicate: @escaping (UInt8) -> Bool) {
                self.predicate = predicate
            }
        }
    }

    extension CursorParserTest.TakeWhile: Parsing {

        package typealias Input = ArraySlice<UInt8>

        package typealias Output = [UInt8]

        package typealias Failure = Never

        @inlinable
        package func parse(_ input: inout Input) -> [UInt8] {
            var result: [UInt8] = []
            while let element = input.first, predicate(element) {
                _ = input.popFirst()
                result.append(element)
            }
            return result
        }
    }

    extension CursorParserTest {

        package struct Rest: Sendable {

            @inlinable
            package init() {}
        }
    }

    extension CursorParserTest.Rest: Parsing {

        package typealias Input = ArraySlice<UInt8>

        package typealias Output = [UInt8]

        package typealias Failure = Never

        @inlinable
        package func parse(_ input: inout Input) -> [UInt8] {
            var result: [UInt8] = []
            while let element = input.popFirst() {
                result.append(element)
            }
            return result
        }
    }

    extension CursorParserTest {

        package struct End: Sendable {

            @inlinable
            package init() {}
        }
    }

    extension CursorParserTest.End {

        package enum Error: Swift::Error, Sendable, Equatable {

            case unexpectedInput
        }
    }

    extension CursorParserTest.End: Parsing {

        package typealias Input = ArraySlice<UInt8>

        package typealias Output = Void

        package typealias Failure = CursorParserTest.End.Error

        @inlinable
        package func parse(_ input: inout Input) throws(Failure) {
            guard input.isEmpty else {
                throw .unexpectedInput
            }
        }
    }
#endif
