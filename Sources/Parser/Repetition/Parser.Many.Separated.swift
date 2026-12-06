#if Repetition
    public import Cardinal
    import Checkpoint

    extension Parser.Many where Source: ~Copyable & ~Escapable {
        public struct Separated<Separator: Parsing>: Parsing
        where
            Separator.Input == Source,
            Separator.Input: ~Copyable & ~Escapable,
            Separator.Output: ~Copyable & ~Escapable
        {

            public let element: Element
            public let separator: Separator
            public let minimum: Int
            public let maximum: Int
            public let rejection: (element: (Element.Failure) -> Bool, separator: (Separator.Failure) -> Bool)

            @usableFromInline
            internal init(
                bounds: (minimum: Int, maximum: Int),
                element: Element,
                separator: Separator,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool
            ) {
                self.minimum = bounds.minimum
                self.maximum = bounds.maximum
                self.element = element
                self.separator = separator
                self.rejection = (element: rejected, separator: separatorRejected)
            }
            public init(
                minimum: Cardinal,
                maximum: Cardinal,
                element: Element,
                separator: Separator,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool
            ) {
                self.init(
                    bounds: (Int(clamping: minimum), Int(clamping: maximum)),
                    element: element,
                    separator: separator,
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
            public init(
                _ range: PartialRangeFrom<Int> = 0...,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool,
                @Parser.Builder<Source> element: () -> Element,
                @Parser.Builder<Source> separator: () -> Separator
            ) {
                self.init(
                    bounds: (range.lowerBound, .max),
                    element: element(),
                    separator: separator(),
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
            public init(
                _ range: PartialRangeFrom<Int>,
                _ element: Element,
                separator: Separator,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool
            ) {
                self.init(
                    bounds: (range.lowerBound, .max),
                    element: element,
                    separator: separator,
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
            public init(
                _ range: ClosedRange<Int>,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool,
                @Parser.Builder<Source> element: () -> Element,
                @Parser.Builder<Source> separator: () -> Separator
            ) {
                self.init(
                    bounds: (range.lowerBound, range.upperBound),
                    element: element(),
                    separator: separator(),
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
            public init(
                _ range: ClosedRange<Int>,
                _ element: Element,
                separator: Separator,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool
            ) {
                self.init(
                    bounds: (range.lowerBound, range.upperBound),
                    element: element,
                    separator: separator,
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
            public init(
                _ element: Element,
                separator: Separator,
                rejected: @escaping (Element.Failure) -> Bool,
                separatorRejected: @escaping (Separator.Failure) -> Bool
            ) {
                self.init(
                    bounds: (0, .max),
                    element: element,
                    separator: separator,
                    rejected: rejected,
                    separatorRejected: separatorRejected
                )
            }
        }
    }

    extension Parser.Many.Separated
    where
        Source: ~Copyable & ~Escapable,
        Separator.Input: ~Copyable & ~Escapable,
        Separator.Output: ~Copyable & ~Escapable
    {

        public typealias Input = Source

        public typealias Output = [Element.Output]

        public typealias Failure = Self.Error

        @available(*, deprecated, renamed: "rejection.element")
        public var rejected: (Element.Failure) -> Bool { rejection.element }

        @available(*, deprecated, renamed: "rejection.separator")
        public var separatorRejected: (Separator.Failure) -> Bool { rejection.separator }

        public borrowing func parse(_ input: inout Source) throws(Self.Error) -> Output {
            guard minimum >= 0, maximum >= minimum else { throw .invalidBounds }
            var results: Output = []
            while results.count < maximum {
                let saved = input.checkpoint
                if !results.isEmpty {
                    do throws(Separator.Failure) { _ = try separator.parse(&input) } catch {
                        guard rejection.separator(error) else { throw .separator(error) }
                        input.seek(to: saved)
                        break
                    }
                }
                let value: Element.Output
                do throws(Element.Failure) { value = try element.parse(&input) } catch {
                    guard rejection.element(error) else { throw .element(error) }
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
#endif
