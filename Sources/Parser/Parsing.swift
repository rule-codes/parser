public protocol Parsing<Input, Output, Failure>: ~Copyable {

    associatedtype Input: ~Copyable & ~Escapable

    associatedtype Output: ~Copyable & ~Escapable

    associatedtype Failure: Swift::Error = Never

    // TRACKING: rule-codes/toolchain-issues#25. Body is copyable: with a noncopyable Body the default body is a read
    // coroutine that reaches a conforming module as a shared function without a body, and a compiler with assertions
    // (Windows) stops on it.
    associatedtype Body = Never

    @Parser.Builder<Input>
    var body: Body { borrowing get }

    @_lifetime(borrow self, &input)
    borrowing func parse(_ input: inout Input) throws(Failure) -> Output
}

extension Parsing
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & ~Escapable,
    Body == Never
{

    public var body: Never {
        borrowing get {
            fatalError("\(Self.self) is a leaf parser: implement parse(_:) directly")
        }
    }
}

extension Parsing
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & Escapable,
    Body: Parsing,
    Body.Input: ~Copyable & ~Escapable,
    Body.Output: ~Copyable & Escapable
{

    @inlinable
    public borrowing func parse(_ input: inout Body.Input) throws(Body.Failure) -> Body.Output {
        try body.parse(&input)
    }
}

#if Map
    public import Either
    public import Map

    extension Parsing
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & ~Escapable
    {

        @inlinable
        public consuming func flatMap<P: Parsing & ~Copyable>(
            _ transform: @escaping (consuming Output) -> P
        ) -> Map::Map<Output, P, Either<Failure, P.Failure>>.Flat.Parser<Self>
        where
            P.Input == Input,
            P.Input: ~Copyable & ~Escapable,
            P.Output: ~Copyable & Escapable
        {
            .init(
                Map::Map { value throws(Either<Failure, P.Failure>) in transform(value) },
                upstream: self,
                first: { .left($0) },
                second: { .right($0) }
            )
        }

        @inlinable
        @_disfavoredOverload
        public consuming func flatMap<P: Parsing & ~Copyable, TransformFailure: Swift::Error>(
            _ transform: @escaping (consuming Output) throws(TransformFailure) -> P
        ) -> Map::Map<Output, P, Either<Failure, Either<TransformFailure, P.Failure>>>.Flat.Parser<Self>
        where
            P.Input == Input,
            P.Input: ~Copyable & ~Escapable,
            P.Output: ~Copyable & Escapable
        {
            .init(
                Map::Map { value throws(Either<Failure, Either<TransformFailure, P.Failure>>) in
                    do throws(TransformFailure) {
                        return try transform(value)
                    } catch {
                        throw .right(.left(error))
                    }
                },
                upstream: self,
                first: { .left($0) },
                second: { .right(.right($0)) }
            )
        }
    }

#endif

#if Map
    public import Map

    extension Parsing
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & ~Escapable
    {

        @inlinable
        public consuming func failure<NewFailure: Swift::Error>(
            map transform: @escaping (consuming Failure) -> NewFailure
        ) -> Map::Map<Failure, NewFailure, Never>.Error.Parser<Self> {
            Map::Map<Failure, NewFailure, Never>.Error.Parser(Map::Map(transform), self)
        }
    }

#endif

#if Optic
    public import Either
    public import Optic

    extension Parser::Parsing
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & ~Escapable
    {

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            BackwardFailure: Swift::Error
        >(
            forward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<Never, BackwardFailure>
        ) -> Map::Map<Self.Output, Focus, Never>.Parser<Self>
        where Output == Source, Failure == Never {
            map(adapter.forward)
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            BackwardFailure: Swift::Error
        >(
            forward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<Never, BackwardFailure>
        ) -> Map::Map<Self.Output, Focus, Failure>.Parser<Self>
        where Output == Source {
            .init(
                upstream: self,
                transform: { source throws(Failure) in adapter.forward(source) },
                failure: { $0 }
            )
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            ForwardFailure: Swift::Error,
            BackwardFailure: Swift::Error
        >(
            forward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<ForwardFailure, BackwardFailure>
        ) -> Map::Map<Self.Output, Focus, ForwardFailure>.Parser<Self>
        where Output == Source, Failure == Never {
            map(adapter.forward)
        }

        @_disfavoredOverload
        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            ForwardFailure: Swift::Error,
            BackwardFailure: Swift::Error
        >(
            forward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<ForwardFailure, BackwardFailure>
        ) -> Map::Map<Self.Output, Focus, Either<Failure, ForwardFailure>>.Parser<Self>
        where Output == Source {
            map(adapter.forward)
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            forward isomorphism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Isomorphism
        ) -> Map::Map<Self.Output, Focus, Failure>.Parser<Self>
        where Output == Source {
            map(isomorphism.forward)
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism
        ) -> Map::Map<Self.Output, Either<Target, Focus>, Failure>.Parser<Self>
        where Output == Source {
            map(prism.match)
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism,
            failure transform: @escaping (consuming Target) -> Never
        ) -> Map::Map<Self.Output, Focus, Never>.Parser<Self>
        where Output == Source, Failure == Never {
            map { source in
                switch prism.match(source) {
                case .left(let target):
                    transform(target)

                case .right(let focus):
                    focus
                }
            }
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism,
            failure transform: @escaping (consuming Target) -> Never
        ) -> Map::Map<Self.Output, Focus, Failure>.Parser<Self>
        where Output == Source {
            map { source in
                switch prism.match(source) {
                case .left(let target):
                    transform(target)

                case .right(let focus):
                    focus
                }
            }
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            MatchFailure: Swift::Error
        >(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism,
            failure transform: @escaping (consuming Target) -> MatchFailure
        ) -> Map::Map<Self.Output, Focus, MatchFailure>.Parser<Self>
        where Output == Source, Failure == Never {
            map { source throws(MatchFailure) in
                switch prism.match(source) {
                case .left(let target):
                    throw transform(target)

                case .right(let focus):
                    return focus
                }
            }
        }

        @_disfavoredOverload
        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable,
            MatchFailure: Swift::Error
        >(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism,
            failure transform: @escaping (consuming Target) -> MatchFailure
        ) -> Map::Map<Self.Output, Focus, Either<Failure, MatchFailure>>.Parser<Self>
        where Output == Source {
            map { source throws(MatchFailure) in
                switch prism.match(source) {
                case .left(let target):
                    throw transform(target)

                case .right(let focus):
                    return focus
                }
            }
        }

        @inlinable
        public consuming func map<
            Source: ~Copyable & ~Escapable,
            Target: ~Copyable & Escapable,
            Focus: ~Copyable & Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            embedding prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism
        ) -> Map::Map<Self.Output, Target, Failure>.Parser<Self>
        where Output == Replacement {
            map(prism.embed)
        }
    }

#endif
