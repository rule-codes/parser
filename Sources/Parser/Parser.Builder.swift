extension Parser {
    @resultBuilder
    @frozen public struct Builder<Input: ~Copyable & ~Escapable> {}
}

extension Parser.Builder where Input: ~Copyable & ~Escapable {

    @inlinable
    public static func buildExpression<P: Parsing & ~Copyable>(
        _ parser: consuming P
    ) -> P
    where
        P.Input == Input,
        P.Input: ~Copyable & ~Escapable,
        P.Output: ~Copyable & ~Escapable
    {
        parser
    }

    @inlinable
    public static func buildBlock<P: Parsing & ~Copyable>(
        _ parser: consuming P
    ) -> P
    where
        P.Input == Input,
        P.Input: ~Copyable & ~Escapable,
        P.Output: ~Copyable & ~Escapable
    {
        parser
    }

    @inlinable
    public static func buildPartialBlock<P: Parsing & ~Copyable>(
        first: consuming P
    ) -> P
    where
        P.Input == Input,
        P.Input: ~Copyable & ~Escapable,
        P.Output: ~Copyable & ~Escapable
    {
        first
    }
}

#if Always
    public import Always

    extension Parser::Parser.Builder {

        @inlinable
        public static func buildBlock() -> Always::Always<Void>.Parser<Input> {
            Always::Always(()).parser()
        }
    }

#endif

#if Append
    public import Append
    public import Either

    extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {

        @inlinable
        public static func buildPartialBlock<A: Parsing & ~Copyable, N: Parsing & ~Copyable, each O>(
            accumulated: consuming A,
            next: consuming N
        ) -> Append::Append<A.Output, N.Output, (repeat each O, N.Output), Never>.Parser<A, N, Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output == (repeat each O)
        {
            .init(
                .init(),
                accumulated,
                next,
                accumulatedFailure: { .left($0) },
                nextFailure: { .right($0) },
                appendFailure: { $0 }
            )
        }

        @inlinable
        public static func buildPartialBlock<A: Parsing & ~Copyable, N: Parsing & ~Copyable, each O>(
            accumulated: consuming A,
            next: consuming N
        ) -> Append::Append<A.Output, N.Output, (repeat each O, N.Output), Never>.Parser<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output == (repeat each O),
            A.Failure == N.Failure
        {
            .init(
                .init(),
                accumulated,
                next,
                accumulatedFailure: { $0 },
                nextFailure: { $0 },
                appendFailure: { $0 }
            )
        }
    }

#endif

#if Either
    public import Either

    extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {
        @inlinable
        public static func buildExpression<L: Parser::Parsing & ~Copyable, R: Parser::Parsing & ~Copyable>(
            _ either: consuming Either<L, R>
        ) -> Either<L, R>.Parser
        where
            L.Input == Input,
            R.Input == Input,
            L.Output == R.Output,
            L.Input: ~Copyable & ~Escapable,
            R.Input: ~Copyable & ~Escapable,
            L.Output: ~Copyable & ~Escapable,
            R.Output: ~Copyable & ~Escapable
        {
            .init(either)
        }

        @inlinable
        public static func buildEither<
            First: Parser::Parsing & ~Copyable,
            Second: Parser::Parsing & ~Copyable
        >(
            first: consuming First
        ) -> Either<First, Second>.Parser
        where
            First.Input == Input,
            Second.Input == Input,
            First.Input: ~Copyable & ~Escapable,
            Second.Input: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.left(first))
        }

        @inlinable
        public static func buildEither<
            First: Parser::Parsing & ~Copyable,
            Second: Parser::Parsing & ~Copyable
        >(
            second: consuming Second
        ) -> Either<First, Second>.Parser
        where
            First.Input == Input,
            Second.Input == Input,
            First.Input: ~Copyable & ~Escapable,
            Second.Input: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.right(second))
        }
    }

#endif

#if Lazy
    public import Lazy
    public import Either

    extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {
        @inlinable
        public static func buildExpression<P: Parser::Parsing & ~Copyable>(
            _ lazy: Lazy::Lazy<P, Never>
        ) -> Lazy::Lazy<P, Never>.Parser<P.Failure>
        where
            P.Input == Input,
            P.Input: ~Copyable & ~Escapable,
            P.Output: ~Copyable & Escapable
        {
            .init(lazy)
        }

        @inlinable
        public static func buildExpression<P: Parser::Parsing & ~Copyable, F: Swift::Error>(
            _ lazy: Lazy::Lazy<P, F>
        ) -> Lazy::Lazy<P, F>.Parser<Either<F, P.Failure>>
        where
            P.Input == Input,
            P.Input: ~Copyable & ~Escapable,
            P.Output: ~Copyable & Escapable
        {
            .init(lazy)
        }
    }
#endif

#if Pair

    public import Either
    public import Pair

    extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {

        @_disfavoredOverload
        @inlinable
        public static func buildPartialBlock<A: Parser::Parsing & ~Copyable, N: Parser::Parsing & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair::Pair<A, N>.Parser<Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable
        {
            .init(accumulated, next, firstFailure: { .left($0) }, secondFailure: { .right($0) })
        }

        @_disfavoredOverload
        @inlinable
        public static func buildPartialBlock<A: Parser::Parsing & ~Copyable, N: Parser::Parsing & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair::Pair<A, N>.Parser<A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Failure == N.Failure
        {
            .init(accumulated, next, firstFailure: { $0 }, secondFailure: { $0 })
        }
    }

#endif

