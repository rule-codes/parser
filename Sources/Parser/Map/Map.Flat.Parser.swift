#if Map
    public import Either
    public import Map

    extension Map.Flat
    where
        Source: ~Copyable & ~Escapable,
        Target: Parsing & ~Copyable,
        Target.Input: ~Copyable & ~Escapable,
        Target.Output: ~Copyable & Escapable
    {

        @frozen public struct Parser<Upstream: Parsing & ~Copyable>: Parsing, ~Copyable
        where
            Upstream.Input == Target.Input,
            Upstream.Input: ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & ~Escapable,
            Upstream.Output == Source
        {

            public let base: Map<Source, Target, Failure>
            public let upstream: Upstream
            public let first: (Upstream.Failure) -> Failure
            public let second: (Target.Failure) -> Failure

            @inlinable
            public init(
                _ base: Map<Source, Target, Failure>,
                upstream: consuming Upstream,
                first: @escaping (Upstream.Failure) -> Failure,
                second: @escaping (Target.Failure) -> Failure
            ) {
                self.base = base
                self.upstream = upstream
                self.first = first
                self.second = second
            }

            @inlinable
            public init(_ base: Map<Source, Target, Failure>, upstream: consuming Upstream)
            where Failure == Either<Upstream.Failure, Target.Failure> {
                self.init(base, upstream: upstream, first: { .left($0) }, second: { .right($0) })
            }

            @inlinable
            public init(
                upstream: consuming Upstream,
                transform: @escaping (consuming Source) -> Target
            ) where Failure == Either<Upstream.Failure, Target.Failure> {
                self.init(Map<Source, Target, Failure>(transform), upstream: upstream)
            }
        }
    }

    extension Map.Flat.Parser
    where
        Source: ~Copyable & ~Escapable,
        Target: Parsing & ~Copyable,
        Target.Input: ~Copyable & ~Escapable,
        Target.Output: ~Copyable & Escapable,
        Upstream: ~Copyable
    {
        public typealias Input = Upstream.Input

        public typealias Output = Target.Output

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let value: Source
            do throws(Upstream.Failure) {
                value = try upstream.parse(&input)
            } catch {
                throw first(error)
            }
            let downstream = try base(value)
            do throws(Target.Failure) {
                return try downstream.parse(&input)
            } catch {
                throw second(error)
            }
        }
    }

    extension Map.Flat.Parser: Copyable
    where
        Source: ~Copyable & ~Escapable,
        Target: Parsing<Target.Input, Target.Output, Target.Failure> & ~Copyable,
        Target.Input: ~Copyable & ~Escapable,
        Target.Output: ~Copyable & Escapable,
        Upstream: Parsing<Upstream.Input, Upstream.Output, Upstream.Failure> & Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Output: ~Copyable & ~Escapable
    {}

#endif
