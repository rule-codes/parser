extension Parsing where Input: Swift::Collection, Input.SubSequence == Input {

    @inlinable
    public func consumed() -> Parser::Parser.Consumed<Self> {
        .init(self) { whole, rest in whole[whole.startIndex..<rest.startIndex] }
    }
}

extension Parsing
where Input: Swift::Collection, Input.SubSequence == Input, Output: ~Copyable & Escapable {

    @inlinable
    public func within<Outer: Parsing>(_ outer: Outer) -> Parser::Parser.Within<Outer, Self>
    where Outer.Input: ~Copyable & ~Escapable, Outer.Output == Input {
        .init(outer: outer, content: self) { $0.count }
    }
}
