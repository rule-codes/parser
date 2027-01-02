#if Repetition && Predicate && Collection
    public import Cardinal
    public import Repetition
    public import Predicate
    import Collection

    extension Repetition where Bounds: Cardinal.Limits {
        public func parser<Input: Swift::Collection>(
            for input: Input.Type
        ) -> Parser::Parser.Witness<Input, Input, Repetition<Bounds, Void>.Error>
        where Input.SubSequence == Input, Operation == Predicate<Input.Element> {
            Parser::Parser.Witness { input throws(Repetition<Bounds, Void>.Error) in
                let end = try self.end(in: input)
                let output = input[..<end]
                input = input[end..<input.endIndex]
                return output
            }
        }
    }
#endif
