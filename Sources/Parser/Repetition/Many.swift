#if Repetition
    public import Cardinal
    public import Checkpoint

    extension Parser {
        public struct Many<Source: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Element: Parsing>: Parsing
        where
            Element.Input == Source,
            Element.Input: ~Copyable & ~Escapable,
            Source.Checkpoint: Equatable,
            Element.Output: Copyable & Escapable
        {

            public let element: Element
            public let minimum: Int
            public let maximum: Int
            public let rejected: (Element.Failure) -> Bool
            @usableFromInline
            internal init(bounds: (minimum: Int, maximum: Int), element: Element, rejected: @escaping (Element.Failure) -> Bool) {
                self.minimum = bounds.minimum
                self.maximum = bounds.maximum
                self.element = element
                self.rejected = rejected
            }
            public init(minimum: Cardinal, maximum: Cardinal, element: Element, rejected: @escaping (Element.Failure) -> Bool) {
                self.init(
                    bounds: (Int(clamping: minimum), Int(clamping: maximum)),
                    element: element,
                    rejected: rejected
                )
            }
            public init(
                _ range: PartialRangeFrom<Int> = 0...,
                rejected: @escaping (Element.Failure) -> Bool,
                @Parser.Builder<Source> element: () -> Element
            ) {
                self.init(bounds: (range.lowerBound, .max), element: element(), rejected: rejected)
            }
            public init(_ range: PartialRangeFrom<Int>, _ element: Element, rejected: @escaping (Element.Failure) -> Bool) {
                self.init(bounds: (range.lowerBound, .max), element: element, rejected: rejected)
            }
            public init(
                _ range: ClosedRange<Int>,
                rejected: @escaping (Element.Failure) -> Bool,
                @Parser.Builder<Source> element: () -> Element
            ) {
                self.init(bounds: (range.lowerBound, range.upperBound), element: element(), rejected: rejected)
            }
            public init(_ range: ClosedRange<Int>, _ element: Element, rejected: @escaping (Element.Failure) -> Bool) {
                self.init(bounds: (range.lowerBound, range.upperBound), element: element, rejected: rejected)
            }
            public init(_ element: Element, rejected: @escaping (Element.Failure) -> Bool) {
                self.init(bounds: (0, .max), element: element, rejected: rejected)
            }
        }
    }

    extension Parser.Many where Source: ~Copyable & ~Escapable {

        public typealias Input = Source

        public typealias Output = [Element.Output]

        public typealias Failure = Self.Error

        public borrowing func parse(_ input: inout Source) throws(Self.Error) -> Output {
            guard minimum >= 0, maximum >= minimum else { throw .invalidBounds }
            var results: Output = []
            while results.count < maximum {
                let saved = input.checkpoint
                let value: Element.Output
                do throws(Element.Failure) { value = try element.parse(&input) } catch {
                    guard rejected(error) else { throw .element(error) }
                    input.seek(to: saved)
                    break
                }
                guard input.checkpoint != saved else {
                    input.seek(to: saved)
                    throw .noProgress
                }
                results.append(value)
            }
            guard results.count >= minimum else { throw .countTooLow(expected: minimum, got: results.count) }
            return results
        }
    }

    @available(*, deprecated, renamed: "Parser.Many")
    public typealias Many = Parser.Many
#endif
