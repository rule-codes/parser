#if Either
    public import Cardinal

    extension Parser {
        @frozen public struct Separated<Element: Parsing, Separator: Parsing>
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
    }
#endif
