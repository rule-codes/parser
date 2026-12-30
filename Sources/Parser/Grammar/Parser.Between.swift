#if Either

    extension Parser {
        @frozen
        public struct Between<
            Open: Parsing,
            Content: Parsing,
            Close: Parsing
        >
        where Open.Input == Content.Input, Content.Input == Close.Input {

            @usableFromInline
            let open: Open

            @usableFromInline
            let content: Content

            @usableFromInline
            let close: Close

            @inlinable
            public init(
                open: Open,
                content: Content,
                close: Close
            ) {
                self.open = open
                self.content = content
                self.close = close
            }
        }
    }

    extension Parser.Between: Parsing {

        public typealias Input = Content.Input
        public typealias Output = Content.Output
        public typealias Failure = Either<
            Either<Open.Failure, Content.Failure>,
            Close.Failure
        >

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> Output {

            do throws(Open.Failure) {
                _ = try open.parse(&input)
            } catch {
                throw .left(.left(error))
            }

            let result: Content.Output
            do throws(Content.Failure) {
                result = try content.parse(&input)
            } catch {
                throw .left(.right(error))
            }

            do throws(Close.Failure) {
                _ = try close.parse(&input)
            } catch {
                throw .right(error)
            }

            return result
        }
    }

    extension Parsing {

        @inlinable

        public func between<Open: Parsing, Close: Parsing>(
            _ open: Open,
            _ close: Close
        ) -> Parser.Between<Open, Self, Close>
        where Open.Input == Input, Close.Input == Input {
            Parser.Between(open: open, content: self, close: close)
        }
    }

    extension Parser.Between: Swift.Sendable where Open: Swift.Sendable, Content: Swift.Sendable, Close: Swift.Sendable {}
    extension Parser.Between: Swift.Equatable where Open: Swift.Equatable, Content: Swift.Equatable, Close: Swift.Equatable {}
    extension Parser.Between: Swift.Hashable where Open: Swift.Hashable, Content: Swift.Hashable, Close: Swift.Hashable {}
#endif
