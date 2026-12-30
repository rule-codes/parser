#if Either
    public import Cardinal
    public import Checkpoint

    extension Parser {
        @frozen public struct Separated<Element: Parsing, Separator: Parsing>
        where
            Element.Input == Separator.Input,
            Element.Input: Copyable & Checkpoint.`Protocol`,
            Element.Input.Checkpoint: Equatable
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

            if maxCount == 0 {
                if minCount > 0 {
                    throw .left(.countTooLow(expected: minCount, got: 0))
                }
                return results
            }

            let firstSaved = input.checkpoint
            do throws(Element.Failure) {
                let first = try element.parse(&input)
                results.append(first)
            } catch {

                if minCount > 0 {
                    throw .left(.countTooLow(expected: minCount, got: 0))
                }

                input.seek(to: firstSaved)
                return results
            }

            while maxCount.map({ results.count < $0 }) ?? true {
                let saved = input.checkpoint

                do throws(Separator.Failure) {
                    _ = try separator.parse(&input)
                } catch {

                    input.seek(to: saved)
                    break
                }

                let elementSaved = input.checkpoint
                do throws(Element.Failure) {
                    let next = try element.parse(&input)
                    guard input.checkpoint != saved else { break }
                    results.append(next)
                } catch {

                    input.seek(to: trailing == .allowed ? elementSaved : saved)
                    break
                }
            }

            if trailing == .allowed, results.count == maxCount {
                consumeTrailingSeparator(&input)
            }

            if results.count < minCount {
                throw .left(.countTooLow(expected: minCount, got: results.count))
            }

            return results
        }

        @inlinable
        func consumeTrailingSeparator(_ input: inout Input) {
            let saved = input.checkpoint
            do throws(Separator.Failure) {
                _ = try separator.parse(&input)
            } catch {
                input.seek(to: saved)
                return
            }

            let end = input.checkpoint
            do throws(Element.Failure) {
                _ = try element.parse(&input)
                input.seek(to: saved)
            } catch {
                input.seek(to: end)
            }
        }
    }

    extension Parsing {

        @inlinable

        public func separated<S: Parsing>(
            by separator: S,
            trailing: Parser.Separated<Self, S>.Trailing = .forbidden
        ) -> Parser.Separated<Self, S>
        where S.Input == Input, Input: Copyable & Checkpoint.`Protocol`, Input.Checkpoint: Equatable {
            Parser.Separated(
                element: self,
                separator: separator,
                trailing: trailing
            )
        }
    }

    extension Parser.Separated: Swift.Sendable where Element: Swift.Sendable, Separator: Swift.Sendable {}
    extension Parser.Separated: Swift.Equatable where Element: Swift.Equatable, Separator: Swift.Equatable {}
    extension Parser.Separated: Swift.Hashable where Element: Swift.Hashable, Separator: Swift.Hashable {}
#endif
