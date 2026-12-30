#if Choice
    public import Checkpoint

    extension Parser {
        @frozen public struct Peek<Upstream: Parsing>: Parsing
        where
            Upstream.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & Escapable
        {

            @usableFromInline
            internal let upstream: Upstream

            @inlinable
            public init(_ upstream: Upstream) {
                self.upstream = upstream
            }
        }
    }

    extension Parser.Peek where Upstream.Input: ~Copyable & ~Escapable, Upstream.Output: ~Copyable {

        public typealias Input = Upstream.Input

        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let checkpoint = input.checkpoint
            do throws(Upstream.Failure) {
                let result = try upstream.parse(&input)
                input.seek(to: checkpoint)
                return result
            } catch {
                input.seek(to: checkpoint)
                throw error
            }
        }
    }

    extension Parsing
    where Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Output: ~Copyable & Escapable {

        @inlinable
        public func peek() -> Parser::Parser.Peek<Self> {
            Parser::Parser.Peek(self)
        }
    }

    extension Parser.Peek: Swift.Sendable where Upstream: Swift.Sendable {}
    extension Parser.Peek: Swift.Equatable where Upstream: Swift.Equatable {}
    extension Parser.Peek: Swift.Hashable where Upstream: Swift.Hashable {}
#endif
