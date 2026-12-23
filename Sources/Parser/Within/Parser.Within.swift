extension Parser {
    @frozen public struct Within<Outer: Parsing, Content: Parsing>: Parsing
    where
        Outer.Input: ~Copyable & ~Escapable,
        Outer.Output == Content.Input,
        Content.Output: ~Copyable & Escapable
    {

        public let outer: Outer

        public let content: Content

        public let remaining: (Content.Input) -> Int

        @inlinable
        public init(
            outer: Outer,
            content: Content,
            remaining: @escaping (Content.Input) -> Int
        ) {
            self.outer = outer
            self.content = content
            self.remaining = remaining
        }
    }
}

extension Parser.Within where Outer.Input: ~Copyable & ~Escapable, Content.Output: ~Copyable & Escapable {

    public typealias Input = Outer.Input

    public typealias Output = Content.Output

    public typealias Failure = Self.Error

    @inlinable
    public borrowing func parse(_ input: inout Input) throws(Self.Error) -> Output {
        var rest: Content.Input
        do throws(Outer.Failure) { rest = try outer.parse(&input) } catch { throw .outer(error) }
        let output: Output
        do throws(Content.Failure) { output = try content.parse(&rest) } catch { throw .content(error) }
        let count = remaining(rest)
        guard count == 0 else { throw .expectedEnd(remaining: count) }
        return output
    }
}
