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

#if FlatMap
    public import FlatMap

    extension Parsing
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & ~Escapable
    {

        @inlinable
        public consuming func flatMap<P: Parsing & ~Copyable>(
            _ transform: @escaping (consuming Output) -> P
        ) -> FlatMap::FlatMap<Output, P>.Parser<Self>
        where
            P.Input == Input,
            P.Input: ~Copyable & ~Escapable,
            P.Output: ~Copyable & Escapable
        {
            .init(upstream: self, transform: transform)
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
        // swift-linter:disable:next compound identifier
        // REASON: the fleet's word for changing a parser's thrown type, fixed by the
        // word list of rule-codes/rule (Lint.Word); serializer and coder use it too.
        public consuming func mapFailure<NewFailure: Swift::Error>(
            _ transform: @escaping (consuming Failure) -> NewFailure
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
            map { source in adapter.forward(source) }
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
            map { source in adapter.forward(source) }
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
    }

#endif

#if Optic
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

#if !hasFeature(Embedded)
    extension Parsing {

        @inlinable
        public func profile(_ label: String) -> Parser.Profile<Self> {
            Parser.Profile(self, label: label)
        }
    }
#endif
