#if Choice
    public import Checkpoint

    extension Parser {
        public struct Backtracking<Upstream: Parsing>: Parsing
        where
            Upstream.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & Escapable
        {

            public typealias Input = Upstream.Input
            public typealias Output = Upstream.Output
            public typealias Failure = Upstream.Failure
            public let upstream: Upstream
            public init(_ upstream: Upstream) { self.upstream = upstream }
            public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
                let saved = input.checkpoint
                do throws(Failure) { return try upstream.parse(&input) } catch {
                    input.seek(to: saved)
                    throw error
                }
            }
        }
    }

    extension Parsing where Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Output: ~Copyable & Escapable {
        public func backtracking() -> Parser.Backtracking<Self> { Parser.Backtracking(self) }
    }

    @available(*, deprecated, renamed: "Parser.Backtracking")
    public typealias Backtracking = Parser.Backtracking
#endif
