#if Choice
    public import Checkpoint

    extension Parser {
        public struct Not<Upstream: Parsing>: Parsing
        where Upstream.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Upstream.Output: ~Copyable & ~Escapable {

            public typealias Input = Upstream.Input
            public typealias Output = Void
            public typealias Failure = Error
            public enum Error: Swift::Error {
                case unexpectedMatch
                case upstream(Upstream.Failure)
            }
            public let upstream: Upstream
            public let rejected: (Upstream.Failure) -> Bool
            public init(_ upstream: Upstream, rejected: @escaping (Upstream.Failure) -> Bool) {
                self.upstream = upstream
                self.rejected = rejected
            }
            public borrowing func parse(_ input: inout Input) throws(Error) {
                let saved = input.checkpoint
                do throws(Upstream.Failure) { _ = try upstream.parse(&input) } catch {
                    guard rejected(error) else { throw .upstream(error) }
                    input.seek(to: saved)
                    return
                }
                input.seek(to: saved)
                throw .unexpectedMatch
            }
        }
    }
    extension Parsing where Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable, Output: ~Copyable & ~Escapable {
        public func not(rejected: @escaping (Failure) -> Bool) -> Parser.Not<Self> { .init(self, rejected: rejected) }
    }

    @available(*, deprecated, renamed: "Parser.Not")
    public typealias Not = Parser.Not
#endif
