extension Parsing where Input: Swift.Collection {

    @inlinable
    public func trace(
        _ label: String,
        output: @escaping (String) -> Void = { print($0) }
    ) -> Parser.Trace<Self> {
        Parser.Trace(self, label: label, output: output)
    }
}
