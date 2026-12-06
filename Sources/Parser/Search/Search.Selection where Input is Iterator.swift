#if Search && Iterator && Either
    public import Search
    public import Iterator
    public import Either

    extension Search.Selection where Pattern: Swift::Collection, Pattern.Element: Equatable {

        public func parser<I: Iterator::Iterator.`Protocol` & ~Copyable & ~Escapable>(
            for input: Iterator::Iterator.Buffered<I, I.Element, I.Failure>.Type
        ) -> Parser::Parser.Witness<Iterator::Iterator.Buffered<I, I.Element, I.Failure>, [I.Element], Either<Search.Error, I.Failure>>
        where I.Element: Copyable & Escapable, I.Element == Pattern.Element {
            Parser::Parser.Witness { input throws(Either<Search.Error, I.Failure>) in
                var output: [I.Element] = []
                try self.forEach(in: &input) { output.append($0) }
                return output
            }
        }
    }

#endif
