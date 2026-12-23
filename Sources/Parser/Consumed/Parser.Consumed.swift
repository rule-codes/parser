extension Parser {
    @frozen public struct Consumed<Upstream: Parsing>: Parsing {

        public let upstream: Upstream

        public let slice: (_ whole: Upstream.Input, _ rest: Upstream.Input) -> Upstream.Input

        @inlinable
        public init(
            _ upstream: Upstream,
            slice: @escaping (_ whole: Upstream.Input, _ rest: Upstream.Input) -> Upstream.Input
        ) {
            self.upstream = upstream
            self.slice = slice
        }
    }
}

extension Parser.Consumed {

    public typealias Input = Upstream.Input

    public typealias Output = (output: Upstream.Output, consumed: Upstream.Input)

    public typealias Failure = Upstream.Failure

    @inlinable
    public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
        let whole = input
        let output = try upstream.parse(&input)
        return (output: output, consumed: slice(whole, input))
    }
}