#if Skip
    public import Skip
    public import Either

    extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {

        @inlinable
        public static func buildPartialBlock<A: Parsing & ~Copyable, N: Parsing & ~Copyable, each O>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip::Skip<A.Output, N.Output>.Parser<A, N, Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output == (repeat each O),
            N.Output == Void
        {
            Skip::Skip.Parser(accumulated, next, accumulatedFailure: { .left($0) }, nextFailure: { .right($0) })
        }

        @inlinable
        public static func buildPartialBlock<A: Parsing & ~Copyable, N: Parsing & ~Copyable, each O>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip::Skip<A.Output, N.Output>.Parser<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output == (repeat each O),
            N.Output == Void,
            A.Failure == N.Failure
        {
            Skip::Skip.Parser(accumulated, next, accumulatedFailure: { $0 }, nextFailure: { $0 })
        }
    }

#endif

#if Product
    #if hasFeature(MoveOnlyTuples) && hasFeature(NoncopyablePacks)
        public import Either
        public import Product

        extension Parser::Parser.Builder {

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                First: Parser::Parsing,
                Second: Parser::Parsing
            >(
                accumulated first: First,
                next second: Second
            ) -> Product::Product<First, Second>.Parser<Input, Never>
            where
                First.Input == Input,
                Second.Input == Input,
                First.Output: Escapable,
                Second.Output: Escapable,
                First.Failure == Never,
                Second.Failure == Never
            {
                .init(
                    upstream: Product::Product(first, second),
                    failure: Product::Product(
                        { $0 } as (Never) -> Never,
                        { $0 } as (Never) -> Never
                    )
                )
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                First: Parser::Parsing,
                Second: Parser::Parsing
            >(
                accumulated first: First,
                next second: Second
            ) -> Product::Product<First, Second>.Parser<Input, Second.Failure>
            where
                First.Input == Input,
                Second.Input == Input,
                First.Output: Escapable,
                Second.Output: Escapable,
                First.Failure == Never
            {
                .init(
                    upstream: Product::Product(first, second),
                    failure: Product::Product(
                        { $0 } as (Never) -> Second.Failure,
                        { $0 }
                    )
                )
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                First: Parser::Parsing,
                Second: Parser::Parsing
            >(
                accumulated first: First,
                next second: Second
            ) -> Product::Product<First, Second>.Parser<Input, First.Failure>
            where
                First.Input == Input,
                Second.Input == Input,
                First.Output: Escapable,
                Second.Output: Escapable,
                Second.Failure == Never
            {
                .init(
                    upstream: Product::Product(first, second),
                    failure: Product::Product(
                        { $0 },
                        { $0 } as (Never) -> First.Failure
                    )
                )
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                First: Parser::Parsing,
                Second: Parser::Parsing
            >(
                accumulated first: First,
                next second: Second
            )
                -> Product::Product<First, Second>.Parser<
                    Input,
                    Either<First.Failure, Second.Failure>
                >
            where
                First.Input == Input,
                Second.Input == Input,
                First.Output: Escapable,
                Second.Output: Escapable
            {
                .init(
                    upstream: Product::Product(first, second),
                    failure: Product::Product(
                        { .left($0) },
                        { .right($0) }
                    )
                )
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                each Element: Parser::Parsing & ~Copyable,
                Next: Parser::Parsing
            >(
                accumulated:
                    consuming Product::Product<
                        repeat each Element
                    >.Parser<Input, Never>,
                next: consuming Next
            ) -> Product::Product<repeat each Element, Next>.Parser<Input, Never>
            where
                repeat (each Element).Input == Input,
                repeat (each Element).Output: Escapable,
                Next.Input == Input,
                Next.Output: Escapable,
                Next.Failure == Never
            {
                accumulated.appending(next)
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                each Element: Parser::Parsing & ~Copyable,
                Next: Parser::Parsing
            >(
                accumulated:
                    consuming Product::Product<
                        repeat each Element
                    >.Parser<Input, Never>,
                next: consuming Next
            )
                -> Product::Product<repeat each Element, Next>.Parser<
                    Input,
                    Next.Failure
                >
            where
                repeat (each Element).Input == Input,
                repeat (each Element).Output: Escapable,
                Next.Input == Input,
                Next.Output: Escapable
            {
                accumulated.appending(next)
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                each Element: Parser::Parsing & ~Copyable,
                Failure: Swift::Error,
                Next: Parser::Parsing
            >(
                accumulated:
                    consuming Product::Product<
                        repeat each Element
                    >.Parser<Input, Failure>,
                next: consuming Next
            ) -> Product::Product<repeat each Element, Next>.Parser<Input, Failure>
            where
                repeat (each Element).Input == Input,
                repeat (each Element).Output: Escapable,
                Next.Input == Input,
                Next.Output: Escapable,
                Next.Failure == Never
            {
                accumulated.appending(next)
            }

            @_disfavoredOverload
            @inlinable
            public static func buildPartialBlock<
                each Element: Parser::Parsing & ~Copyable,
                Failure: Swift::Error,
                Next: Parser::Parsing
            >(
                accumulated:
                    consuming Product::Product<
                        repeat each Element
                    >.Parser<Input, Failure>,
                next: consuming Next
            )
                -> Product::Product<repeat each Element, Next>.Parser<
                    Input,
                    Either<Failure, Next.Failure>
                >
            where
                repeat (each Element).Input == Input,
                repeat (each Element).Output: Escapable,
                Next.Input == Input,
                Next.Output: Escapable
            {
                accumulated.appending(next)
            }
        }
    #endif
#endif

extension Parser.Builder: Swift.Equatable where Input: Swift.Equatable {}
extension Parser.Builder: Swift.Hashable where Input: Swift.Hashable {}
