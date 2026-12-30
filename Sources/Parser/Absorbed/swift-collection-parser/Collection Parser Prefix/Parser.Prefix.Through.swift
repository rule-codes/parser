#if CollectionLeaves
    public import Collection

    extension Parser::Parser.Prefix {

        @frozen public struct Through<Input: Collection.Slice.`Protocol`>: Parsing
        where Input.Element: Equatable, Input.Element: Copyable {

            @usableFromInline
            let delimiter: [Input.Element]

            @inlinable
            public init(_ delimiter: [Input.Element]) {
                self.delimiter = delimiter
            }
        }
    }

    extension Parser::Parser.Prefix.Through {
        public typealias Output = Input

        public typealias Failure = Parser::Parser.Prefix.Through<Input>.Error
    }

    extension Parser::Parser.Prefix.Through {
        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            var endIndex = input.startIndex

            if delimiter.isEmpty {
                return input[endIndex..<endIndex]
            }

            outer: while endIndex < input.endIndex {
                var checkIndex = endIndex
                for element in delimiter {
                    guard checkIndex < input.endIndex else {
                        break outer
                    }
                    guard input[checkIndex] == element else {
                        input.formIndex(after: &endIndex)
                        continue outer
                    }
                    input.formIndex(after: &checkIndex)
                }

                let result = input[..<checkIndex]
                input = input[checkIndex...]
                return result
            }

            throw .predicateFailed(description: "delimiter not found")
        }
    }

    extension Parser::Parser.Prefix.Through: Swift.Equatable where Input: Swift.Equatable {}
#endif
