#if Choice
    public import Checkpoint

    extension Parser {
        public enum Choice {}
    }

    extension Parser.Choice {
        public struct Two<P0: Parsing, P1: Parsing>: Parsing
        where
            P0.Input == P1.Input,
            P0.Output == P1.Output,
            P0.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            P1.Input: ~Copyable & ~Escapable,
            P0.Output: ~Copyable & Escapable,
            P1.Output: ~Copyable & Escapable
        {

            public typealias Input = P0.Input
            public typealias Output = P0.Output
            public typealias Failure = Error
            public enum Error: Swift::Error {
                case first(P0.Failure)
                case second(P1.Failure)
                case rejected(first: P0.Failure, second: P1.Failure)
            }
            public let p0: P0
            public let p1: P1
            public let rejection:
                (
                    first: (P0.Failure) -> Bool,
                    second: (P1.Failure) -> Bool,
                    serialization: (first: (P0.Failure) -> Bool, second: (P1.Failure) -> Bool)
                )

            @available(*, deprecated, renamed: "rejection.first")
            public var rejectFirst: (P0.Failure) -> Bool { rejection.first }

            @available(*, deprecated, renamed: "rejection.second")
            public var rejectSecond: (P1.Failure) -> Bool { rejection.second }

            @available(*, deprecated, renamed: "rejection.serialization.first")
            public var serializationRejectFirst: (P0.Failure) -> Bool { rejection.serialization.first }

            @available(*, deprecated, renamed: "rejection.serialization.second")
            public var serializationRejectSecond: (P1.Failure) -> Bool { rejection.serialization.second }

            public init(
                _ p0: P0,
                _ p1: P1,
                rejectFirst: @escaping (P0.Failure) -> Bool,
                rejectSecond: @escaping (P1.Failure) -> Bool,
                serializationRejectFirst: ((P0.Failure) -> Bool)? = nil,
                serializationRejectSecond: ((P1.Failure) -> Bool)? = nil
            ) {
                self.p0 = p0
                self.p1 = p1
                self.rejection = (
                    first: rejectFirst,
                    second: rejectSecond,
                    serialization: (
                        first: serializationRejectFirst ?? rejectFirst,
                        second: serializationRejectSecond ?? rejectSecond
                    )
                )
            }

            public borrowing func parse(_ input: inout Input) throws(Error) -> Output {
                let saved = input.checkpoint
                let first: P0.Failure
                do throws(P0.Failure) { return try p0.parse(&input) } catch {
                    guard rejection.first(error) else { throw .first(error) }
                    first = error
                    input.seek(to: saved)
                }
                do throws(P1.Failure) { return try p1.parse(&input) } catch {
                    guard rejection.second(error) else { throw .second(error) }
                    input.seek(to: saved)
                    throw .rejected(first: first, second: error)
                }
            }
        }
    }

    @available(*, deprecated, renamed: "Parser.Choice")
    public typealias OneOf = Parser.Choice
#endif
