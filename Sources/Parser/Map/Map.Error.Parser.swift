#if Map
    public import Map

    extension Map.Error where Source: Swift::Error, Target: Swift::Error, Failure == Never {

        @frozen public struct Parser<Upstream: Parsing & ~Copyable>: Parsing, ~Copyable
        where
            Upstream.Input: ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & ~Escapable,
            Upstream.Failure == Source
        {

            public let base: Map
            public let upstream: Upstream

            @inlinable
            public init(_ base: Map, _ upstream: consuming Upstream) {
                self.base = base
                self.upstream = upstream
            }
        }
    }

    extension Map.Error.Parser
    where
        Source: Swift::Error,
        Target: Swift::Error,
        Failure == Never,
        Upstream: ~Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Output: ~Copyable & ~Escapable
    {

        public typealias Input = Upstream.Input

        public typealias Output = Upstream.Output

        @inlinable
        @_lifetime(borrow self, &input)
        public borrowing func parse(_ input: inout Input) throws(Target) -> Output {
            do throws(Upstream.Failure) {
                return try upstream.parse(&input)
            } catch {
                throw base(error)
            }
        }
    }

    extension Map.Error.Parser: Copyable
    where
        Upstream: Parsing<Upstream.Input, Upstream.Output, Upstream.Failure> & Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Output: ~Copyable & ~Escapable
    {}

#endif
