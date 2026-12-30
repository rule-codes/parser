#if Choice
    public import Checkpoint

    extension Parser {
        @frozen public struct Backtracking<Upstream: Parsing>: Parsing
        where
            Upstream.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & Escapable
        {
            public let upstream: Upstream
            public init(_ upstream: Upstream) { self.upstream = upstream }
        }
    }

    extension Parser.Backtracking where Upstream.Input: ~Copyable & ~Escapable, Upstream.Output: ~Copyable {

        public typealias Input = Upstream.Input

        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let saved = input.checkpoint
            do throws(Failure) { return try upstream.parse(&input) } catch {
                input.seek(to: saved)
                throw error
            }
        }
    }

    extension Parsing where Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Output: ~Copyable & Escapable {
        public func backtracking() -> Parser.Backtracking<Self> { Parser.Backtracking(self) }
    }

    extension Parser.Backtracking: Swift.Sendable where Upstream: Swift.Sendable {}
    extension Parser.Backtracking: Swift.Equatable where Upstream: Swift.Equatable {}
    extension Parser.Backtracking: Swift.Hashable where Upstream: Swift.Hashable {}
#endif
