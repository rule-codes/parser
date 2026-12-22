extension Swift::BidirectionalCollection where Element: Equatable {

    @inlinable
    public func parser<Input: Swift::Collection>(
        for input: Input.Type = Input.self
    ) -> Swift::Slice<Self>.Parser<Input>
    where Input.SubSequence == Input, Input.Element == Element {
        .init(Swift::Slice(base: self, bounds: startIndex..<endIndex))
    }
}
