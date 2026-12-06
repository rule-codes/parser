#if Append
    public import Append
    public import Either

    extension Append
    where
        Accumulated: ~Copyable & Escapable,
        Next: ~Copyable & Escapable,
        Output: ~Copyable & Escapable
    {

        public typealias AppendFailure = Failure

        public struct Parser<
            A: Parsing & ~Copyable,
            N: Parsing & ~Copyable,
            ParseFailure: Swift::Error
        >: Parsing, ~Copyable
        where
            A.Input == N.Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Output == Accumulated,
            N.Output == Next
        {

            public let base: Append
            public let accumulated: A
            public let next: N
            public let failure:
                (
                    accumulated: (A.Failure) -> ParseFailure,
                    next: (N.Failure) -> ParseFailure,
                    append: (Failure) -> ParseFailure
                )

            @inlinable
            public init(
                _ base: Append,
                _ accumulated: consuming A,
                _ next: consuming N,
                accumulatedFailure: @escaping (A.Failure) -> ParseFailure,
                nextFailure: @escaping (N.Failure) -> ParseFailure,
                appendFailure: @escaping (Failure) -> ParseFailure
            ) {
                self.base = base
                self.accumulated = accumulated
                self.next = next
                self.failure = (accumulated: accumulatedFailure, next: nextFailure, append: appendFailure)
            }
        }

        @inlinable
        public func parser<A: Parsing & ~Copyable, N: Parsing & ~Copyable>(
            _ accumulated: consuming A,
            _ next: consuming N
        ) -> Parser<A, N, Either<Either<A.Failure, N.Failure>, Failure>>
        where
            A.Input == N.Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Output == Accumulated,
            N.Output == Next
        {
            .init(
                self,
                accumulated,
                next,
                accumulatedFailure: { .left(.left($0)) },
                nextFailure: { .left(.right($0)) },
                appendFailure: { .right($0) }
            )
        }

        @inlinable
        public func parser<A: Parsing & ~Copyable, N: Parsing & ~Copyable>(
            _ accumulated: consuming A,
            _ next: consuming N
        ) -> Parser<A, N, Failure>
        where
            A.Input == N.Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Output == Accumulated,
            N.Output == Next,
            A.Failure == Failure,
            N.Failure == Failure
        {
            .init(
                self,
                accumulated,
                next,
                accumulatedFailure: { $0 },
                nextFailure: { $0 },
                appendFailure: { $0 }
            )
        }
    }

    extension Append.Parser
    where
        Accumulated: ~Copyable & Escapable,
        Next: ~Copyable & Escapable,
        Output: ~Copyable & Escapable,
        A: ~Copyable,
        N: ~Copyable,
        A.Input: ~Copyable & ~Escapable,
        N.Input: ~Copyable & ~Escapable,
        A.Output: ~Copyable & Escapable,
        N.Output: ~Copyable & Escapable
    {

        public typealias Input = A.Input

        @available(*, deprecated, renamed: "failure.accumulated")
        public var accumulatedFailure: (A.Failure) -> ParseFailure { failure.accumulated }

        @available(*, deprecated, renamed: "failure.next")
        public var nextFailure: (N.Failure) -> ParseFailure { failure.next }

        @available(*, deprecated, renamed: "failure.append")
        public var appendFailure: (Failure) -> ParseFailure { failure.append }

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(ParseFailure) -> Output {
            let head: Accumulated
            do throws(A.Failure) {
                head = try accumulated.parse(&input)
            } catch {
                throw failure.accumulated(error)
            }
            let last: Next
            do throws(N.Failure) {
                last = try next.parse(&input)
            } catch {
                throw failure.next(error)
            }
            do throws(Failure) {
                return try base(head, last)
            } catch {
                throw failure.append(error)
            }
        }
    }

    extension Append.Parser: Copyable
    where
        Accumulated: ~Copyable & Escapable,
        Next: ~Copyable & Escapable,
        Output: ~Copyable & Escapable,
        A: Parsing<A.Input, A.Output, A.Failure> & Copyable,
        N: Parsing<N.Input, N.Output, N.Failure> & Copyable,
        A.Input: ~Copyable & ~Escapable,
        N.Input: ~Copyable & ~Escapable,
        A.Output: ~Copyable & Escapable,
        N.Output: ~Copyable & Escapable
    {}

#endif
