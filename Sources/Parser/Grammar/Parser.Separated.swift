#if Either
    public import Cardinal

    extension Parser {
        public struct Separated<Element: Parsing, Separator: Parsing>
        where
            Element.Input == Separator.Input,
            Element.Input: Copyable
        {

            @usableFromInline
            let element: Element

            @usableFromInline
            let separator: Separator

            public let minimum: Cardinal

            public let maximum: Cardinal?

            public let trailing: Trailing

            @available(*, deprecated, renamed: "minimum")
            public var minCount: Int { Int(clamping: minimum) }

            @available(*, deprecated, renamed: "maximum")
            public var maxCount: Int? { maximum.map { Int(clamping: $0) } }

            @inlinable
            public init(
                element: Element,
                separator: Separator,
                minimum: Cardinal = 0,
                maximum: Cardinal? = nil,
                trailing: Trailing = .forbidden
            ) {
                self.element = element
                self.separator = separator
                self.minimum = minimum
                self.maximum = maximum
                self.trailing = trailing
            }

            @available(*, deprecated, renamed: "init(element:separator:minimum:)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                minCount: Int
            ) {
                self.init(element: element, separator: separator, minimum: Cardinal(UInt(clamping: minCount)))
            }

            @available(*, deprecated, renamed: "init(element:separator:maximum:)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                maxCount: Int?
            ) {
                self.init(element: element, separator: separator, maximum: maxCount.map { Cardinal(UInt(clamping: $0)) })
            }

            @available(*, deprecated, renamed: "init(element:separator:minimum:maximum:)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                minCount: Int,
                maxCount: Int?
            ) {
                self.init(element: element, separator: separator, minimum: Cardinal(UInt(clamping: minCount)), maximum: maxCount.map { Cardinal(UInt(clamping: $0)) })
            }

            @available(*, deprecated, message: "rewrite: Separated.init(element: $0, separator: $1, trailing: $2 ? .allowed : .forbidden)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                allowTrailing: Bool
            ) {
                self.init(element: element, separator: separator, trailing: allowTrailing ? .allowed : .forbidden)
            }

            @available(*, deprecated, message: "rewrite: Separated.init(element: $0, separator: $1, minimum: $2, trailing: $3 ? .allowed : .forbidden)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                minCount: Int,
                allowTrailing: Bool
            ) {
                self.init(element: element, separator: separator, minimum: Cardinal(UInt(clamping: minCount)), trailing: allowTrailing ? .allowed : .forbidden)
            }

            @available(*, deprecated, message: "rewrite: Separated.init(element: $0, separator: $1, maximum: $2, trailing: $3 ? .allowed : .forbidden)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                maxCount: Int?,
                allowTrailing: Bool
            ) {
                self.init(element: element, separator: separator, maximum: maxCount.map { Cardinal(UInt(clamping: $0)) }, trailing: allowTrailing ? .allowed : .forbidden)
            }

            @available(*, deprecated, message: "rewrite: Separated.init(element: $0, separator: $1, minimum: $2, maximum: $3, trailing: $4 ? .allowed : .forbidden)")
            @inlinable
            public init(
                element: Element,
                separator: Separator,
                minCount: Int,
                maxCount: Int?,
                allowTrailing: Bool
            ) {
                self.init(
                    element: element,
                    separator: separator,
                    minimum: Cardinal(UInt(clamping: minCount)),
                    maximum: maxCount.map { Cardinal(UInt(clamping: $0)) },
                    trailing: allowTrailing ? .allowed : .forbidden
                )
            }
        }
    }

    extension Parser.Separated: Parsing {

        public typealias Input = Element.Input
        public typealias Output = [Element.Output]
        public typealias Failure = Either<
            Parser.Constraint.Error,
            Element.Failure
        >

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> Output {
            var results: [Element.Output] = []
            let minCount = Int(clamping: minimum)
            let maxCount = maximum.map { Int(clamping: $0) }

            let firstSaved = input
            do throws(Element.Failure) {
                let first = try element.parse(&input)
                results.append(first)
            } catch {

                if minCount > 0 {
                    throw .left(.countTooLow(expected: minCount, got: 0))
                }

                input = firstSaved
                return results
            }

            while maxCount.map({ results.count < $0 }) ?? true {
                let saved = input

                do throws(Separator.Failure) {
                    _ = try separator.parse(&input)
                } catch {

                    input = saved
                    break
                }

                let elementSaved = input
                do throws(Element.Failure) {
                    let next = try element.parse(&input)
                    results.append(next)
                } catch {

                    guard trailing == .allowed else {

                        input = saved
                        break
                    }

                    input = elementSaved
                    break
                }
            }

            if results.count < minCount {
                throw .left(.countTooLow(expected: minCount, got: results.count))
            }

            return results
        }
    }

    extension Parsing {

        @inlinable

        public func separated<S: Parsing>(
            by separator: S,
            trailing: Parser.Separated<Self, S>.Trailing = .forbidden
        ) -> Parser.Separated<Self, S>
        where S.Input == Input, Input: Copyable {
            Parser.Separated(
                element: self,
                separator: separator,
                trailing: trailing
            )
        }

        @available(*, deprecated, message: "rewrite: separated(by: $0, trailing: $1 ? .allowed : .forbidden)")
        @inlinable
        public func separated<S: Parsing>(
            by separator: S,
            allowTrailing: Bool
        ) -> Parser.Separated<Self, S>
        where S.Input == Input, Input: Copyable {
            separated(by: separator, trailing: allowTrailing ? .allowed : .forbidden)
        }
    }

    @available(*, deprecated, renamed: "Parser.Separated")
    public typealias Separated = Parser.Separated
#endif
